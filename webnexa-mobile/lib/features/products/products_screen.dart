import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:webnexa_mobile/core/models/organization.dart';
import 'package:webnexa_mobile/core/supabase/supabase_config.dart';
import 'package:webnexa_mobile/core/providers.dart';

// Brand Colors
const Color midnightNavy = Color(0xFF101D36);
const Color electricBlue = Color(0xFF4263EB);
const Color softIndigo = Color(0xFFA5B4FC);
const Color cloudWhite = Color(0xFFF5F7FB);

/// Provider for menu items
final menuItemsProvider =
    FutureProvider.family<List<MenuItem>, String>((ref, orgId) async {
  final response = await supa
      .from('menu_items')
      .select()
      .eq('organization_id', orgId)
      .order('display_order');
  return (response as List)
      .map((e) => MenuItem.fromMap(e as Map<String, dynamic>))
      .toList();
});

/// Mock menu items for demo mode (filtered by orgId)
final demoMenuItemsProvider = Provider.family<AsyncValue<List<MenuItem>>, String>((ref, orgId) {
  final allItemsAsync = ref.watch(mockMenuItemsProvider);
  return allItemsAsync.whenData((allItems) => allItems.where((item) => item.organizationId == orgId).toList());
});

/// Demo categories for demo mode
final demoCategoriesProvider = Provider.family<AsyncValue<List<MenuCategory>>, String>((ref, orgId) {
  final allCategoriesAsync = ref.watch(mockCategoriesProvider);
  return allCategoriesAsync.whenData((allCategories) => allCategories.where((cat) => cat.organizationId == orgId).toList());
});

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgId = ref.watch(orgIdProvider);
    final demoMode = ref.watch(demoModeProvider);

    if (orgId == null) {
      return Scaffold(
        backgroundColor: cloudWhite,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          title: const Text(
            'Products',
            style: TextStyle(color: midnightNavy, fontWeight: FontWeight.bold),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: midnightNavy),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: softIndigo.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.warning_amber_rounded, size: 48, color: electricBlue),
              ),
              const SizedBox(height: 24),
              const Text(
                'No Organization Selected',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: midnightNavy),
              ),
              const SizedBox(height: 8),
              Text(
                'Please select a business from the dashboard to manage products.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 15),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: cloudWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Products',
          style: const TextStyle(
            color: midnightNavy,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: midnightNavy),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (demoMode)
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: electricBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: electricBlue.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: electricBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'DEMO MODE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: electricBlue,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (!demoMode)
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: electricBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.settings_rounded, color: electricBlue, size: 22),
              ),
              tooltip: 'Categories',
              onPressed: () => context.go('/categories'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(context, ref, orgId),
      floatingActionButton: !demoMode
          ? FloatingActionButton.extended(
              onPressed: () => _showAddProductDialog(context, orgId),
              backgroundColor: midnightNavy,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.add_rounded, size: 22),
              label: const Text(
                'Add Product',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, String orgId) {
    final demoMode = ref.watch(demoModeProvider);
    final itemsAsync = demoMode
        ? ref.watch(demoMenuItemsProvider(orgId))
        : ref.watch(menuItemsProvider(orgId));

    return itemsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return _EmptyState(
            onAdd: () => _showAddProductDialog(context, orgId),
            demoMode: demoMode,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return _ProductCard(
              product: product,
              demoMode: demoMode,
              onEdit: demoMode ? null : () => _showEditProductDialog(context, orgId, product),
              onDelete: demoMode ? null : () => _deleteProduct(context, orgId, product),
            );
          },
        );
      },
      loading: () => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: electricBlue),
            SizedBox(height: 16),
            Text('Loading products...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.error_outline, size: 48, color: Colors.red),
              ),
              const SizedBox(height: 16),
              const Text(
                'Unable to load products',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: midnightNavy),
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(menuItemsProvider(orgId)),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: electricBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddProductDialog(BuildContext context, String orgId) async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    XFile? pickedImage;
    double? imageFileSizeKB;

    // Pick image (gallery or camera)
    pickedImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    // Calculate compressed file size for upload
    if (pickedImage != null) {
      final bytes = await pickedImage.readAsBytes();
      imageFileSizeKB = (bytes.length / 1024).ceilToDouble();
    }

    String? imageUrl;

    // Upload if picked
    if (pickedImage != null) {
      try {
        final fileName = 'products/${DateTime.now().millisecondsSinceEpoch}.jpg';
        await supa.storage
            .from('business-images')
            .upload(fileName, pickedImage.readAsBytes());

        imageUrl = SupaConfig.getPublicImageUrl(
            SupaConfig.imagesBucket, fileName);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Image uploaded successfully ($imageFileSizeKB KB)'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Image upload failed: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating),
        );
      }
    }

    // Show dialog with image preview
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Add Product',
          style: TextStyle(fontWeight: FontWeight.bold, color: midnightNavy),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pickedImage != null) ...[
                Text(
                  'Selected Image',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: pickedImage!.path.endsWith('.jpg') || pickedImage!.path.endsWith('.jpeg')
                      ? Image.file(
                          File(pickedImage.path),
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : pickedImage!.path.endsWith('.png')
                          ? Image.file(
                              File(pickedImage.path),
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              height: 120,
                              width: double.infinity,
                              color: Colors.grey[200],
                              child: const Icon(Icons.image, size: 80, color: Colors.grey),
                            ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Max 2MB recommended',
                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                ),
                const SizedBox(height: 16),
              ] else ...[
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_rounded, size: 40, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'No image selected',
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Product Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[50],
                  prefixIcon: const Icon(Icons.inventory_2_outlined, color: electricBlue),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Required'
                        : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: priceController,
                decoration: InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[50],
                  prefixIcon: const Icon(Icons.attach_money_rounded, color: electricBlue),
                  prefixText: '\$ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) =>
                    (value == null || value.trim().isEmpty || double.tryParse(value) == null)
                        ? 'Required'
                        : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[50],
                  prefixIcon: const Icon(Icons.description_outlined, color: electricBlue),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final priceStr = priceController.text.trim();

                    if (name.isEmpty || priceStr.isEmpty) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('All fields required'), behavior: SnackBarBehavior.floating),
                      );
                      return;
                    }

                    final price = double.parse(priceStr);

                    // Insert product into Supabase
                    await supa.from('menu_items').insert({
                      'organization_id': orgId,
                      'name': name,
                      'description': descriptionController.text.trim(),
                      'price': price,
                      'is_available': true,
                      'is_featured': false,
                      'display_order': 0,
                      'image_url': imageUrl,
                    });

                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Product added!'), behavior: SnackBarBehavior.floating),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: midnightNavy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Create Product'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditProductDialog(BuildContext context, String orgId, MenuItem product) async {
    final TextEditingController nameController = TextEditingController(text: product.name);
    final TextEditingController priceController = TextEditingController(text: product.price.toStringAsFixed(2));
    final TextEditingController descriptionController = TextEditingController(text: product.description ?? '');
    XFile? pickedImage;
    String? imageUrl = product.imageUrl;

    // Pick image (gallery or camera)
    pickedImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    // Upload if picked
    if (pickedImage != null) {
      try {
        final fileName = 'products/${DateTime.now().millisecondsSinceEpoch}.jpg';
        await supa.storage
            .from('business-images')
            .upload(fileName, pickedImage.readAsBytes());
        imageUrl = SupaConfig.getPublicImageUrl(SupaConfig.imagesBucket, fileName);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image upload failed: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    }

    // Show dialog
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Edit Product',
          style: TextStyle(fontWeight: FontWeight.bold, color: midnightNavy),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pickedImage != null) ...[
                Text(
                  'Selected Image',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: pickedImage!.path.endsWith('.jpg') || pickedImage!.path.endsWith('.jpeg')
                      ? Image.file(File(pickedImage.path), height: 120, width: double.infinity, fit: BoxFit.cover)
                      : pickedImage!.path.endsWith('.png')
                          ? Image.file(File(pickedImage.path), height: 120, width: double.infinity, fit: BoxFit.cover)
                          : Container(height: 120, width: double.infinity, color: Colors.grey[200], child: const Icon(Icons.image, size: 80, color: Colors.grey)),
                ),
                const SizedBox(height: 16),
              ] else if (product.imageUrl != null && product.imageUrl!.isNotEmpty) ...[
                Text(
                  'Current Image',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    product.imageUrl!,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(height: 120, width: double.infinity, color: Colors.grey[200], child: const Icon(Icons.broken_image, size: 40, color: Colors.grey)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Product Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[50],
                  prefixIcon: const Icon(Icons.inventory_2_outlined, color: electricBlue),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: priceController,
                decoration: InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[50],
                  prefixIcon: const Icon(Icons.attach_money_rounded, color: electricBlue),
                  prefixText: '\$ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[50],
                  prefixIcon: const Icon(Icons.description_outlined, color: electricBlue),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final priceStr = priceController.text.trim();

                    if (name.isEmpty || priceStr.isEmpty) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('All fields required'), behavior: SnackBarBehavior.floating),
                      );
                      return;
                    }

                    final price = double.parse(priceStr);

                    await supa.from('menu_items').update({
                      'name': name,
                      'description': descriptionController.text.trim(),
                      'price': price,
                      'image_url': imageUrl,
                    }).eq('id', product.id);

                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Product updated!'), behavior: SnackBarBehavior.floating),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: midnightNavy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(BuildContext context, String orgId, MenuItem product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Product', style: TextStyle(fontWeight: FontWeight.bold, color: midnightNavy)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Text('Are you sure you want to delete "${product.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await supa.from('menu_items').delete().eq('id', product.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product deleted'), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd, required this.demoMode});

  final VoidCallback onAdd;
  final bool demoMode;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [softIndigo.withOpacity(0.3), electricBlue.withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 56,
                color: electricBlue,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'No Products Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: midnightNavy,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start building your menu by adding your first product.\nYou can include images, descriptions, and pricing.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 15,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 32),
            if (!demoMode)
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add_rounded, size: 18),
                ),
                label: const Text(
                  'Add Your First Product',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: midnightNavy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            if (demoMode) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: softIndigo.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: softIndigo.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: electricBlue.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.science_outlined, size: 20, color: electricBlue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Demo Mode - Read Only',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: midnightNavy),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Products are shown from demo data. To add products, exit demo mode or sign in.',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.demoMode,
    this.onEdit,
    this.onDelete,
  });

  final MenuItem product;
  final bool demoMode;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final hasImage = product.imageUrl != null && product.imageUrl!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shadowColor: midnightNavy.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: hasImage
                    ? Image.network(
                        product.imageUrl!,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholderImage(),
                      )
                    : _placeholderImage(),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: midnightNavy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (product.description != null && product.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        product.description!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: product.isAvailable
                                ? Colors.green.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            product.isAvailable ? 'Available' : 'Unavailable',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: product.isAvailable ? Colors.green[700] : Colors.grey[700],
                            ),
                          ),
                        ),
                        if (product.isFeatured) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Featured',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: midnightNavy,
                    ),
                  ),
                  if (!demoMode) ...[
                    const SizedBox(height: 8),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') onEdit?.call();
                        if (value == 'delete') onDelete?.call();
                      },
                      icon: Icon(Icons.more_vert_rounded, color: Colors.grey[400], size: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18, color: electricBlue),
                              SizedBox(width: 12),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, size: 18, color: Colors.red),
                              SizedBox(width: 12),
                              Text('Delete', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [softIndigo.withOpacity(0.5), electricBlue.withOpacity(0.2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Icon(Icons.restaurant_menu_rounded, size: 28, color: electricBlue),
      ),
    );
  }
}