import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for organization ID - tracks the currently selected organization
final orgIdProvider = StateProvider<String?>((ref) => null);