import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_providers.dart';
import '../models/user_model.dart';
import 'routes.dart';

/// Menjembatani perubahan sesi (Riverpod) ke GoRouter sebagai `refreshListenable`.
///
/// Router dibuat sekali dan stabil; perubahan auth memicu `notifyListeners`
/// sehingga `redirect` dievaluasi ulang tanpa membangun ulang GoRouter.
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen<AsyncValue<UserModel?>>(
      authStateProvider,
      (_, _) => notifyListeners(),
    );
  }

  final Ref _ref;

  String? redirect(GoRouterState state) {
    final AsyncValue<UserModel?> auth = _ref.read(authStateProvider);
    return resolveRedirect(
      location: state.matchedLocation,
      user: auth.value,
      isLoading: !auth.hasValue && !auth.hasError,
      hasError: auth.hasError,
    );
  }
}

/// Logika redirect murni (tanpa Firebase) agar mudah diuji.
///
/// - `hasError` / `isLoading` → tidak redirect (biarkan layar saat ini).
/// - Akun nonaktif diperlakukan seperti belum login (BR-15).
/// - Belum login hanya boleh di `/login` dan `/register`.
/// - Sudah login di rute auth → rumah sesuai role; rute rumah yang salah → dikoreksi.
String? resolveRedirect({
  required String location,
  required UserModel? user,
  required bool isLoading,
  required bool hasError,
}) {
  if (hasError || isLoading) {
    return null;
  }

  final bool isAuthRoute =
      location == AppRoutes.login || location == AppRoutes.register;
  final bool isLoggedIn = user != null && user.active;

  if (!isLoggedIn) {
    return isAuthRoute ? null : AppRoutes.login;
  }

  final String home = _homeFor(user);
  if (isAuthRoute) {
    return home;
  }

  // Rute khusus satu role (PRD §8). Salah role dikoreksi ke home role-nya.
  const Set<String> memberOnlyRoutes = <String>{
    AppRoutes.bookings,
    AppRoutes.bookingNew,
  };
  const Set<String> adminOnlyRoutes = <String>{
    AppRoutes.approvals,
    AppRoutes.history,
    AppRoutes.inventoryManage,
  };
  if (memberOnlyRoutes.contains(location) && user.isAdmin) {
    return home;
  }
  if (adminOnlyRoutes.contains(location) && !user.isAdmin) {
    return home;
  }

  // Verifikasi pengembalian (F5) khusus pengurus; path ber-`id` dinamis.
  final bool isBookingVerify = RegExp(r'^/bookings/[^/]+/verify$')
      .hasMatch(location);
  if (isBookingVerify && !user.isAdmin) {
    return home;
  }

  if (location == AppRoutes.home && home != AppRoutes.home) {
    return home;
  }
  if (location == AppRoutes.dashboard && home != AppRoutes.dashboard) {
    return home;
  }
  return null;
}

String _homeFor(UserModel user) {
  return user.isAdmin ? AppRoutes.dashboard : AppRoutes.home;
}
