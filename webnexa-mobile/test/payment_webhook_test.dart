import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:webnexa_mobile/core/models/payment_status.dart';
import 'package:webnexa_mobile/features/analytics/payment_webhook_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'mock_supabase_client.dart';

void main() {
  group('PaymentWebhookHandler', () {
    late MockSupabaseClient mockSupa;
    late PaymentWebhookHandler handler;

    setUp(() {
      mockSupa = MockSupabaseClient();
      handler = PaymentWebhookHandler(mockSupa);
    });

    group('handleStripeWebhook', () {
      test('successfully processes a succeeded payment', () async {
        // Arrange
        final payload = '''
        {
          "type": "invoice.payment_succeeded",
          "data": {
            "object": {
              "id": "pi_12345",
              "status": "succeeded",
              "amount": 2000,
              "currency": "usd"
            }
          }
        }''';

        // Act
        final result = await handler.handleStripeWebhook(
          payload: payload,
          signatureKey: 'whsec_test',
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['newPaymentStatus'], equals('succeeded'));
        expect(result['newOrderStatus'], equals('completed'));
        expect(result['amount'], equals(20.0)); // 2000 cents = $20.00
      });

      test('handles a processing payment', () async {
        // Arrange
        final payload = '''
        {
          "type": "payment_intent.processing",
          "data": {
            "object": {
              "id": "pi_67890",
              "status": "processing",
              "amount": 1500,
              "currency": "usd"
            }
          }
        }''';

        // Act
        final result = await handler.handleStripeWebhook(
          payload: payload,
          signatureKey: 'whsec_test',
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['newPaymentStatus'], equals('processing'));
        expect(result['newOrderStatus'], equals('confirmed'));
      });

      test('handles a refunded payment', () async {
        // Arrange
        final payload = '''
        {
          "type": "payment_intent.refunded",
          "data": {
            "object": {
              "id": "pi_11111",
              "status": "refunded",
              "amount": 2000,
              "currency": "usd"
            }
          }
        }''';

        // Act
        final result = await handler.handleStripeWebhook(
          payload: payload,
          signatureKey: 'whsec_test',
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['newPaymentStatus'], equals('refunded'));
        expect(result['newOrderStatus'], equals('refunded'));
      });

      test('handles a failed payment', () async {
        // Arrange
        final payload = '''
        {
          "type": "payment_intent.payment_failed",
          "data": {
            "object": {
              "id": "pi_22222",
              "status": "requires_payment_method",
              "amount": 1000,
              "currency": "usd"
            }
          }
        }''';

        // Act
        final result = await handler.handleStripeWebhook(
          payload: payload,
          signatureKey: 'whsec_test',
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['newPaymentStatus'], equals('requires_payment_method'));
        expect(result['newOrderStatus'], equals('cancelled'));
      });

      test('returns error when required fields are missing', () async {
        // Arrange
        final payload = '''{"type": "test", "data": {"object": {}}}''';

        // Act
        final result = await handler.handleStripeWebhook(
          payload: payload,
          signatureKey: 'whsec_test',
        );

        // Assert
        expect(result['success'], isFalse);
        expect(result['error'].contains('Missing required fields'), isTrue);
      });
    });

    group('handleGenericWebhook', () {
      test('processes a Stripe webhook', () async {
        // Arrange
        final payload = '''
        {
          "type": "payment_intent.succeeded",
          "data": {
            "object": {
              "id": "pi_stripe_123",
              "amount": 3000,
              "status": "succeeded"
            }
          }
        }''';

        // Act
        final result = await handler.handleGenericWebhook(
          payload: payload,
          provider: 'stripe',
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['provider'], equals('stripe'));
        expect(result['newPaymentStatus'], equals('succeeded'));
        expect(result['amount'], equals(30.0)); // 3000 cents = $30.00
      });

      test('processes a PayPal webhook', () async {
        // Arrange
        final payload = '''
        {
          "type": "PAYMENT.CAPTURE.COMPLETED",
          "data": {
            "object": {
              "id": "paypal_abc123",
              "amount": 45.99,
              "status": "COMPLETED"
            }
          }
        }''';

        // Act
        final result = await handler.handleGenericWebhook(
          payload: payload,
          provider: 'paypal',
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['provider'], equals('paypal'));
        expect(result['newPaymentStatus'], equals('completed'));
        expect(result['amount'], equals(45.99)); // PayPal amount is in dollars
      });

      test('processes an unknown provider webhook with cents format', () async {
        // Arrange
        final payload = '''
        {
          "type": "payment_success",
          "data": {
            "object": {
              "id": "unknown_456",
              "amount": 5000,
              "status": "succeeded"
            }
          }
        }''';

        // Act
        final result = await handler.handleGenericWebhook(
          payload: payload,
          provider: 'unknown',
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['provider'], equals('unknown'));
        expect(result['newPaymentStatus'], equals('succeeded'));
        expect(result['amount'], equals(50.0)); // 5000 cents = $50.00
      });

      test('returns error when external ID is missing', () async {
        // Arrange
        final payload = '''{"type": "test", "data": {"object": {}}}''';

        // Act
        final result = await handler.handleGenericWebhook(
          payload: payload,
          provider: 'stripe',
        );

        // Assert
        expect(result['success'], isFalse);
        expect(result['error'].contains('Missing external ID'), isTrue);
      });
    });

    group('handleSupabaseWebhook', () {
      test('handles order.payment_completed event', () async {
        // Arrange
        final payload = '''
        {
          "event": "order.payment_completed",
          "data": {
            "orderId": "order_12345"
          }
        }''';

        // Act
        final result = await handler.handleSupabaseWebhook(
          payload: payload,
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['handled'], isTrue);
      });

      test('handles order.payment_failed event', () async {
        // Arrange
        final payload = '''
        {
          "event": "order.payment_failed",
          "data": {
            "orderId": "order_67890"
          }
        }''';

        // Act
        final result = await handler.handleSupabaseWebhook(
          payload: payload,
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['handled'], isTrue);
      });

      test('handles order.payment_refunded event', () async {
        // Arrange
        final payload = '''
        {
          "event": "order.payment_refunded",
          "data": {
            "orderId": "order_11111"
          }
        }''';

        // Act
        final result = await handler.handleSupabaseWebhook(
          payload: payload,
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['handled'], isTrue);
      });

      test('returns error when event type is missing', () async {
        // Arrange
        final payload = '''{"data": {"orderId": "order_123"}}''';

        // Act
        final result = await handler.handleSupabaseWebhook(
          payload: payload,
        );

        // Assert
        expect(result['success'], isFalse);
        expect(result['error'].contains('Missing event type'), isTrue);
      });

      test('returns notHandled for unknown event types', () async {
        // Arrange
        final payload = '''
        {
          "event": "unknown.event.type",
          "data": {
            "orderId": "order_12345"
          }
        }''';

        // Act
        final result = await handler.handleSupabaseWebhook(
          payload: payload,
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['notHandled'], isTrue);
      });
    });

    group('refundPayment', () {
      test('successfully refunds a payment', () async {
        // Arrange
        when(mockSupa.from('orders').update(
          whereEq: anyNamed('id', anyNamed('orderId')),
        )).thenAnswer((_) async => null);

        // Act
        final result = await handler.refundPayment(
          paymentId: 'pi_12345',
          orderId: 'order_12345',
        );

        // Assert
        expect(result['success'], isTrue);
        expect(result['refunded'], isTrue);
        verify(mockSupa.from('orders').update(
          whereEq: anyNamed('id', anyNamed('orderId')),
        )).called(1);
      });

      test('handles refund failure', () async {
        // Arrange
        when(mockSupa.from('orders').update(
          whereEq: anyNamed('id', anyNamed('orderId')),
        )).thenThrow(Exception('Network error'));

        // Act
        final result = await handler.refundPayment(
          paymentId: 'pi_12345',
          orderId: 'order_12345',
        );

        // Assert
        expect(result['success'], isFalse);
        expect(result['error'], contains('Network error'));
      });
    });

    group('PaymentStatus.fromString', () {
      test('creates PaymentStatus from valid string', () {
        // Act
        final status = PaymentStatus.fromString('completed');

        // Assert
        expect(status, equals(PaymentStatus.completed));
      });

      test('defaults to pending for unknown string', () {
        // Act
        final status = PaymentStatus.fromString('unknown_status');

        // Assert
        expect(status, equals(PaymentStatus.pending));
      });

      test('maps all PaymentStatus values correctly', () {
        // Act & Assert
        expect(PaymentStatus.fromString('pending'), equals(PaymentStatus.pending));
        expect(PaymentStatus.fromString('processing'), equals(PaymentStatus.processing));
        expect(PaymentStatus.fromString('confirmed'), equals(PaymentStatus.confirmed));
        expect(PaymentStatus.fromString('completed'), equals(PaymentStatus.completed));
        expect(PaymentStatus.fromString('failed'), equals(PaymentStatus.failed));
        expect(PaymentStatus.fromString('refunded'), equals(PaymentStatus.refunded));
        expect(PaymentStatus.fromString('cancelled'), equals(PaymentStatus.cancelled));
      });
    });
  });
}