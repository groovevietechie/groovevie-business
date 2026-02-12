import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:groovevie_business/features/auth/presentation/screens/login_screen.dart';
import 'package:groovevie_business/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:groovevie_business/features/menu/presentation/screens/menu_screen.dart';
import 'package:groovevie_business/features/orders/presentation/screens/orders_screen.dart';
import 'package:groovevie_business/features/services/presentation/screens/services_screen.dart';
import 'package:groovevie_business/features/bookings/presentation/screens/bookings_screen.dart';
import 'package:groovevie_business/features/qr/presentation/screens/qr_screen.dart';
import 'package:groovevie_business/features/profile/presentation/screens/profile_screen.dart';
import 'package:groovevie_business/features/business/presentation/screens/business_onboarding_screen.dart';
import 'package:groovevie_business/features/business/presentation/screens/theme_color_selection_screen.dart';
import 'package:groovevie_business/core/router/shell_with_navbar.dart';
import 'package:groovevie_business/core/config/supabase_config.dart';
import 'package:groovevie_business/features/business/providers/business_provider.dart';

class AppRouter {
  static GoRouter createRouter(WidgetRef ref) {
    return GoRouter(
      initialLocation: '/dashboard',
      redirect: (context, state) async {
        final isAuthenticated = SupabaseConfig.client.auth.currentUser != null;
        final isAuthRoute = state.matchedLocation == '/login';
        final isOnboardingRoute = state.matchedLocation == '/onboarding' || 
                                  state.matchedLocation == '/theme-color-selection';
        
        if (!isAuthenticated && !isAuthRoute) {
          return '/login';
        }
        
        if (isAuthenticated && isAuthRoute) {
          return '/dashboard';
        }
        
        // Check if business profile exists - only redirect for certain routes
        if (isAuthenticated && !isOnboardingRoute) {
          final businessState = ref.read(businessProvider);
          
          // If business is still loading, don't redirect yet
          if (businessState.isLoading) {
            return null;
          }
          
          final business = businessState.value;
          
          // Only redirect to onboarding for menu, orders, services, bookings, and qr routes
          // Allow dashboard to show the "Create Business Profile" button
          if (business == null && 
              (state.matchedLocation.startsWith('/menu') || 
               state.matchedLocation.startsWith('/orders') || 
               state.matchedLocation.startsWith('/services') ||
               state.matchedLocation.startsWith('/bookings') ||
               state.matchedLocation.startsWith('/qr'))) {
            return '/onboarding';
          }
        }
        
        return null;
      },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const BusinessOnboardingScreen(),
      ),
      GoRoute(
        path: '/theme-color-selection',
        builder: (context, state) => const ThemeColorSelectionScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ShellWithNavBar(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/menu',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MenuScreen(),
            ),
          ),
          GoRoute(
            path: '/orders',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: OrdersScreen(),
            ),
          ),
          GoRoute(
            path: '/services',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ServicesScreen(),
            ),
          ),
          GoRoute(
            path: '/bookings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: BookingsScreen(),
            ),
          ),
          GoRoute(
            path: '/qr',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: QRScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
    ],
    );
  }
}
