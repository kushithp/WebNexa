import 'package:go_router/go_router.dart';
import 'package:webnexa-mobile/features/auth/presentation/login_screen.dart';
import 'package:webnexa-mobile/features/dashboard/presentation/dashboard_screen.dart';
import 'package:webnexa-mobile/features/products/presentation/products_screen.dart';
import 'package:webnexa-mobile/features/website/presentation/website_screen.dart';
import 'package:webnexa-mobile/features/analytics/presentation/analytics_screen.dart';

final routerConfig = GoRouter(
  routes: [
    // Auth routes
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    // Dashboard - main entry point after login
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
      routes: [
        // Products management
        GoRoute(
          path: 'products',
          builder: (context, state) => const ProductsScreen(),
        ),
        // Website management
        GoRoute(
          path: 'website',
          builder: (context, state) => const WebsiteScreen(),
        ),
        // Analytics
        GoRoute(
          path: 'analytics',
          builder: (context, state) => const AnalyticsScreen(),
        ),
      ],
    ),
  ],
  initialLocation: '/',
);

final router = GoRouter(
  routes: routerConfig.routes,
);