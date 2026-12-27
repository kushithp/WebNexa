import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:webnexa_mobile/core/providers.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgId = ref.watch(orgIdProvider);
    final supa = Supabase.instance.client;

    // State for managing users
    final userSearchController = TextEditingController();
    final usersStream = StreamController<List<Map<String, dynamic>>>.broadcast();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search Users',
            onPressed: () {
              _searchUsers(supa, orgId ?? '', userSearchController.text, usersStream);
            },
          ),
        ],
      ),
      body: orgId == null
          ? const Center(child: Text('No organization selected'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrgSelector(context, orgId!),
                  const Divider(height: 32),
                  _buildUserManagementSection(
                      context, orgId, supa, userSearchController, usersStream),
                ],
              ),
            ),
    );
  }

  Widget _buildOrgSelector(BuildContext context, String orgId) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.business, color: Color(0xFF101D36), size: 20),
            const SizedBox(width: 8),
            const Text(
              'Organization:',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            Text(
              'Active',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF4263EB),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserManagementSection(
      BuildContext context,
      String orgId,
      SupabaseClient supa,
      TextEditingController searchController,
      StreamController<List<Map<String, dynamic>>> usersStream,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'User Management',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: 'Search users by email',
                border: OutlineInputBorder(),
                hintText: 'Enter email address',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (query) =>
                  _searchUsers(supa, orgId, query, usersStream),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: usersStream.stream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
                }

                final users = snapshot.hasData ? snapshot.data! : [];
                if (users.isEmpty) {
                  return const Text(
                    'No users found',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return ListTile(
                      leading: const Icon(Icons.person_outline, color: Color(0xFF4263EB)),
                      title: Text(user['email'] as String? ?? 'Unknown'),
                      subtitle: Text(
                        'Role: ${user['role'] as String? ?? 'viewer'}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          // Handle role changes
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'make_admin',
                            child: Row(
                              children: [
                                Icon(Icons.admin_panel_settings, size: 16),
                                SizedBox(width: 4),
                                Text('Make Admin'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'make_viewer',
                            child: Row(
                              children: [
                                Icon(Icons.person_remove, size: 16),
                                SizedBox(width: 4),
                                Text('Make Viewer'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                _showAddUserDialog(context, supa, orgId);
              },
              icon: const Icon(Icons.person_add),
              label: const Text('Add User'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _searchUsers(
      SupabaseClient supa, String orgId, String query,
      StreamController<List<Map<String, dynamic>>> usersStream,
      ) async {
    try {
      if (orgId == null || query.isEmpty) {
        usersStream.sink.add([]);
        return;
      }

      final response = await supa
          .from('users')
          .select('*, organizations(*)')
          .eq('organization_id', orgId)
          .ilike('email', '%$query%');

      final users = <Map<String, dynamic>>[];
      if (response is List) {
        for (final user in response) {
          final userMap = user as Map<String, dynamic>;
          users.add({
            'email': userMap['email'] as String? ?? '',
            'role': userMap['role'] as String? ?? 'viewer',
            'full_name': userMap['full_name'] as String? ?? '',
            'org_name': userMap['organizations']['name'] as String? ?? '',
          });
        }
      }

      usersStream.sink.add(users);
    } catch (e) {
      usersStream.sink.add([]);
    }
  }

  Future<void> _showAddUserDialog(
      BuildContext context, SupabaseClient supa, String? orgId) async {
    final emailController = TextEditingController();
    final nameController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add User'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: 'viewer',
                decoration: const InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'viewer', child: Text('Viewer')),
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                ],
                onChanged: (String? value) {
                  if (value != null) {
                    // role selection handled
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(_).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!context.mounted) return;
              Navigator.of(_).pop();

              try {
                await supa.from('users').insert({
                  'email': emailController.text.trim(),
                  'full_name': nameController.text.trim(),
                  'role': 'viewer',
                  'organization_id': orgId,
                });

                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('User added successfully')),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Failed to add user: $e'),
                      backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Create User'),
          ),
        ],
      ),
    );
  }
}