import 'package:go_router/go_router.dart';
import 'package:webnexa_mobile/features/auth/login_screen.dart';
import 'package:webnexa_mobile/features/dashboard/dashboard_screen.dart';
import 'package:webnexa_mobile/features/onboarding/onboarding_screen.dart';
import 'package:webnexa_mobile/features/products/products_screen.dart';
import 'package:webnexa_mobile/features/website/website_screen.dart';
import 'package:webnexa_mobile/features/analytics/analytics_screen.dart';
import 'package:webnexa_mobile/features/admin/admin_screen.dart';

export 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    // Admin panel for managing organization users and settings
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminScreen(),
    ),
    // Dashboard - main entry point after login
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
      routes: [
        GoRoute(
          path: 'business/:orgId',
          builder: (context, state) => const ProductsScreen(),
          routes: [
            GoRoute(
              path: 'products',
              builder: (context, state) => const ProductsScreen(),
            ),
            GoRoute(
              path: 'website',
              builder: (context, state) => const WebsiteScreen(),
            ),
            GoRoute(
              path: 'analytics',
              builder: (context, state) => const AnalyticsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
  initialLocation: '/',
);