import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webnexa_mobile/core/models/organization.dart';
import 'package:webnexa_mobile/core/supabase/supabase_config.dart';
import 'package:webnexa_mobile/core/providers.dart';

// Brand Colors
const Color midnightNavy = Color(0xFF101D36);
const Color electricBlue = Color(0xFF4263EB);
const Color softIndigo = Color(0xFFA5B4FC);
const Color cloudWhite = Color(0xFFF5F7FB);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoMode = ref.watch(demoModeProvider);
    final session = supa.auth.currentSession;
    final user = session?.user;

    if (!demoMode && user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final organizationsAsync = demoMode
        ? ref.watch(mockOrganizationsProvider)
        : ref.watch(organizationsProvider(user!.id));

    return Scaffold(
      backgroundColor: cloudWhite,
      appBar: AppBar(
        title: const Text(
          'My Businesses',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: midnightNavy,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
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
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: electricBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.add_rounded, color: electricBlue, size: 22),
            ),
            tooltip: 'Add Business',
            onPressed: () => context.go('/onboarding'),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                demoMode ? Icons.science_outlined : Icons.logout_rounded,
                color: demoMode ? electricBlue : Colors.red,
                size: 22,
              ),
            ),
            tooltip: demoMode ? 'Exit Demo Mode' : 'Sign Out',
            onPressed: () async {
              if (demoMode) {
                ref.read(demoModeProvider.notifier).state = false;
              } else {
                await supa.auth.signOut();
              }
              if (context.mounted) context.go('/login');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: organizationsAsync.when(
        data: (orgs) {
          if (orgs.isEmpty) {
            return _EmptyState(onAdd: () => context.go('/onboarding'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orgs.length,
            itemBuilder: (context, index) => _OrgCard(
              org: orgs[index],
              onTap: () => context.go(
                '/business/${orgs[index].id}/products',
              ),
            ),
          );
        },
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: electricBlue),
              SizedBox(height: 16),
              Text('Loading businesses...', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        error: (error, _) => Center(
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
                  'Unable to load businesses',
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
                  onPressed: () => ref.invalidate(organizationsProvider(user!.id)),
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/onboarding'),
        backgroundColor: midnightNavy,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_business_rounded, size: 22),
        label: const Text(
          'Add Business',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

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
                Icons.business_center_rounded,
                size: 56,
                color: electricBlue,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'No Businesses Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: midnightNavy,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Get started by creating your first business.\nYou\'ll be able to manage products, track orders,\nand view analytics all in one place.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 15,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 32),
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
                'Create Your First Business',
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
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                // Could navigate to a demo/org template selection
              },
              child: Text(
                'Or explore demo data',
                style: TextStyle(
                  color: electricBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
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
    final initial = org.businessName.isNotEmpty
        ? org.businessName[0].toUpperCase()
        : '?';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shadowColor: midnightNavy.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [electricBlue, Color(0xFF6366F1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      org.businessName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: midnightNavy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: softIndigo.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            org.slug ?? 'No slug',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: electricBlue,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        if (org.businessType != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            org.businessType!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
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
