import 'dart:convert';
import 'package:meta/meta.dart';

import 'payment_status.dart';
import 'organization.dart';
import 'order_item.dart';

/// Represents a customer order with full details
@immutable
class Order {
  final String id;
  final String organizationId;
  final String userId;
  final String status;
  final PaymentStatus paymentStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final double totalAmount;
  final double? taxAmount;
  final double? discountAmount;
  final String? paymentId; // External payment gateway reference
  final List<OrderItem> orderItems;
  final String? notes;
  final Map<String, dynamic>? metadata;

  const Order({
    required this.id,
    required this.organizationId,
    required this.userId,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    this.updatedAt,
    required this.totalAmount,
    this.taxAmount,
    this.discountAmount,
    this.paymentId,
    required this.orderItems,
    this.notes,
    this.metadata,
  });

  factory Order.fromMap(Map<String, dynamic> map) {
    final orderItems = <OrderItem>[];
    final itemsList = map['order_items'] as List?;
    if (itemsList != null) {
      for (final item in itemsList) {
        orderItems.add(OrderItem.fromMap(item as Map<String, dynamic>));
      }
    }

    return Order(
      id: map['id'] as String,
      organizationId: map['organization_id'] as String,
      userId: map['user_id'] as String,
      status: map['status'] as String? ?? 'pending',
      paymentStatus: PaymentStatus.fromString(
          map['payment_status'] as String? ?? 'pending'),
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
      updatedAt:
          map['updated_at'] != null ? DateTime.parse(map['updated_at'] as String) : null,
      totalAmount: (map['total_amount'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (map['tax_amount'] as num?)?.toDouble(),
      discountAmount: (map['discount_amount'] as num?)?.toDouble(),
      paymentId: map['payment_id'] as String?,
      orderItems: orderItems,
      notes: map['notes'] as String?,
      metadata: map['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'organization_id': organizationId,
      'user_id': userId,
      'status': status,
      'payment_status': paymentStatus.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'total_amount': totalAmount,
      'tax_amount': taxAmount,
      'discount_amount': discountAmount,
      'payment_id': paymentId,
      'order_items': orderItems.map((item) => item.toMap()).toList(),
      'notes': notes,
      'metadata': metadata,
    };
  }

  /// Get human-readable status
  String get statusDisplay =>
      _orderStatusMap[this.status] ?? status;
  static final Map<String, String> _orderStatusMap = {
    'pending': 'Pending',
    'confirmed': 'Confirmed',
    'preparing': 'Preparing',
    'ready': 'Ready',
    'completed': 'Completed',
    'cancelled': 'Cancelled',
  };
}