/// Edge function configurations for Supabase payment webhooks
///
/// These edge functions handle incoming webhook payloads from payment providers
/// and route them to the appropriate handler logic.
enum EdgeFunction {
  /// Handles Stripe webhook events with signature verification
  stripeWebhook,

  /// Handles generic payment webhooks (Stripe, PayPal, etc.)
  genericWebhook,

  /// Handles Supabase internal webhook events
  supabaseWebhook,

  /// Processes refund requests
  refund,

  /// Health check for edge functions
  healthCheck;
}

/// Edge function configuration for Supabase deployment
class EdgeFunctionConfig {
  final EdgeFunction function;
  final String name;
  final List<String> allowedDomains;
  final String[]? secretEnvVars; // Optional secrets for signature verification

  const EdgeFunctionConfig({
    required this.function,
    required this.name,
    required this.allowedDomains,
    this.secretEnvVars,
  });

  /// Get the Supabase CLI command to deploy this function
  String get deployCommand =>
      'supabase functions deploy ${_functionName}';

  String _functionName =>
      switch (function) {
        EdgeFunction.stripeWebhook => 'stripe-webhook',
        EdgeFunction.genericWebhook => 'generic-webhook',
        EdgeFunction.supabaseWebhook => 'supabase-webhook',
        EdgeFunction.refund => 'refund',
        EdgeFunction.healthCheck => 'health-check',
      };

  /// Get the function source file path relative to the project
  String get sourcePath =>
      'supabase/functions/${_functionName}';

  /// Get the HTTP method this function accepts
  String get httpMethod => 'POST';

  /// Get the description of what this function handles
  String get description =>
      switch (function) {
        EdgeFunction.stripeWebhook =>
            'Handles Stripe payment webhook events with signature verification',
        EdgeFunction.genericWebhook =>
            'Handles generic payment webhooks (Stripe, PayPal, etc.)',
        EdgeFunction.supabaseWebhook =>
            'Handles Supabase internal webhook events (order.payment_completed, etc.)',
        EdgeFunction.refund =>
            'Processes refund requests for orders',
        EdgeFunction.healthCheck =>
            'Health check endpoint for edge functions',
      };
}

/// Configuration for all edge functions used in the project
extension EdgeFunctionConfigExtension on EdgeFunctionConfig {
  /// Stripe webhook - requires webhook signing secret
  static const stripeWebhook = EdgeFunctionConfig(
    function: EdgeFunction.stripeWebhook,
    name: 'stripe-webhook',
    allowedDomains: ['*.stripe.com', 'localhost:*'],
    secretEnvVars: ['STRIPE_WEBHOOK_SECRET'],
  );

  /// Generic payment webhook - supports multiple providers
  static const genericWebhook = EdgeFunctionConfig(
    function: EdgeFunction.genericWebhook,
    name: 'generic-webhook',
    allowedDomains: ['localhost:*'],
  );

  /// Supabase internal webhook - no auth required (internal only)
  static const supabaseWebhook = EdgeFunctionConfig(
    function: EdgeFunction.supabaseWebhook,
    name: 'supabase-webhook',
    allowedDomains: [],
  );

  /// Refund processing function
  static const refund = EdgeFunctionConfig(
    function: EdgeFunction.refund,
    name: 'refund',
    allowedDomains: ['localhost:*'],
  );

  /// Health check endpoint
  static const healthCheck = EdgeFunctionConfig(
    function: EdgeFunction.healthCheck,
    name: 'health-check',
    allowedDomains: [],
  );
}

/// Supabase project configuration for webhook integration
class SupabaseWebhookConfig {
  /// Register webhook URLs for the Supabase project
  ///
  /// These URLs point to the deployed edge functions that handle
  /// incoming payment webhooks from various providers.
  static Map<String, String> get webhookUrls =>
      {
        'stripe': '${Supabase.instance.client.functionsUrl}/stripe-webhook',
        'generic': '${Supabase.instance.client.functionsUrl}/generic-webhook',
        'supabase': '${Supabase.instance.client.functionsUrl}/supabase-webhook',
        'refund': '${Supabase.instance.client.functionsUrl}/refund',
      };

  /// Get the admin URL for managing edge functions in Supabase dashboard
  static String get dashboardUrl =>
      'https://supabase.io/dashboard/project/${Supabase.instance.client.projectId}/functions';
}

/// Supabase function invocation patterns for testing
class SupabaseFunctionPatterns {
  /// Invoke stripe webhook function with test payload
  static String invokeStripeWebhook(String payload) =>
      'curl -X POST "$(Supabase.instance.client.functionsUrl)/stripe-webhook" \\\n  -H "Content-Type: application/json" \\\n  -d '${jsonEncode(payload)}'';

  /// Invoke generic webhook function with provider and payload
  static String invokeGenericWebhook(String provider, String payload) =>
      'curl -X POST "$(Supabase.instance.client.functionsUrl)/generic-webhook" \\\n  -H "Content-Type: application/json" \\\n  -d '${jsonEncode({"provider": provider, "payload": payload})}'';

  /// Invoke supabase webhook function with event payload
  static String invokeSupabaseWebhook(String event, {String? orderId}) =>
      'curl -X POST "$(Supabase.instance.client.functionsUrl)/supabase-webhook" \\\n  -H "Content-Type: application/json" \\\n  -d '${jsonEncode({"event": event, "orderId": orderId})}'`;

  /// Invoke refund function with payment and order IDs
  static String invokeRefund(String paymentId, String orderId) =>
      'curl -X POST "$(Supabase.instance.client.functionsUrl)/refund" \\\n  -H "Content-Type: application/json" \\\n  -d '${jsonEncode({"paymentId": paymentId, "orderId": orderId})}'`;
}