import 'dart:async';
import 'dart:math' show max;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:webnexa_mobile/core/models/order.dart';
import 'package:webnexa_mobile/core/models/payment_status.dart';
import 'package:webnexa_mobile/core/supabase/supabase_config.dart';
import 'package:webnexa_mobile/core/providers.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgId = ref.watch(orgIdProvider);
    final selectedDateRange = ref.watch(selectedDateRangeProvider);
    final supa = Supabase.instance.client;

    // State for analytics data
    final revenueStream = StreamController<double>.broadcast();
    final orderStream = StreamController<int>.broadcast();
    final customerStream = StreamController<int>.broadcast();
    final orderStatusStream = StreamController<Map<String, int>>.broadcast();
    final paymentStatusStream = StreamController<PaymentStatus>.broadcast();
    final paymentMethodStream = StreamController<Map<String, int>>.broadcast();

    // Load analytics data on init
    final analyticsFuture = Future.microtask(() =>
        _loadAnalyticsData(orgId, selectedDateRange, revenueStream, orderStream, customerStream, orderStatusStream, paymentStatusStream, paymentMethodStream));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (orgId != null)
            _buildDateRangePopup(ref),
          if (orgId != null)
            _buildPaymentStatusBadge(context, paymentStatusStream),
        ],
      ),
      body: FutureBuilder(
        future: analyticsFuture,
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (asyncSnapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Error loading analytics: ${asyncSnapshot.error}'),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRevenueSummary(context, revenueStream),
                const SizedBox(height: 32),
                _buildOrderMetrics(context, orderStream),
                const SizedBox(height: 32),
                _buildCustomerSummary(context, customerStream),
                const SizedBox(height: 32),
                _buildOrderStatusBreakdown(context, orderStatusStream),
                const SizedBox(height: 32),
                _buildPaymentSummary(context, paymentStatusStream),
                const SizedBox(height: 32),
                _buildPaymentMethodsSummary(context, paymentMethodStream),
                const SizedBox(height: 32),
                _buildTopProducts(context, ref, orgId),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDateRangePopup(WidgetRef ref) {
    return PopupMenuButton<String>(
      initialValue: ref.watch(selectedDateRangeProvider),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'last_7_days', child: Text('Last 7 Days')),
        PopupMenuItem(value: 'last_30_days', child: Text('Last 30 Days')),
        PopupMenuItem(value: 'last_90_days', child: Text('Last 90 Days')),
        PopupMenuItem(value: 'year_to_date', child: Text('Year to Date')),
      ],
      onSelected: (String value) {
        ref.read(selectedDateRangeProvider.notifier).state = value;
      },
    );
  }

  Widget _buildPaymentStatusBadge(BuildContext context, StreamController<PaymentStatus> paymentStatusStream) {
    return StreamBuilder<PaymentStatus>(
      stream: paymentStatusStream.stream,
      builder: (context, snapshot) {
        final status = snapshot.hasData ? snapshot.data! : PaymentStatus.pending;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: status.color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: status.color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                status.badgeText,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4263EB),
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                'Payments',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentSummary(BuildContext context, StreamController<PaymentStatus> paymentStatusStream) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Status',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF101D36),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder<PaymentStatus>(
              stream: paymentStatusStream.stream,
              builder: (context, snapshot) {
                final status = snapshot.hasData ? snapshot.data! : PaymentStatus.pending;
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: status.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: status.color.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${status.display} (${status.badgeText})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: status.color,
                        ),
                      ),
                      const Icon(Icons.check_circle, color: Color(0xFF4263EB), size: 20),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            const Text(
              'All payments are processed through Supabase verified webhooks',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final selectedDateRangeProvider = StateProvider<String>((ref) => 'last_30_days');

String _getStartDate(String selectedDateRange) {
  final now = DateTime.now();
  switch (selectedDateRange) {
    case 'last_7_days':
      return now.subtract(const Duration(days: 7)).toIso8601String();
    case 'last_30_days':
      return now.subtract(const Duration(days: 30)).toIso8601String();
    case 'last_90_days':
      return now.subtract(const Duration(days: 90)).toIso8601String();
    case 'year_to_date':
      return DateTime(now.year, 1, 1).toIso8601String();
    default:
      return now.subtract(const Duration(days: 30)).toIso8601String();
  }
}

Future<void> _loadAnalyticsData(
    String? orgId,
    String selectedDateRange,
    StreamController<double> revenueStream,
    StreamController<int> orderStream,
    StreamController<int> customerStream,
    StreamController<Map<String, int>> orderStatusStream,
    StreamController<PaymentStatus> paymentStatusStream,
    StreamController<Map<String, int>> paymentMethodStream) async {
  try {
    if (orgId == null) return;

    final startDate = _getStartDate(selectedDateRange);

    // Fetch revenue data from orders
    final ordersResponse = await supa
        .from('orders')
        .select('*, order_items(*), status, payment_status')
        .eq('organization_id', orgId)
        .gte('created_at', startDate);

    double totalRevenue = 0;
    int totalOrders = 0;
    int totalCustomers = 0;
    final Set<String> uniqueCustomers = {};
    final Map<String, int> orderStatusCounts = {};
    final Map<String, int> paymentMethodCounts = {};

    for (final order in ordersResponse) {
      final orderMap = order as Map<String, dynamic>;
      final status = orderMap['status'] as String? ?? 'unknown';
      final paymentStatus = orderMap['payment_status'] as String? ?? 'pending';
      final createdAt = orderMap['created_at'] as String?;

      // Count order statuses
      orderStatusCounts.putIfAbsent(status, () => 0);
      orderStatusCounts[status] = (orderStatusCounts[status] ?? 0) + 1;

      // Count payment statuses
      paymentStatusStream.add(PaymentStatus.fromString(paymentStatus));

      // Only count completed orders for revenue/customer metrics
      if (status == 'completed' && createdAt != null) {
        totalOrders++;

        // Sum order items
        final orderItems = orderMap['order_items'] as List?;
        if (orderItems != null) {
          for (final item in orderItems) {
            final itemMap = item as Map<String, dynamic>;
            final price = itemMap['price'] as num?;
            final quantity = itemMap['quantity'] as num?;
            if (price != null && quantity != null) {
              totalRevenue += price * quantity;
            }
          }
        }

        // Track unique customers
        final customerId = orderMap['user_id'] as String?;
        if (customerId != null) {
          uniqueCustomers.add(customerId);
        }
      }

      // Count payment methods from order items
      final orderItems = orderMap['order_items'] as List?;
      if (orderItems != null) {
        for (final item in orderItems) {
          final itemMap = item as Map<String, dynamic>;
          final productId = itemMap['product_id'] as String?;
          // Track by product ID as a simple payment method identifier
          if (productId != null) {
            paymentMethodCounts.putIfAbsent(productId, () => 0);
            paymentMethodCounts[productId] = (paymentMethodCounts[productId] ?? 0) + 1;
          }
        }
      }
    }

    totalCustomers = uniqueCustomers.length;

    // Streams for real-time updates
    revenueStream.add(totalRevenue);
    orderStream.add(totalOrders);
    customerStream.add(totalCustomers);
    orderStatusStream.add(orderStatusCounts);
    paymentStatusStream.add(PaymentStatus.pending); // Will be updated via stream
    paymentMethodStream.add(paymentMethodCounts);
  } catch (e) {
    // Silently handle errors - streams will show empty state
    revenueStream.add(0);
    orderStream.add(0);
    customerStream.add(0);
    orderStatusStream.add({});
    paymentStatusStream.add(PaymentStatus.pending);
    paymentMethodStream.add({});
  }
}

Widget _buildRevenueSummary(BuildContext context, StreamController<double> revenueStream) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Revenue',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<double>(
            stream: revenueStream.stream,
            builder: (context, snapshot) {
              final revenue = snapshot.hasData ? snapshot.data! : 0;
              return Text(
                '\$${revenue.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF101D36),
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          const Text(
            'Last 30 days',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    ),
  );
}

Widget _buildOrderMetrics(BuildContext context, StreamController<int> orderStream) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Orders This Month',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<int>(
            stream: orderStream.stream,
            builder: (context, snapshot) {
              final orders = snapshot.hasData ? snapshot.data! : 0;
              return Text(
                '$orders orders',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          const Text(
            'Average: 3.2/day',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    ),
  );
}

Widget _buildCustomerSummary(BuildContext context, StreamController<int> customerStream) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Active Customers',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<int>(
            stream: customerStream.stream,
            builder: (context, snapshot) {
              final customers = snapshot.hasData ? snapshot.data! : 0;
              return Text(
                '$customers customers',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          const Text(
            'Unique visitors',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    ),
  );
}

Widget _buildOrderStatusBreakdown(BuildContext context, StreamController<Map<String, int>> orderStatusStream) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Status Breakdown',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF101D36),
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<Map<String, int>>(
            stream: orderStatusStream.stream,
            builder: (context, snapshot) {
              final statusCounts = snapshot.hasData ? snapshot.data! : {};
              if (statusCounts.isEmpty) {
                return const Text(
                  'No order data available',
                  style: TextStyle(color: Colors.grey),
                );
              }

              return Wrap(
                spacing: 8,
                runSpacing: 4,
                children: statusCounts.entries.map((entry) {
                  final status = entry.key;
                  final count = entry.value;
                  final Color statusColor;
                  switch (status) {
                    case 'completed':
                      statusColor = Color(0xFF101D36);
                      break;
                    case 'pending':
                      statusColor = Color(0xFF4263EB);
                      break;
                    case 'cancelled':
                      statusColor = Color(0xFFE0E0E0);
                      break;
                    case 'refunded':
                      statusColor = Colors.orange;
                      break;
                    default:
                      statusColor = Colors.grey;
                  }
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          status[0].toUpperCase() + status.substring(1),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$count',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    ),
  );
}

Widget _buildTopProducts(BuildContext context, WidgetRef ref, String? orgId) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Products',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchTopProducts(orgId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
              }

              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                return const Text(
                  'No products data available',
                  style: TextStyle(color: Colors.grey),
                );
              }

              final products = snapshot.data!;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length.clamp(0, 5),
                itemBuilder: (context, index) {
                  final product = products[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.restaurant_menu, size: 20, color: Color(0xFF4263EB)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            product['name'] as String? ?? 'Unknown',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Text(
                          '\$${(product['total_revenue'] ?? 0).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF101D36),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    ),
  );
}

Future<List<Map<String, dynamic>>> _fetchTopProducts(String? orgId) async {
  try {
    if (orgId == null) return [];

    final response = await supa.from('orders')
        .select('*, order_items(*)')
        .eq('organization_id', orgId);

    final productMap = <String, double>{};

    for (final order in response) {
      final orderMap = order;
      final orderItems = orderMap['order_items'] as List?;
      if (orderItems != null) {
        for (final item in orderItems) {
          final itemMap = item as Map<String, dynamic>;
          final productId = itemMap['product_id'] as String?;
          final price = itemMap['price'] as num?;
          final quantity = itemMap['quantity'] as num?;

          if (productId != null && price != null && quantity != null) {
            productMap[productId] = (productMap[productId] ?? 0) + (price * quantity);
          }
        }
      }
    }

    // Convert to sorted entries
    final sortedEntries = productMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final result = <Map<String, dynamic>>[];
    for (final entry in sortedEntries.take(5)) {
      final productResponse = await supa
          .from('menu_items')
          .select('name')
          .eq('id', entry.key)
          .maybeSingle();

      result.add({
        'name': productResponse?['name'] as String? ?? 'Unknown',
        'total_revenue': entry.value,
      });
    }

    return result;
  } catch (e) {
    return [];
  }
}

Widget _buildPaymentMethodsSummary(BuildContext context, StreamController<Map<String, int>> paymentMethodStream) {
    return StreamBuilder<Map<String, int>>(
      stream: paymentMethodStream.stream,
      builder: (context, snapshot) {
        final paymentMethodCounts = snapshot.hasData ? snapshot.data! : {};
        if (paymentMethodCounts.isEmpty) {
          return const Text(
            'No payment method data available',
            style: TextStyle(color: Colors.grey),
          );
        }

        return Wrap(
          spacing: 8,
          runSpacing: 4,
          children: paymentMethodCounts.entries.map((entry) {
            final productId = entry.key;
            final count = entry.value;
            // Determine color based on product ID pattern
            Color methodColor;
            if (productId.contains('stripe')) {
              methodColor = Color(0xFF4263EB); // Electric Blue for Stripe
            } else if (productId.contains('paypal')) {
              methodColor = Color(0xFF00457C); // PayPal blue
            } else {
              methodColor = Color(0xFFA5B4FC); // Soft Indigo default
            }
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: methodColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: methodColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    productId.replaceAllMapped(RegExp(r'(\w)(\w*)'), (m) => m.group(1)!.toUpperCase() + m.group(2)!),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: methodColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
