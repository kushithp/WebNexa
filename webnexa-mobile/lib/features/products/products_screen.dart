import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:webnexa_mobile/core/models/organization.dart';
import 'package:webnexa_mobile/core/supabase/supabase_config.dart';
import 'package:webnexa_mobile/core/providers.dart';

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

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgId = ref.watch(orgIdProvider);
    if (orgId == null) {
      return const Scaffold(
        body: Center(child: Text('No organization selected')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Product',
            onPressed: () => _showAddProductDialog(context, orgId),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Categories',
            onPressed: () => context.go('/categories'),
          ),
        ],
      ),
      body: _buildBody(context, ref, orgId),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, String orgId) {
    final itemsAsync = ref.watch(menuItemsProvider(orgId));

    return itemsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return const Center(
            child: Text('No products added yet'),
          );
        }
        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ListTile(
              leading: product.imageUrl != null &&
                      product.imageUrl!.isNotEmpty
                  ? Image.network(
                      product.imageUrl!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    )
                  : const CircleAvatar(
                      child: Icon(Icons.restaurant_menu),
                    ),
              title: Text(product.name),
              subtitle: product.description != null &&
                      product.description!.isNotEmpty
                  ? Text(product.description!)
                  : null,
              trailing: Text('\$${product.price.toStringAsFixed(2)}'),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Error loading products: $error'),
        ),
      ),
    );
  }

  Future<void> _showAddProductDialog(BuildContext context, String orgId) async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController descriptionController =
        TextEditingController();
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
              backgroundColor: Colors.green),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Image upload failed: $e'),
              backgroundColor: Colors.red),
        );
      }
    }

    // Show dialog with image preview
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Product'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (pickedImage != null) ...[
                Text(
                  'Selected Image',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                pickedImage!.path.endsWith('.jpg') || pickedImage!.path.endsWith('.jpeg')
                    ? Image.file(
                        File(pickedImage.path),
                        height: 120,
                        fit: BoxFit.cover,
                      )
                    : pickedImage!.path.endsWith('.png')
                        ? Image.file(
                            File(pickedImage.path),
                            height: 120,
                            fit: BoxFit.cover,
                          )
                        : const Icon(
                            Icons.image,
                            size: 80,
                            color: Colors.grey,
                          ),
                const SizedBox(height: 8),
                const Text(
                  'Max 2MB recommended',
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ] else ...[
                const Text(
                  'No image selected',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                const Icon(
                  Icons.image,
                  size: 40,
                  color: Colors.grey,
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Required'
                        : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: priceController,
                decoration: const InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true),
                validator: (value) =>
                    (value == null || value.trim().isEmpty || double.tryParse(value) == null)
                        ? 'Required'
                        : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  final priceStr = priceController.text.trim();

                  if (name.isEmpty || priceStr.isEmpty) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All fields required')),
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
                    const SnackBar(content: Text('Product added!')),
                  );
                },
                child: const Text('Create Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}