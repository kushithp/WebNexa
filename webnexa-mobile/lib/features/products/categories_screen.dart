import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webnexa_mobile/core/models/organization.dart';
import 'package:webnexa_mobile/core/supabase/supabase_config.dart';
import 'package:webnexa_mobile/core/providers.dart';

final categoriesProvider =
    FutureProvider.family<List<MenuCategory>, String>((ref, orgId) async {
  final response = await supa
      .from('menu_categories')
      .select()
      .eq('organization_id', orgId)
      .order('display_order');
  return (response as List)
      .map((e) => MenuCategory.fromMap(e as Map<String, dynamic>))
      .toList();
});

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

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
        title: const Text('Categories'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Category',
            onPressed: () => _showAddCategoryDialog(context, orgId),
          ),
        ],
      ),
      body: _buildBody(context, ref, orgId),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, String orgId) {
    final categoriesAsync = ref.watch(categoriesProvider(orgId));

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const Center(
            child: Text('No categories added yet'),
          );
        }
        return ListView.builder(
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return ListTile(
              leading: category.imageUrl != null &&
                      category.imageUrl!.isNotEmpty
                  ? Image.network(
                      category.imageUrl!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.folder),
              title: Text(category.name),
              subtitle: category.description != null &&
                      category.description!.isNotEmpty
                  ? Text(category.description!)
                  : null,
              trailing: Text('Items: ${category.displayOrder + 1}'),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Error loading categories: $error'),
        ),
      ),
    );
  }

  Future<void> _showAddCategoryDialog(BuildContext context, String orgId) async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController descriptionController =
        TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Category'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Category Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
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
                  final description = descriptionController.text.trim();

                  if (name.isEmpty) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Category name required')),
                    );
                    return;
                  }

                  // Insert category into Supabase
                  await supa.from('menu_categories').insert({
                    'organization_id': orgId,
                    'name': name,
                    'description': description.isEmpty ? null : description,
                    'display_order': 0,
                    'is_active': true,
                  });

                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Category added!')),
                  );
                },
                child: const Text('Create Category'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}