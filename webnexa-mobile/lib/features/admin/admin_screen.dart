import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:webnexa_mobile/core/providers.dart';
import 'package:webnexa_mobile/core/models/organization.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgId = ref.watch(orgIdProvider);
    final demoMode = ref.watch(demoModeProvider);
    final supa = Supabase.instance.client;

    // State for managing users
    final userSearchController = TextEditingController();
    final usersStream = StreamController<List<Map<String, dynamic>>>.broadcast();

    // Get demo organizations if in demo mode
    final mockOrgsAsync = ref.read(mockOrganizationsProvider);
    final mockOrgs = mockOrgsAsync.value ?? [];
    final demoOrg = demoMode ? mockOrgs.first : null;
    final effectiveOrgId = demoMode ? demoOrg?.id : orgId;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF101D36)),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            const Text(
              'Admin Panel',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF101D36),
              ),
            ),
            if (demoMode) ...[
              const SizedBox(width: 10),
              _buildDemoBadge(),
            ],
          ],
        ),
        actions: [
          if (demoMode)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4263EB).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF4263EB).withOpacity(0.2)),
                  ),
                  child: Text(
                    'Org: ${demoOrg?.businessName ?? 'Pizza Palace'}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4263EB),
                    ),
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.search, color: Color(0xFF101D36)),
              tooltip: 'Search Users',
              onPressed: () {
                _searchUsers(supa, orgId ?? '', userSearchController.text, usersStream);
              },
            ),
        ],
      ),
      body: effectiveOrgId == null
          ? _buildEmptyState('No organization selected', Icons.business_outlined)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrgSelector(context, effectiveOrgId, demoMode ? demoOrg : null),
                  const SizedBox(height: 24),
                  _buildUserManagementSection(
                      context, effectiveOrgId, supa, userSearchController, usersStream, demoMode),
                ],
              ),
            ),
    );
  }

  Widget _buildDemoBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF4263EB).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4263EB).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF4263EB),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'DEMO MODE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4263EB),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrgSelector(BuildContext context, String orgId, Organization? demoOrg) {
    final businessName = demoOrg?.businessName ?? 'Active Organization';
    return _SectionCard(
      title: 'Organization',
      icon: Icons.business_rounded,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4263EB), Color(0xFF5A7CF0)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  businessName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101D36),
                  ),
                ),
                const SizedBox(height: 4),
                if (demoOrg != null)
                  Text(
                    '${demoOrg.city}, ${demoOrg.state} • ${demoOrg.businessType}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF101D36).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF101D36),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Active',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101D36),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserManagementSection(
      BuildContext context,
      String orgId,
      SupabaseClient supa,
      TextEditingController searchController,
      StreamController<List<Map<String, dynamic>>> usersStream,
      bool demoMode,
      ) {
    // Demo users for demo mode
    final demoUsers = [
      {'email': 'owner@pizzapalace.com', 'role': 'admin', 'full_name': 'John Owner'},
      {'email': 'manager@pizzapalace.com', 'role': 'admin', 'full_name': 'Jane Manager'},
      {'email': 'staff@pizzapalace.com', 'role': 'viewer', 'full_name': 'Bob Staff'},
      {'email': 'cashier@pizzapalace.com', 'role': 'viewer', 'full_name': 'Alice Cashier'},
    ];

    return _SectionCard(
      title: 'User Management',
      icon: Icons.people_alt_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!demoMode)
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Search users by email',
                hintText: 'Enter email address',
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF4263EB)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: const Color(0xFFA5B4FC).withOpacity(0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: const Color(0xFFA5B4FC).withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF4263EB), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onSubmitted: (query) =>
                  _searchUsers(supa, orgId, query, usersStream),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFA5B4FC).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: const Color(0xFF4263EB), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Demo mode: User search is disabled. Showing demo users below.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: usersStream.stream,
            builder: (context, snapshot) {
              // In demo mode, use demo users immediately
              final users = demoMode ? demoUsers : (snapshot.hasData ? snapshot.data! : []);
              if (users.isEmpty && !demoMode && snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4263EB).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4263EB)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading users...',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (users.isEmpty && !demoMode) {
                return _buildEmptyState('No users found', Icons.people_outline_rounded);
              }

              return Column(
                children: users.asMap().entries.map((entry) {
                  final index = entry.key;
                  final user = entry.value;
                  return _buildUserTile(user, index, demoMode);
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          if (!demoMode)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showAddUserDialog(context, supa, orgId);
                },
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                label: const Text(
                  'Add User',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4263EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFA5B4FC).withOpacity(0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline_rounded, color: Colors.grey.shade400, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Demo mode: Add user is disabled',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUserTile(Map<String, dynamic> user, int index, bool demoMode) {
    final role = user['role'] as String? ?? 'viewer';
    final isAdmin = role == 'admin';
    final email = user['email'] as String? ?? 'Unknown';
    final name = user['full_name'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFA5B4FC).withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: isAdmin
                  ? const LinearGradient(colors: [Color(0xFF4263EB), Color(0xFF5A7CF0)])
                  : const LinearGradient(colors: [Color(0xFFA5B4FC), Color(0xFFB8C8FC)]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                email.isNotEmpty ? email[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF101D36),
                  ),
                ),
                if (name.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isAdmin
                  ? const Color(0xFF4263EB).withOpacity(0.1)
                  : const Color(0xFFA5B4FC).withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isAdmin
                    ? const Color(0xFF4263EB).withOpacity(0.3)
                    : const Color(0xFFA5B4FC).withOpacity(0.3),
              ),
            ),
            child: Text(
              isAdmin ? 'Admin' : 'Viewer',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isAdmin ? const Color(0xFF4263EB) : const Color(0xFF4263EB),
                letterSpacing: 0.3,
              ),
            ),
          ),
          const SizedBox(width: 12),
          PopupMenuButton<String>(
            onSelected: (value) {
              // Handle role changes
              if (!demoMode) {
                // Could implement role change logic here
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'make_admin',
                child: Row(
                  children: [
                    Icon(
                      Icons.admin_panel_settings_rounded,
                      size: 18,
                      color: isAdmin ? Colors.grey : const Color(0xFF4263EB),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Make Admin',
                      style: TextStyle(
                        color: isAdmin ? Colors.grey : const Color(0xFF101D36),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                enabled: !isAdmin && !demoMode,
              ),
              PopupMenuItem(
                value: 'make_viewer',
                child: Row(
                  children: [
                    Icon(
                      Icons.person_remove_rounded,
                      size: 18,
                      color: !isAdmin ? Colors.grey : Colors.orange,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Make Viewer',
                      style: TextStyle(
                        color: !isAdmin ? Colors.grey : const Color(0xFF101D36),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                enabled: isAdmin && !demoMode,
              ),
            ],
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.more_vert_rounded,
                size: 20,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFA5B4FC).withOpacity(0.2),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Icon(icon, size: 32, color: const Color(0xFFA5B4FC)),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _searchUsers(
      SupabaseClient supa, String orgId, String query,
      StreamController<List<Map<String, dynamic>>> usersStream,
      ) async {
    try {
      if (orgId.isEmpty || query.isEmpty) {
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
            'org_name': userMap['organizations']?['name'] as String? ?? '',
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
    String selectedRole = 'viewer';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Add User',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF101D36),
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.email_rounded, color: Color(0xFF4263EB)),
                  filled: true,
                  fillColor: const Color(0xFFF5F7FB),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Required' : null,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.person_rounded, color: Color(0xFF4263EB)),
                  filled: true,
                  fillColor: const Color(0xFFF5F7FB),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.badge_rounded, color: Color(0xFF4263EB)),
                  filled: true,
                  fillColor: const Color(0xFFF5F7FB),
                ),
                items: const [
                  DropdownMenuItem(value: 'viewer', child: Text('Viewer')),
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                ],
                onChanged: (String? value) {
                  if (value != null) {
                    selectedRole = value;
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey.shade600,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!context.mounted) return;
              Navigator.of(context).pop();

              try {
                await supa.from('users').insert({
                  'email': emailController.text.trim(),
                  'full_name': nameController.text.trim(),
                  'role': selectedRole,
                  'organization_id': orgId,
                });

                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('User added successfully'),
                    backgroundColor: const Color(0xFF101D36),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to add user: $e'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4263EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: const Text('Create User', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4263EB).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: const Color(0xFF4263EB), size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101D36),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}