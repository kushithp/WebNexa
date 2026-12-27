import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webnexa_mobile/core/providers.dart';

class WebsiteScreen extends ConsumerWidget {
  const WebsiteScreen({super.key});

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
        title: const Text('Website Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: 'Save Changes',
            onPressed: () {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Website settings saved')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBrandingSection(context, ref),
            const SizedBox(height: 32),
            _buildColorSchemeSection(context, ref),
            const SizedBox(height: 32),
            _buildFontSection(context, ref),
            const SizedBox(height: 32),
            _buildContentSettingsSection(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandingSection(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Branding',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Site Name',
                border: OutlineInputBorder(),
                hintText: 'e.g., My Business',
              ),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Site Description',
                border: OutlineInputBorder(),
                hintText: 'e.g., Premium restaurant since 2020',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Logo URL: '),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Enter logo image URL',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Current Theme',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(0xFF101D36),
                child: Text('MN', style: TextStyle(color: Colors.white)),
              ),
              title: Text('Midnight Navy'),
              subtitle: Text('Primary color'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSchemeSection(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Color Scheme',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildColorTile(
              context,
              'Midnight Navy',
              Color(0xFF101D36),
              Icons.color_lens,
            ),
            _buildColorTile(
              context,
              'Electric Blue',
              Color(0xFF4263EB),
              Icons.color_lens,
            ),
            _buildColorTile(
              context,
              'Soft Indigo',
              Color(0xFFA5B4FC),
              Icons.color_lens,
            ),
            _buildColorTile(
              context,
              'Cloud White',
              Color(0xFFF5F7FB),
              Icons.color_lens,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorTile(
      BuildContext context, String name, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        title: Text(name),
        trailing: const Icon(Icons.check),
        onTap: () {
          // Handle color selection
        },
      ),
    );
  }

  Widget _buildFontSection(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Typography',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Primary Font',
                border: OutlineInputBorder(),
              ),
              value: 'Inter',
              items: const [
                DropdownMenuItem(value: 'Inter', child: Text('Inter')),
                DropdownMenuItem(value: 'Manrope', child: Text('Manrope')),
              ],
              onChanged: (String? newValue) {
                // Handle font selection
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentSettingsSection(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Content Settings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Enable Blog'),
              subtitle: const Text('Add a blog section to your website'),
              value: true,
              onChanged: (bool value) {
                // Handle blog enable/disable
              },
            ),
            SwitchListTile(
              title: const Text('Enable Newsletter'),
              subtitle: const Text('Collect email subscriptions'),
              value: true,
              onChanged: (bool value) {
                // Handle newsletter enable/disable
              },
            ),
          ],
        ),
      ),
    );
  }
}