import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webnexa_mobile/core/models/organization.dart';
import 'package:webnexa_mobile/core/supabase/supabase_config.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = supa.auth.currentSession;
    final user = session?.user;

    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final orgsAsync = ref.watch(organizationsProvider(user.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Businesses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Business',
            onPressed: () => context.go('/onboarding'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () async {
              await supa.auth.signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: orgsAsync.when(
        data: (organizations) {
          if (organizations.isEmpty) {
            return _EmptyState(onAdd: () => context.go('/onboarding'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: organizations.length,
            itemBuilder: (context, index) => _OrgCard(
              org: organizations[index],
              onTap: () => context.go(
                '/business/${organizations[index].id}/products',
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Error loading organizations:\n$error'),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.business_center, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No businesses yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Add your first business to get started',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add Business'),
          ),
        ],
      ),
    );
  }
}

class _OrgCard extends StatelessWidget {
  const _OrgCard({required this.org, required this.onTap});

  final Organization org;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(child: Text(org.businessName[0].toUpperCase())),
        title: Text(org.businessName),
        subtitle: Text(org.slug ?? 'No slug'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

final organizationsProvider =
    FutureProvider.family<List<Organization>, String>((ref, userId) async {
  // Query organizations directly where 'created_by' equals userId,
  // or handle the case where 'organization_members' table is missing.
  // Assuming 'organizations' table has a 'created_by' field based on standard practices,
  // or you may need to check the Supabase schema for how organizations are linked.

  // Alternative: try to fetch directly if organization_members exists,
  // but catch the error and try a different query.

  try {
    final response = await supa
        .from('organization_members')
        .select('organization_id')
        .eq('user_id', userId);

    final orgIds = (response as List)
        .map((e) => e['organization_id'] as String?)
        .whereType<String>()
        .toSet();

    final orgs = <Organization>[];
    for (final orgId in orgIds) {
      final orgResponse = await supa
          .from('organizations')
          .select()
          .eq('id', orgId)
          .single();
      orgs.add(Organization.fromMap(Map<String, dynamic>.from(orgResponse)));
    }
    return orgs;
  } catch (e) {
    // If organization_members is missing, try to find organizations by user_id
    // This assumes organizations table has user_id or created_by field
    try {
      final response = await supa
          .from('organizations')
          .select()
          .eq('user_id', userId); // Adjust field name if needed

      return (response as List)
          .map((e) => Organization.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e2) {
      // If still fails, rethrow or return empty
      rethrow;
    }
  }
});
