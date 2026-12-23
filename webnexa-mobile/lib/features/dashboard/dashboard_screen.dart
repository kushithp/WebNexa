import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webnexa-mobile/core/router/app_router.dart';
import 'package:webnexa-mobile/core/supabase/supabase_config.dart';
import 'package:webnexa-mobile/features/auth/presentation/login_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen for auth state changes
    final user = ref.watch(supa.auth).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('WebNexa Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Sign out from Supabase
              await supa.auth.signOut();
              // Navigate to login
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
      body: user == null
          ? const LoginScreen()
          : _buildDashboardContent(context, user),
    );
  }

  Widget _buildDashboardContent(BuildContext context, User user) {
    // Fetch user's organizations
    final orgsFuture = ref.watch(_organizationsProvider(user.id));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(user),
          _buildOrgList(context, orgsFuture),
        ],
      ),
    );
  }

  Widget _buildAppBar(User user) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      title: const Text('My Businesses'),
      leading: const Icon(Icons.business),
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            // TODO: Implement business onboarding
          },
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'Welcome, ${user.fullName ?? user.email.split('@')[0]}',
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildOrgList(BuildContext context, AsyncValue<List<Organization>> orgsFuture) {
    return orgs.when(
      data: (organizations) {
        if (organizations.isEmpty) {
          return _buildEmptyState(context);
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final org = organizations[index];
              return _buildOrgCard(context, org);
            },
            childCount: organizations.length,
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => _buildErrorOrgState(context, error),
    );
  }

  Widget _buildOrgCard(BuildContext context, Organization org) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(org.businessName[0]),
        ),
        title: Text(org.businessName),
        subtitle: Text(org.slug ?? 'No slug'),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          // Navigate to business details/management
          // Navigator.of(context).pushNamed('/business/${org.slug}');
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children [
          const Icon(
            Icons.business_center,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          const Text('No businesses yet'),
          const SizedBox(height: 8),
          const Text(
            'Add your first business via onboarding',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // Navigate to business onboarding
              // Navigator.of(context).pushNamed('/onboarding');
            },
            child: const Text('Add Business'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorOrgState(BuildContext context, Object error) {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Text('Error loading organizations'),
      ),
    );
  }
}

// Provider to fetch user's organizations
final _organizationsProvider =
    FutureProvider.family<List<Organization>, String>((ref, userId) async {
  // Fetch organizations where user is a member
  final response = await supa
      .from('organization_members')
      .select('organization_id')
      .eq('user_id', userId);

  final orgIds = (response as List).map((e) => (e as Map)['organization_id'] as String).toSet();

  // Fetch organization details for each
  final orgs = <Organization>[];
  for (final orgId in orgIds) {
    final orgResponse = await supa
        .from('organizations')
        .select()
        .eq('id', orgId)
        .single();

    orgs.add(Organization.fromMap(orgResponse as Map<String, dynamic>));
  }

  return orgs;
});

// Organization model for the dashboard
class Organization {
  final String id;
  final String businessName;
  final String? slug;
  final String businessType;
  final String logoUrl;
  final String description;
  final String phone;
  final String email;
  final String address;
  final String city;
  final String state;
  final String country;
  final String postalCode;
  final String websiteDomain;
  final String subscriptionPlan;
  final String subscriptionStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  Organization({
    required this.id,
    required this.businessName,
    required this.businessType,
    required this.logoUrl,
    required this.description,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.websiteDomain,
    required this.subscriptionPlan,
    required this.subscriptionStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Organization.fromMap(Map<String, dynamic> map) {
    return Organization(
      id: map['id'] as String,
      businessName: map['business_name'] as String,
      slug: map['slug'] as String?,
      businessType: map['business_type'] as String,
      logoUrl: map['logo_url'] as String,
      description: map['description'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      address: map['address'] as String,
      city: map['city'] as String,
      state: map['state'] as String,
      country: map['country'] as String,
      postalCode: map['postal_code'] as String,
      websiteDomain: map['website_domain'] as String,
      subscriptionPlan: map['subscription_plan'] as String,
      subscriptionStatus: map['subscription_status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}