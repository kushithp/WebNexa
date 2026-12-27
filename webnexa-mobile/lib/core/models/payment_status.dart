import 'dart:ui';
import 'package:meta/meta.dart';

@immutable
enum PaymentStatus {
  pending('pending'),
  processing('processing'),
  confirmed('confirmed'),
  completed('completed'),
  failed('failed'),
  refunded('refunded'),
  cancelled('cancelled');

  final String value;
  const PaymentStatus(this.value);

  /// Create PaymentStatus from a string value (e.g., from webhook payload)
  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentStatus.pending,
    );
  }

  String get display {
    switch (this) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.processing:
        return 'Processing';
      case PaymentStatus.confirmed:
        return 'Confirmed';
      case PaymentStatus.completed:
        return 'Completed';
      case PaymentStatus.failed:
        return 'Failed';
      case PaymentStatus.refunded:
        return 'Refunded';
      case PaymentStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case PaymentStatus.pending:
        return Color(0xFF4263EB); // Electric Blue
      case PaymentStatus.processing:
        return Color(0xFFA5B4FC); // Soft Indigo
      case PaymentStatus.confirmed:
        return Color(0xFF101D36); // Midnight Navy
      case PaymentStatus.completed:
        return Color(0xFF00C853); // Green accent
      case PaymentStatus.failed:
        return Color(0xFFE0E0E0); // Soft Grey
      case PaymentStatus.refunded:
        return Color(0xFFFF9800); // Orange accent
      case PaymentStatus.cancelled:
        return Color(0xFF6B7280); // Text Grey
    }
  }

  String get badgeText => '${this}';
}