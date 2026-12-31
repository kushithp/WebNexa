import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webnexa_mobile/core/models/organization.dart';
import 'package:webnexa_mobile/core/models/order.dart';
import 'package:webnexa_mobile/core/models/order_item.dart';
import 'package:webnexa_mobile/core/models/payment_status.dart';

/// Provider for organization ID - tracks the currently selected organization
final orgIdProvider = StateProvider<String?>((ref) => null);

/// Demo mode flag - enables the app to run without authentication
final demoModeProvider = StateProvider<bool>((ref) => false);

/// Mock organizations for demo mode
final mockOrganizationsProvider = Provider<AsyncValue<List<Organization>>>((ref) => AsyncValue.data([
  Organization(
    id: 'demo-org-1',
    businessName: 'Pizza Palace',
    slug: 'pizza-palace',
    businessType: 'restaurant',
    logoUrl: '',
    description: 'Best pizza in town',
    phone: '+1-555-0101',
    email: 'pizza@demo.com',
    address: '123 Main St',
    city: 'New York',
    state: 'NY',
    country: 'USA',
    postalCode: '10001',
    websiteDomain: '',
    subscriptionPlan: 'pro',
    subscriptionStatus: 'active',
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
  Organization(
    id: 'demo-org-2',
    businessName: 'Burger Barn',
    slug: 'burger-barn',
    businessType: 'fast-food',
    logoUrl: '',
    description: 'Juicy burgers & fries',
    phone: '+1-555-0102',
    email: 'burger@demo.com',
    address: '456 Oak Ave',
    city: 'Los Angeles',
    state: 'CA',
    country: 'USA',
    postalCode: '90001',
    websiteDomain: '',
    subscriptionPlan: 'starter',
    subscriptionStatus: 'active',
    createdAt: DateTime.now().subtract(const Duration(days: 15)),
    updatedAt: DateTime.now(),
  ),
  Organization(
    id: 'demo-org-3',
    businessName: 'Sushi Spot',
    slug: 'sushi-spot',
    businessType: 'restaurant',
    logoUrl: '',
    description: 'Fresh sushi daily',
    phone: '+1-555-0103',
    email: 'sushi@demo.com',
    address: '789 Elm Blvd',
    city: 'Chicago',
    state: 'IL',
    country: 'USA',
    postalCode: '60601',
    websiteDomain: '',
    subscriptionPlan: 'enterprise',
    subscriptionStatus: 'active',
    createdAt: DateTime.now().subtract(const Duration(days: 7)),
    updatedAt: DateTime.now(),
  ),
]));

/// Mock categories for demo mode
final mockCategoriesProvider = Provider<AsyncValue<List<MenuCategory>>>((ref) => AsyncValue.data([
  MenuCategory(
    id: 'cat-1',
    organizationId: 'demo-org-1',
    name: 'Pizzas',
    description: 'Classic and specialty pizzas',
    imageUrl: null,
    displayOrder: 1,
    isActive: true,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
  MenuCategory(
    id: 'cat-2',
    organizationId: 'demo-org-1',
    name: 'Appetizers',
    description: 'Start your meal right',
    imageUrl: null,
    displayOrder: 2,
    isActive: true,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
  MenuCategory(
    id: 'cat-3',
    organizationId: 'demo-org-1',
    name: 'Drinks',
    description: 'Beverages',
    imageUrl: null,
    displayOrder: 3,
    isActive: true,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
]));

/// Mock menu items for demo mode
final mockMenuItemsProvider = Provider<AsyncValue<List<MenuItem>>>((ref) => AsyncValue.data([
  MenuItem(
    id: 'item-1',
    organizationId: 'demo-org-1',
    categoryId: 'cat-1',
    name: 'Margherita Pizza',
    description: 'Fresh mozzarella, tomato sauce, basil',
    price: 14.99,
    imageUrl: null,
    isAvailable: true,
    isFeatured: true,
    displayOrder: 1,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
  MenuItem(
    id: 'item-2',
    organizationId: 'demo-org-1',
    categoryId: 'cat-1',
    name: 'Pepperoni Pizza',
    description: 'Classic pepperoni with mozzarella',
    price: 16.99,
    imageUrl: null,
    isAvailable: true,
    isFeatured: true,
    displayOrder: 2,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
  MenuItem(
    id: 'item-3',
    organizationId: 'demo-org-1',
    categoryId: 'cat-1',
    name: 'BBQ Chicken Pizza',
    description: 'Grilled chicken, BBQ sauce, red onions',
    price: 18.99,
    imageUrl: null,
    isAvailable: true,
    isFeatured: false,
    displayOrder: 3,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
  MenuItem(
    id: 'item-4',
    organizationId: 'demo-org-1',
    categoryId: 'cat-2',
    name: 'Garlic Knots',
    description: 'Warm garlic knots with marinara',
    price: 6.99,
    imageUrl: null,
    isAvailable: true,
    isFeatured: false,
    displayOrder: 1,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
  MenuItem(
    id: 'item-5',
    organizationId: 'demo-org-1',
    categoryId: 'cat-2',
    name: 'Mozzarella Sticks',
    description: 'Crispy breaded mozzarella with marinara',
    price: 8.99,
    imageUrl: null,
    isAvailable: true,
    isFeatured: false,
    displayOrder: 2,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
  MenuItem(
    id: 'item-6',
    organizationId: 'demo-org-1',
    categoryId: 'cat-3',
    name: 'Coca Cola',
    description: 'Classic Coke',
    price: 2.99,
    imageUrl: null,
    isAvailable: true,
    isFeatured: false,
    displayOrder: 1,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
]));

/// Mock orders for demo mode
final mockOrdersProvider = Provider<AsyncValue<List<Order>>>((ref) => AsyncValue.data([
  Order(
    id: 'order-1',
    organizationId: 'demo-org-1',
    userId: 'demo-user-1',
    status: 'completed',
    paymentStatus: PaymentStatus.completed,
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    totalAmount: 35.97,
    orderItems: [
      OrderItem(id: 'oi-1', orderId: 'order-1', productId: 'item-1', productName: 'Margherita Pizza', price: 14.99, quantity: 2),
      OrderItem(id: 'oi-2', orderId: 'order-1', productId: 'item-6', productName: 'Coca Cola', price: 2.99, quantity: 2),
    ],
  ),
  Order(
    id: 'order-2',
    organizationId: 'demo-org-1',
    userId: 'demo-user-2',
    status: 'pending',
    paymentStatus: PaymentStatus.pending,
    createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 5)),
    totalAmount: 25.98,
    orderItems: [
      OrderItem(id: 'oi-3', orderId: 'order-2', productId: 'item-2', productName: 'Pepperoni Pizza', price: 16.99, quantity: 1),
      OrderItem(id: 'oi-4', orderId: 'order-2', productId: 'item-4', productName: 'Garlic Knots', price: 6.99, quantity: 1),
    ],
  ),
  Order(
    id: 'order-3',
    organizationId: 'demo-org-1',
    userId: 'demo-user-3',
    status: 'completed',
    paymentStatus: PaymentStatus.completed,
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    updatedAt: DateTime.now().subtract(const Duration(days: 2)),
    totalAmount: 42.96,
    orderItems: [
      OrderItem(id: 'oi-5', orderId: 'order-3', productId: 'item-3', productName: 'BBQ Chicken Pizza', price: 18.99, quantity: 2),
    ],
  ),
  Order(
    id: 'order-4',
    organizationId: 'demo-org-1',
    userId: 'demo-user-4',
    status: 'cancelled',
    paymentStatus: PaymentStatus.refunded,
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    updatedAt: DateTime.now().subtract(const Duration(days: 3)),
    totalAmount: 18.99,
    orderItems: [
      OrderItem(id: 'oi-6', orderId: 'order-4', productId: 'item-5', productName: 'Mozzarella Sticks', price: 8.99, quantity: 1),
    ],
  ),
  Order(
    id: 'order-5',
    organizationId: 'demo-org-1',
    userId: 'demo-user-5',
    status: 'completed',
    paymentStatus: PaymentStatus.completed,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    updatedAt: DateTime.now().subtract(const Duration(days: 5)),
    totalAmount: 28.98,
    orderItems: [
      OrderItem(id: 'oi-7', orderId: 'order-5', productId: 'item-1', productName: 'Margherita Pizza', price: 14.99, quantity: 1),
      OrderItem(id: 'oi-8', orderId: 'order-5', productId: 'item-6', productName: 'Coca Cola', price: 2.99, quantity: 2),
    ],
  ),
]));

/// Mock order items for demo mode (flat list for easy access)
final mockOrderItemsProvider = Provider<AsyncValue<List<OrderItem>>>((ref) {
  final ordersAsync = ref.read(mockOrdersProvider);
  return ordersAsync.whenData((orders) {
    final items = <OrderItem>[];
    for (final order in orders) {
      items.addAll(order.orderItems);
    }
    return items;
  });
});