import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:driver_delivery_app/presentation/providers/auth_provider.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';

// Screen imports
import 'package:driver_delivery_app/presentation/screens/auth/login_screen.dart';
import 'package:driver_delivery_app/presentation/screens/auth/register_screen.dart';
import 'package:driver_delivery_app/presentation/screens/home/home_screen.dart';
import 'package:driver_delivery_app/presentation/screens/orders/incoming_order_screen.dart';
import 'package:driver_delivery_app/presentation/screens/orders/order_detail_screen.dart';
import 'package:driver_delivery_app/presentation/screens/delivery/pickup_confirmation_screen.dart';
import 'package:driver_delivery_app/presentation/screens/delivery/delivery_screen.dart';
import 'package:driver_delivery_app/presentation/screens/delivery/delivery_success_screen.dart';
import 'package:driver_delivery_app/presentation/screens/history/order_history_screen.dart';
import 'package:driver_delivery_app/presentation/screens/profile/profile_screen.dart';
import 'package:driver_delivery_app/presentation/screens/profile/notification_screen.dart';
import 'package:driver_delivery_app/presentation/screens/earnings/earnings_screen.dart';
import 'package:driver_delivery_app/presentation/screens/earnings/withdraw_earnings_screen.dart';

Order? _orderFromExtra(Object? extra) {
  if (extra is Order) {
    return extra;
  }
  return null;
}

class _MissingOrderScreen extends StatelessWidget {
  const _MissingOrderScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded,
                size: 48, color: Colors.orange),
            const SizedBox(height: 16),
            const Text('Missing or invalid order data'),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}

// Route name constants
class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String incomingOrder = '/incoming-order';
  static const String orderDetail = '/order-detail';
  static const String pickupConfirmation = '/pickup-confirmation';
  static const String delivery = '/delivery';
  static const String deliverySuccess = '/delivery-success';
  static const String history = '/history';
  static const String profile = '/profile';
  static const String earnings = '/earnings';
  static const String withdraw = '/withdraw';
  static const String notifications = '/notifications';
}

/// Application router using go_router
/// Handles auth redirect and order-based navigation
GoRouter createAppRouter(WidgetRef ref) {
  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isLoggedIn = ref.read(authProvider);
      final isLoginPage = state.matchedLocation == AppRoutes.login;
      final isRegisterPage = state.matchedLocation == AppRoutes.register;
      // Allow unauthenticated access to login and register flow pages
      if (!isLoggedIn && !isLoginPage && !isRegisterPage) {
        return AppRoutes.login;
      }
      if (isLoggedIn && isLoginPage) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) {
          final step =
              int.tryParse(state.uri.queryParameters['step'] ?? '1') ?? 1;
          return RegisterScreen(initialStep: step);
        },
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.incomingOrder,
        name: 'incoming-order',
        builder: (context, state) {
          final order = _orderFromExtra(state.extra);
          if (order == null) return const _MissingOrderScreen();
          return IncomingOrderScreen(order: order);
        },
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        name: 'order-detail',
        builder: (context, state) {
          final order = _orderFromExtra(state.extra);
          if (order == null) return const _MissingOrderScreen();
          return OrderDetailScreen(order: order);
        },
      ),
      GoRoute(
        path: AppRoutes.pickupConfirmation,
        name: 'pickup-confirmation',
        builder: (context, state) {
          final order = _orderFromExtra(state.extra);
          if (order == null) return const _MissingOrderScreen();
          return PickupConfirmationScreen(order: order);
        },
      ),
      GoRoute(
        path: AppRoutes.delivery,
        name: 'delivery',
        builder: (context, state) {
          final order = _orderFromExtra(state.extra);
          if (order == null) return const _MissingOrderScreen();
          return DeliveryScreen(order: order);
        },
      ),
      GoRoute(
        path: AppRoutes.deliverySuccess,
        name: 'delivery-success',
        builder: (context, state) {
          final order = _orderFromExtra(state.extra);
          if (order == null) return const _MissingOrderScreen();
          return DeliverySuccessScreen(order: order);
        },
      ),
      GoRoute(
        path: AppRoutes.history,
        name: 'history',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        builder: (context, state) => const NotificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.earnings,
        name: 'earnings',
        builder: (context, state) => const EarningsScreen(),
      ),
      GoRoute(
        path: AppRoutes.withdraw,
        name: 'withdraw',
        builder: (context, state) => const WithdrawEarningsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.matchedLocation}'),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}
