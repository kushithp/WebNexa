import 'package:meta/meta.dart';

/// A business organization (tenant) in WebNexa.
class Organization {
  final String id;
  final String businessName;
  final String? slug;
  final String? businessType;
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

  const Organization({
    required this.id,
    required this.businessName,
    this.slug,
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
      businessType: map['business_type'] as String?,
      logoUrl: map['logo_url'] as String? ?? '',
      description: map['description'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String? ?? '',
      address: map['address'] as String? ?? '',
      city: map['city'] as String? ?? '',
      state: map['state'] as String? ?? '',
      country: map['country'] as String? ?? '',
      postalCode: map['postal_code'] as String? ?? '',
      websiteDomain: map['website_domain'] as String? ?? '',
      subscriptionPlan: map['subscription_plan'] as String? ?? 'starter',
      subscriptionStatus:
          map['subscription_status'] as String? ?? 'active',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  String toString() => 'Organization(id: $id, businessName: $businessName)';
}

@immutable
class MenuCategory {
  final String id;
  final String organizationId;
  final String name;
  final String? description;
  final String? imageUrl;
  final int displayOrder;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MenuCategory({
    required this.id,
    required this.organizationId,
    required this.name,
    this.description,
    this.imageUrl,
    this.displayOrder = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MenuCategory.fromMap(Map<String, dynamic> map) {
    return MenuCategory(
      id: map['id'] as String,
      organizationId: map['organization_id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String?,
      displayOrder: (map['display_order'] as num?)?.toInt() ?? 0,
      isActive: map['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  String toString() => 'MenuCategory(id: $id, name: $name)';
}

@immutable
class MenuItem {
  final String id;
  final String organizationId;
  final String? categoryId;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool isAvailable;
  final bool isFeatured;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MenuItem({
    required this.id,
    required this.organizationId,
    this.categoryId,
    required this.name,
    this.description,
    this.price = 0,
    this.imageUrl,
    this.isAvailable = true,
    this.isFeatured = false,
    this.displayOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'] as String,
      organizationId: map['organization_id'] as String,
      categoryId: map['category_id'] as String?,
      name: map['name'] as String,
      description: map['description'] as String?,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      imageUrl: map['image_url'] as String?,
      isAvailable: map['is_available'] as bool? ?? true,
      isFeatured: map['is_featured'] as bool? ?? false,
      displayOrder: (map['display_order'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  String toString() => 'MenuItem(id: $id, name: $name, price: $price)';
}
