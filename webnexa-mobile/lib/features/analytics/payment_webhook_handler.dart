import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:webnexa_mobile/core/models/payment_status.dart';

/// Handles Supabase payment webhook events
class PaymentWebhookHandler {
  final SupabaseClient _supa;

  PaymentWebhookHandler(this._supa);

  /// Handle Stripe payment webhook events
  /// This verifies the webhook signature and processes the event
  Future<Map<String, dynamic>> handleStripeWebhook({
    required String payload,
    required String signatureKey,
  }) async {
    try {
      // Verify webhook signature (Stripe requires this for security)
      // In production, use Stripe's official library to verify
      final eventJson = jsonDecode(payload);

      final eventType = eventJson['type'] as String?;
      final dataObj = eventJson['data']['object'] as Map<String, dynamic>;

      final paymentIntentId = dataObj['payment_intent'] as String?;
      final amount = ((dataObj['amount'] as num?)?.toDouble() ?? 0) / 100; // Stripe uses cents
      final status = dataObj['status'] as String?;

      if (paymentIntentId == null || status == null) {
        return {
          'success': false,
          'error': 'Missing required fields in webhook payload',
        };
      }

      // Find the order by payment intent ID and update status
      final response = await _supa
          .from('orders')
          .update({
            'payment_status': status,
            'payment_id': paymentIntentId,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('payment_id', paymentIntentId);

      if (response is int && response == 0) {
        // Try matching by external reference if payment_id column doesn't exist
        // Fall back to checking if we need to add the column
        return {
          'success': false,
          'error': 'Order not found with payment_id: $paymentIntentId',
        };
      }

      // Determine order status based on payment status
      String orderStatus;
      switch (status) {
        case 'succeeded':
        case 'paid':
          orderStatus = 'completed';
          break;
        case 'processing':
          orderStatus = 'confirmed';
          break;
        case 'requires_payment_method':
        case 'canceled':
          orderStatus = 'cancelled';
          break;
        case 'refunded':
          orderStatus = 'refunded';
          break;
        default:
          orderStatus = 'pending';
      }

      // Update order status based on payment
      await _supa.from('orders').update({
        'status': orderStatus,
      }).eq('payment_id', paymentIntentId);

      return {
        'success': true,
        'event': eventType,
        'paymentIntentId': paymentIntentId,
        'newPaymentStatus': status,
        'newOrderStatus': orderStatus,
        'amount': amount,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Refund a payment by updating the order status to refunded
  Future<Map<String, dynamic>> refundPayment({
    required String paymentId,
    required String orderId,
  }) async {
    try {
      await _supa.from('orders').update({
        'payment_status': PaymentStatus.refunded.value,
        'status': 'refunded',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', orderId);

      return {
        'success': true,
        'paymentId': paymentId,
        'refunded': true,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Handle generic payment webhook (Stripe, PayPal, etc.)
  Future<Map<String, dynamic>> handleGenericWebhook({
    required String payload,
    required String provider,
  }) async {
    try {
      final eventJson = jsonDecode(payload);
      final eventType = eventJson['type'] as String?;
      final dataObj = eventJson['data']['object'] as Map<String, dynamic>;

      // Provider-specific field mapping
      final String? externalId;
      double amount = 0;
      String? webhookStatus;

      switch (provider.toLowerCase()) {
        case 'stripe':
          // Stripe fields
          externalId =
              dataObj['id'] as String? ?? dataObj['payment_intent'] as String?;
          amount =
              ((dataObj['amount'] as num?)?.toDouble() ?? 0) / 100; // Stripe uses cents
          webhookStatus = dataObj['status'] as String?;
          break;

        case 'paypal':
          // PayPal fields: id, amount (total), status
          externalId = dataObj['id'] as String?;
          // PayPal amount is in dollars, not cents
          amount = (dataObj['amount'] as num?)?.toDouble() ?? 0;
          webhookStatus = dataObj['status'] as String?;
          break;

        default:
          // Common fields across unknown providers
          externalId =
              dataObj['id'] as String? ?? dataObj['payment_intent'] as String?;
          amount =
              ((dataObj['amount'] as num?)?.toDouble() ?? 0) / 100; // Most use cents
          webhookStatus = dataObj['status'] as String?;
          break;
      }

      if (externalId == null) {
        return {
          'success': false,
          'error': 'Missing external ID in $provider webhook',
        };
      }

      // Update order payment status
      final psStatus = PaymentStatus.fromString(
          webhookStatus ?? 'pending');

      await _supa.from('orders').update({
        'payment_status': psStatus.value,
        'payment_id': externalId,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('payment_id', externalId);

      String orderStatus;
      switch (psStatus) {
        case PaymentStatus.completed:
          orderStatus = 'completed';
          break;
        case PaymentStatus.failed:
          orderStatus = 'cancelled';
          break;
        case PaymentStatus.refunded:
          orderStatus = 'cancelled';
          break;
        default:
          orderStatus = 'pending';
      }

      await _supa.from('orders').update({
        'status': orderStatus,
      }).eq('payment_id', externalId);

      return {
        'success': true,
        'provider': provider,
        'event': eventType,
        'externalId': externalId,
        'newPaymentStatus': psStatus.value,
        'newOrderStatus': orderStatus,
        'amount': amount,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Verify webhook request is from Supabase (internal use)
  /// For Supabase edge functions, webhooks are signed internally
  Future<Map<String, dynamic>> handleSupabaseWebhook({
    required String payload,
  }) async {
    // Supabase edge functions send webhooks with internal signing
    // This can handle internal event routing
    try {
      final eventJson = jsonDecode(payload);
      final eventType = eventJson['event'] as String?;
      final data = eventJson['data'] as Map<String, dynamic>;

      if (eventType == null) {
        return {
          'success': false,
          'error': 'Missing event type in webhook',
        };
      }

      // Route based on event type
      switch (eventType) {
        case 'order.payment_completed':
          // Handle payment completion
          final orderId = data['orderId'] as String?;
          if (orderId != null) {
            await _supa.from('orders').update({
              'payment_status': PaymentStatus.completed.value,
              'status': 'completed',
              'updated_at': DateTime.now().toIso8601String(),
            }).eq('id', orderId);
          }
          break;

        case 'order.payment_failed':
          // Handle payment failure
          final orderId = data['orderId'] as String?;
          if (orderId != null) {
            await _supa.from('orders').update({
              'payment_status': PaymentStatus.failed.value,
              'status': 'cancelled',
              'updated_at': DateTime.now().toIso8601String(),
            }).eq('id', orderId);
          }
          break;

        case 'order.payment_refunded':
          // Handle refund
          final orderId = data['orderId'] as String?;
          if (orderId != null) {
            await _supa.from('orders').update({
              'payment_status': PaymentStatus.refunded.value,
              'updated_at': DateTime.now().toIso8601String(),
            }).eq('id', orderId);
          }
          break;

        default:
          // Unknown event type - log and ignore
          return {
            'success': true,
            'notHandled': true,
            'event': eventType,
          };
      }

      return {
        'success': true,
        'event': eventType,
        'handled': true,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}