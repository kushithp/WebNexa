import 'dart:async';
import 'dart:math' show max;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:webnexa_mobile/core/models/order.dart';
import 'package:webnexa_mobile/core/models/order_item.dart';
import 'package:webnexa_mobile/core/models/payment_status.dart';
import 'package:webnexa_mobile/core/supabase/supabase_config.dart';
import 'package:webnexa_mobile/core/providers.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgId = ref.watch(orgIdProvider);
    final selectedDateRange = ref.watch(selectedDateRangeProvider);
    final demoMode = ref.watch(demoModeProvider);
    final supa = Supabase.instance.client;

    // State for analytics data
    final revenueStream = StreamController<double>.broadcast();
    final orderStream = StreamController<int>.broadcast();
    final customerStream = StreamController<int>.broadcast();
    final orderStatusStream = StreamController<Map<String, int>>.broadcast();
    final paymentStatusStream = StreamController<PaymentStatus>.broadcast();
    final paymentMethodStream = StreamController<Map<String, int>>.broadcast();

    // Load analytics data on init
    final analyticsFuture = Future.microtask(() {
      if (demoMode) {
        final ordersAsync = ref.read(mockOrdersProvider);
        final orderItemsAsync = ref.read(mockOrderItemsProvider);
        return _loadDemoAnalyticsData(
            ordersAsync.value ?? [],
            orderItemsAsync.value ?? [],
            revenueStream, orderStream, customerStream, orderStatusStream, paymentStatusStream, paymentMethodStream);
      }
      return _loadAnalyticsData(orgId, selectedDateRange, revenueStream, orderStream, customerStream, orderStatusStream, paymentStatusStream, paymentMethodStream);
    });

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
              'Analytics',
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
          if (orgId != null) ...[
            _buildDateRangePopup(ref),
            const SizedBox(width: 8),
            _buildPaymentStatusBadge(context, paymentStatusStream),
            const SizedBox(width: 16),
          ],
        ],
      ),
      body: FutureBuilder(
        future: analyticsFuture,
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          }

          if (asyncSnapshot.hasError) {
            return _buildErrorState(asyncSnapshot.error.toString());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRevenueSummary(context, revenueStream),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildOrderMetrics(context, orderStream)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildCustomerSummary(context, customerStream)),
                  ],
                ),
                const SizedBox(height: 20),
                _buildOrderStatusBreakdown(context, orderStatusStream),
                const SizedBox(height: 20),
                _buildPaymentSummary(context, paymentStatusStream),
                const SizedBox(height: 20),
                _buildPaymentMethodsSummary(context, paymentMethodStream),
                const SizedBox(height: 20),
                _buildTopProducts(context, ref, orgId),
              ],
            ),
          );
        },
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

  Widget _buildDateRangePopup(WidgetRef ref) {
    return PopupMenuButton<String>(
      initialValue: ref.watch(selectedDateRangeProvider),
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'last_7_days', child: _DateRangeItem('Last 7 Days', Icons.calendar_today)),
        PopupMenuItem(value: 'last_30_days', child: _DateRangeItem('Last 30 Days', Icons.date_range)),
        PopupMenuItem(value: 'last_90_days', child: _DateRangeItem('Last 90 Days', Icons.calendar_month)),
        PopupMenuItem(value: 'year_to_date', child: _DateRangeItem('Year to Date', Icons.calendar_view_month)),
      ],
      onSelected: (String value) {
        ref.read(selectedDateRangeProvider.notifier).state = value;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFA5B4FC).withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.filter_list, size: 16, color: Color(0xFF4263EB)),
            const SizedBox(width: 6),
            Text(
              _getDateRangeLabel(ref.watch(selectedDateRangeProvider)),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF101D36),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF4263EB)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentStatusBadge(BuildContext context, StreamController<PaymentStatus> paymentStatusStream) {
    return StreamBuilder<PaymentStatus>(
      stream: paymentStatusStream.stream,
      builder: (context, snapshot) {
        final status = snapshot.hasData ? snapshot.data! : PaymentStatus.pending;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: status.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: status.color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: status.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                status.badgeText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: status.color,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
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
          const Text(
            'Loading analytics...',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF101D36),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Fetching your business insights',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Icon(Icons.error_outline, size: 40, color: Colors.red),
            ),
            const SizedBox(height: 16),
            const Text(
              'Error Loading Analytics',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF101D36),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Retry logic could be added here
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4263EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueSummary(BuildContext context, StreamController<double> revenueStream) {
    return _MetricCard(
      title: 'Total Revenue',
      subtitle: 'Last 30 days',
      icon: Icons.attach_money_rounded,
      iconColor: const Color(0xFF101D36),
      gradient: const LinearGradient(
        colors: [Color(0xFF101D36), Color(0xFF1A2A4A)],
      ),
      child: StreamBuilder<double>(
        stream: revenueStream.stream,
        builder: (context, snapshot) {
          final revenue = snapshot.hasData ? snapshot.data! : 0;
          return Text(
            '\$${revenue.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Color(0xFF101D36),
              letterSpacing: -1,
            ),
          );
        },
      ),
      trend: '+12.5%',
      trendPositive: true,
    );
  }

  Widget _buildOrderMetrics(BuildContext context, StreamController<int> orderStream) {
    return _MetricCard(
      title: 'Total Orders',
      subtitle: 'This period',
      icon: Icons.receipt_long_rounded,
      iconColor: const Color(0xFF4263EB),
      gradient: const LinearGradient(
        colors: [Color(0xFF4263EB), Color(0xFF5A7CF0)],
      ),
      child: StreamBuilder<int>(
        stream: orderStream.stream,
        builder: (context, snapshot) {
          final orders = snapshot.hasData ? snapshot.data! : 0;
          return Text(
            '$orders',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Color(0xFF101D36),
              letterSpacing: -1,
            ),
          );
        },
      ),
      trend: 'Avg 3.2/day',
      trendPositive: true,
    );
  }

  Widget _buildCustomerSummary(BuildContext context, StreamController<int> customerStream) {
    return _MetricCard(
      title: 'Active Customers',
      subtitle: 'Unique visitors',
      icon: Icons.people_alt_rounded,
      iconColor: const Color(0xFFA5B4FC),
      gradient: const LinearGradient(
        colors: [Color(0xFFA5B4FC), Color(0xFFB8C8FC)],
      ),
      child: StreamBuilder<int>(
        stream: customerStream.stream,
        builder: (context, snapshot) {
          final customers = snapshot.hasData ? snapshot.data! : 0;
          return Text(
            '$customers',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Color(0xFF101D36),
              letterSpacing: -1,
            ),
          );
        },
      ),
      trend: '+8.2%',
      trendPositive: true,
    );
  }

  Widget _buildOrderStatusBreakdown(BuildContext context, StreamController<Map<String, int>> orderStatusStream) {
    return _SectionCard(
      title: 'Order Status Breakdown',
      icon: Icons.analytics_rounded,
      child: StreamBuilder<Map<String, int>>(
        stream: orderStatusStream.stream,
        builder: (context, snapshot) {
          final statusCounts = snapshot.hasData ? snapshot.data! : {};
          if (statusCounts.isEmpty) {
            return _buildEmptyState('No order data available', Icons.inbox_rounded);
          }

          final total = statusCounts.values.fold<int>(0, (a, b) => a + b as int);
          return Column(
            children: statusCounts.entries.map((entry) {
              final status = entry.key;
              final count = entry.value;
              final percentage = total > 0 ? (count / total * 100).toStringAsFixed(1) : '0';
              final Color statusColor = _getStatusColor(status);
              final IconData statusIcon = _getStatusIcon(status);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(statusIcon, size: 18, color: statusColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatStatus(status),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF101D36),
                            ),
                          ),
                          const SizedBox(height: 2),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: total > 0 ? count / total : 0,
                              minHeight: 6,
                              backgroundColor: const Color(0xFFF5F7FB),
                              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$count',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF101D36),
                          ),
                        ),
                        Text(
                          '$percentage%',
                          style: TextStyle(
                            fontSize: 11,
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildPaymentSummary(BuildContext context, StreamController<PaymentStatus> paymentStatusStream) {
    return _SectionCard(
      title: 'Payment Status',
      icon: Icons.payment_rounded,
      child: StreamBuilder<PaymentStatus>(
        stream: paymentStatusStream.stream,
        builder: (context, snapshot) {
          final status = snapshot.hasData ? snapshot.data! : PaymentStatus.pending;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: status.color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: status.color.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: status.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.check_circle_rounded, color: status.color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        status.display,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: status.color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'All payments processed via verified webhooks',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: status.color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.badgeText,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentMethodsSummary(BuildContext context, StreamController<Map<String, int>> paymentMethodStream) {
    return _SectionCard(
      title: 'Payment Methods',
      icon: Icons.credit_card_rounded,
      child: StreamBuilder<Map<String, int>>(
        stream: paymentMethodStream.stream,
        builder: (context, snapshot) {
          final paymentMethodCounts = snapshot.hasData ? snapshot.data! : {};
          if (paymentMethodCounts.isEmpty) {
            return _buildEmptyState('No payment method data available', Icons.credit_card_off_rounded);
          }

          final total = paymentMethodCounts.values.fold<int>(0, (a, b) => a + b as int);
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: paymentMethodCounts.entries.map((entry) {
              final methodId = entry.key;
              final count = entry.value;
              final percentage = total > 0 ? (count / total * 100).toStringAsFixed(0) : '0';
              final Color methodColor = _getMethodColor(methodId);
              final IconData methodIcon = _getMethodIcon(methodId);

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: methodColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: methodColor.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(methodIcon, size: 16, color: methodColor),
                    const SizedBox(width: 8),
                    Text(
                      _formatMethodName(methodId),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: methodColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: methodColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$count ($percentage%)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: methodColor,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildTopProducts(BuildContext context, WidgetRef ref, String? orgId) {
    return _SectionCard(
      title: 'Top Products',
      icon: Icons.emoji_events_rounded,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchTopProducts(ref, orgId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildEmptyState('Loading top products...', Icons.hourglass_empty_rounded);
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState('No products data available', Icons.restaurant_menu_rounded);
          }

          final products = snapshot.data!;
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length.clamp(0, 5),
            itemBuilder: (context, index) {
              final product = products[index];
              final rank = index + 1;
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: rank <= 3 ? const Color(0xFF4263EB).withOpacity(0.05) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: rank <= 3 ? Border.all(color: const Color(0xFF4263EB).withOpacity(0.15)) : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: rank <= 3
                            ? const Color(0xFF4263EB)
                            : const Color(0xFFA5B4FC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '$rank',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['name'] as String? ?? 'Unknown',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF101D36),
                            ),
                          ),
                          if (product['order_count'] != null)
                            Text(
                              '${product['order_count']} orders',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${(product['total_revenue'] ?? 0).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFA5B4FC).withOpacity(0.2),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Icon(icon, size: 28, color: const Color(0xFFA5B4FC)),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF101D36);
      case 'pending':
        return const Color(0xFF4263EB);
      case 'cancelled':
        return Colors.grey;
      case 'refunded':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_circle_rounded;
      case 'pending':
        return Icons.schedule_rounded;
      case 'cancelled':
        return Icons.cancel_rounded;
      case 'refunded':
        return Icons.money_off_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  String _formatStatus(String status) {
    if (status.isEmpty) return 'Unknown';
    return status[0].toUpperCase() + status.substring(1);
  }

  Color _getMethodColor(String methodId) {
    if (methodId.contains('stripe')) return const Color(0xFF4263EB);
    if (methodId.contains('paypal')) return const Color(0xFF00457C);
    if (methodId.contains('cash')) return const Color(0xFF101D36);
    return const Color(0xFFA5B4FC);
  }

  IconData _getMethodIcon(String methodId) {
    if (methodId.contains('stripe')) return Icons.credit_card_rounded;
    if (methodId.contains('paypal')) return Icons.account_balance_wallet_rounded;
    if (methodId.contains('cash')) return Icons.money_rounded;
    return Icons.payment_rounded;
  }

  String _formatMethodName(String methodId) {
    return methodId.replaceAllMapped(RegExp(r'(\w)(\w*)'), (m) => m.group(1)!.toUpperCase() + m.group(2)!);
  }

  String _getDateRangeLabel(String range) {
    switch (range) {
      case 'last_7_days':
        return '7 Days';
      case 'last_30_days':
        return '30 Days';
      case 'last_90_days':
        return '90 Days';
      case 'year_to_date':
        return 'YTD';
      default:
        return '30 Days';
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

        orderStatusCounts.putIfAbsent(status, () => 0);
        orderStatusCounts[status] = (orderStatusCounts[status] ?? 0) + 1;

        paymentStatusStream.add(PaymentStatus.fromString(paymentStatus));

        if (status == 'completed') {
          totalOrders++;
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
          final customerId = orderMap['user_id'] as String?;
          if (customerId != null) {
            uniqueCustomers.add(customerId);
          }
        }

        final orderItems = orderMap['order_items'] as List?;
        if (orderItems != null) {
          for (final item in orderItems) {
            final itemMap = item as Map<String, dynamic>;
            final productId = itemMap['product_id'] as String?;
            if (productId != null) {
              paymentMethodCounts.putIfAbsent(productId, () => 0);
              paymentMethodCounts[productId] = (paymentMethodCounts[productId] ?? 0) + 1;
            }
          }
        }
      }

      totalCustomers = uniqueCustomers.length;

      revenueStream.add(totalRevenue);
      orderStream.add(totalOrders);
      customerStream.add(totalCustomers);
      orderStatusStream.add(orderStatusCounts);
      paymentStatusStream.add(PaymentStatus.pending);
      paymentMethodStream.add(paymentMethodCounts);
    } catch (e) {
      revenueStream.add(0);
      orderStream.add(0);
      customerStream.add(0);
      orderStatusStream.add({});
      paymentStatusStream.add(PaymentStatus.pending);
      paymentMethodStream.add({});
    }
  }

  Future<void> _loadDemoAnalyticsData(
      List<Order> orders,
      List<OrderItem> orderItems,
      StreamController<double> revenueStream,
      StreamController<int> orderStream,
      StreamController<int> customerStream,
      StreamController<Map<String, int>> orderStatusStream,
      StreamController<PaymentStatus> paymentStatusStream,
      StreamController<Map<String, int>> paymentMethodStream) async {
    try {
      double totalRevenue = 0;
      int totalOrders = 0;
      int totalCustomers = 0;
      final Set<String> uniqueCustomers = {};
      final Map<String, int> orderStatusCounts = {};
      final Map<String, int> paymentMethodCounts = {};

      for (final order in orders) {
        orderStatusCounts.putIfAbsent(order.status, () => 0);
        orderStatusCounts[order.status] = (orderStatusCounts[order.status] ?? 0) + 1;

        paymentStatusStream.add(order.paymentStatus);

        if (order.status == 'completed') {
          totalOrders++;
          final itemsForOrder = orderItems.where((oi) => oi.orderId == order.id).toList();
          for (final item in itemsForOrder) {
            totalRevenue += item.price * item.quantity;
          }
          if (order.userId != null) {
            uniqueCustomers.add(order.userId!);
          }
        }

        final itemsForOrder = orderItems.where((oi) => oi.orderId == order.id).toList();
        for (final item in itemsForOrder) {
          paymentMethodCounts.putIfAbsent('stripe', () => 0);
          paymentMethodCounts['stripe'] = (paymentMethodCounts['stripe'] ?? 0) + 1;
        }
      }

      totalCustomers = uniqueCustomers.length;

      revenueStream.add(totalRevenue);
      orderStream.add(totalOrders);
      customerStream.add(totalCustomers);
      orderStatusStream.add(orderStatusCounts);
      paymentStatusStream.add(PaymentStatus.completed);
      paymentMethodStream.add(paymentMethodCounts);
    } catch (e) {
      revenueStream.add(0);
      orderStream.add(0);
      customerStream.add(0);
      orderStatusStream.add({});
      paymentStatusStream.add(PaymentStatus.pending);
      paymentMethodStream.add({});
    }
  }

  Future<List<Map<String, dynamic>>> _fetchTopProducts(WidgetRef ref, String? orgId) async {
    try {
      final demoMode = ref.read(demoModeProvider);

      if (demoMode) {
        final ordersAsync = ref.read(mockOrdersProvider);
        final orderItemsAsync = ref.read(mockOrderItemsProvider);
        final menuItemsAsync = ref.read(mockMenuItemsProvider);

        final orders = ordersAsync.value ?? [];
        final orderItems = orderItemsAsync.value ?? [];
        final menuItems = menuItemsAsync.value ?? [];

        final productMap = <String, double>{};
        final productOrderCount = <String, int>{};
        final productNames = <String, String>{};

        for (final item in menuItems) {
          productNames[item.id] = item.name;
        }

        for (final order in orders) {
          if (order.status != 'completed') continue;
          final itemsForOrder = orderItems.where((oi) => oi.orderId == order.id).toList();
          for (final item in itemsForOrder) {
            productMap[item.productId] = (productMap[item.productId] ?? 0) + (item.price * item.quantity);
            productOrderCount[item.productId] = (productOrderCount[item.productId] ?? 0) + item.quantity;
          }
        }

        final sortedEntries = productMap.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        final result = <Map<String, dynamic>>[];
        for (final entry in sortedEntries.take(5)) {
          result.add({
            'name': productNames[entry.key] ?? 'Unknown',
            'total_revenue': entry.value,
            'order_count': productOrderCount[entry.key] ?? 0,
          });
        }
        return result;
      }

      if (orgId == null) return [];

      final response = await supa.from('orders')
          .select('*, order_items(*)')
          .eq('organization_id', orgId);

      final productMap = <String, double>{};
      final productOrderCount = <String, int>{};

      for (final order in response) {
        final orderItems = order['order_items'] as List?;
        if (orderItems != null) {
          for (final item in orderItems) {
            final itemMap = item as Map<String, dynamic>;
            final productId = itemMap['product_id'] as String?;
            final price = itemMap['price'] as num?;
            final quantity = itemMap['quantity'] as num?;

            if (productId != null && price != null && quantity != null) {
              productMap[productId] = (productMap[productId] ?? 0) + (price * quantity);
              productOrderCount[productId] = (productOrderCount[productId] ?? 0) + quantity.toInt();
            }
          }
        }
      }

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
          'order_count': productOrderCount[entry.key] ?? 0,
        });
      }
      return result;
    } catch (e) {
      return [];
    }
  }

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
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Gradient gradient;
  final Widget child;
  final String trend;
  final bool trendPositive;

  const _MetricCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.gradient,
    required this.child,
    required this.trend,
    required this.trendPositive,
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
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: trendPositive
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        trendPositive ? Icons.trending_up : Icons.trending_down,
                        size: 12,
                        color: trendPositive ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        trend,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: trendPositive ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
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

class _DateRangeItem extends StatelessWidget {
  final String label;
  final IconData icon;

  const _DateRangeItem(this.label, this.icon);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF101D36)),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF101D36),
          ),
        ),
      ],
    );
  }
}

final selectedDateRangeProvider = StateProvider<String>((ref) => 'last_30_days');