import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/user_model.dart';
import 'package:sisca/core/router/router_notifier.dart';
import 'package:sisca/core/router/routes.dart';

UserModel _user({UserRole role = UserRole.member, bool active = true}) {
  return UserModel(
    uid: 'u1',
    nim: '2210512001',
    name: 'Anggota Uji',
    role: role,
    active: active,
  );
}

String? _resolve(
  String location, {
  UserModel? user,
  bool isLoading = false,
  bool hasError = false,
}) {
  return resolveRedirect(
    location: location,
    user: user,
    isLoading: isLoading,
    hasError: hasError,
  );
}

void main() {
  group('resolveRedirect - state belum pasti', () {
    test('loading tidak redirect', () {
      expect(_resolve(AppRoutes.home, isLoading: true), isNull);
    });

    test('error tidak redirect', () {
      expect(_resolve(AppRoutes.home, hasError: true), isNull);
    });
  });

  group('resolveRedirect - belum login', () {
    test('di /login dibiarkan', () {
      expect(_resolve(AppRoutes.login), isNull);
    });

    test('di /register dibiarkan', () {
      expect(_resolve(AppRoutes.register), isNull);
    });

    test('di rute terproteksi diarahkan ke /login', () {
      expect(_resolve(AppRoutes.home), AppRoutes.login);
      expect(_resolve(AppRoutes.dashboard), AppRoutes.login);
    });
  });

  group('resolveRedirect - sudah login', () {
    test('anggota di /login diarahkan ke /home', () {
      expect(_resolve(AppRoutes.login, user: _user()), AppRoutes.home);
    });

    test('pengurus di /login diarahkan ke /dashboard', () {
      expect(
        _resolve(AppRoutes.login, user: _user(role: UserRole.admin)),
        AppRoutes.dashboard,
      );
    });

    test('anggota di /dashboard dikoreksi ke /home', () {
      expect(_resolve(AppRoutes.dashboard, user: _user()), AppRoutes.home);
    });

    test('pengurus di /home dikoreksi ke /dashboard', () {
      expect(
        _resolve(AppRoutes.home, user: _user(role: UserRole.admin)),
        AppRoutes.dashboard,
      );
    });

    test('anggota di /home dibiarkan; pengurus di /dashboard dibiarkan', () {
      expect(_resolve(AppRoutes.home, user: _user()), isNull);
      expect(
        _resolve(AppRoutes.dashboard, user: _user(role: UserRole.admin)),
        isNull,
      );
    });
  });

  group('resolveRedirect - guard role', () {
    test('anggota di rute khusus pengurus diarahkan ke /home', () {
      expect(_resolve(AppRoutes.approvals, user: _user()), AppRoutes.home);
      expect(_resolve(AppRoutes.history, user: _user()), AppRoutes.home);
      expect(
        _resolve(AppRoutes.inventoryManage, user: _user()),
        AppRoutes.home,
      );
    });

    test('pengurus boleh membuka kelola barang', () {
      expect(
        _resolve(AppRoutes.inventoryManage, user: _user(role: UserRole.admin)),
        isNull,
      );
    });

    test('pengurus di rute khusus anggota diarahkan ke /dashboard', () {
      expect(
        _resolve(AppRoutes.bookings, user: _user(role: UserRole.admin)),
        AppRoutes.dashboard,
      );
      expect(
        _resolve(AppRoutes.bookingNew, user: _user(role: UserRole.admin)),
        AppRoutes.dashboard,
      );
    });

    test('akses sesuai role dibiarkan', () {
      expect(_resolve(AppRoutes.bookings, user: _user()), isNull);
      expect(_resolve(AppRoutes.bookingNew, user: _user()), isNull);
      expect(
        _resolve(AppRoutes.approvals, user: _user(role: UserRole.admin)),
        isNull,
      );
      expect(
        _resolve(AppRoutes.history, user: _user(role: UserRole.admin)),
        isNull,
      );
      expect(_resolve(AppRoutes.inventory, user: _user()), isNull);
      expect(_resolve(AppRoutes.profile, user: _user()), isNull);
    });
  });

  group('resolveRedirect - verifikasi pengembalian (F5)', () {
    final String verifyPath = AppRoutes.bookingVerifyPath('b1');

    test('anggota diarahkan ke /home', () {
      expect(_resolve(verifyPath, user: _user()), AppRoutes.home);
    });

    test('pengurus dibiarkan', () {
      expect(_resolve(verifyPath, user: _user(role: UserRole.admin)), isNull);
    });
  });

  group('resolveRedirect - akun nonaktif (BR-15)', () {
    test('di rute terproteksi diarahkan ke /login', () {
      expect(
        _resolve(AppRoutes.home, user: _user(active: false)),
        AppRoutes.login,
      );
    });

    test('di /login dibiarkan', () {
      expect(_resolve(AppRoutes.login, user: _user(active: false)), isNull);
    });
  });
}
