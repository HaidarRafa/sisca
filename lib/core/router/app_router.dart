import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/approval/presentation/approvals_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/booking/presentation/booking_detail_screen.dart';
import '../../features/booking/presentation/booking_form_screen.dart';
import '../../features/booking/presentation/bookings_screen.dart';
import '../../features/booking/presentation/verify_return_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/inventory/presentation/inventory_manage_screen.dart';
import '../../features/inventory/presentation/item_detail_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import 'router_notifier.dart';
import 'routes.dart';

/// Router utama dengan redirect berdasarkan status login & role (PRD Â§9).
final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final RouterNotifier notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: notifier,
    redirect: (_, GoRouterState state) => notifier.redirect(state),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.inventory,
        builder: (context, state) => const InventoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.inventoryManage,
        builder: (context, state) =>
            InventoryManageScreen(itemId: state.uri.queryParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.inventoryDetail,
        builder: (context, state) =>
            ItemDetailScreen(itemId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.bookingNew,
        builder: (context, state) => const BookingFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.bookings,
        builder: (context, state) => const BookingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.bookingDetail,
        builder: (context, state) =>
            BookingDetailScreen(bookingId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.bookingVerify,
        builder: (context, state) =>
            VerifyReturnScreen(bookingId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.approvals,
        builder: (context, state) =>
            ApprovalsScreen(initialTab: state.uri.queryParameters['tab']),
      ),
      GoRoute(
        path: AppRoutes.history,
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
});
