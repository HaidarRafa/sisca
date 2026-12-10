import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sisca/features/auth/presentation/login_screen.dart';
import 'package:sisca/features/auth/presentation/register_screen.dart';

Widget _wrap(Widget child) {
  return ProviderScope(child: MaterialApp(home: child));
}

void main() {
  group('LoginScreen', () {
    testWidgets('menampilkan dua field dan aksi masuk', (tester) async {
      await tester.pumpWidget(_wrap(const LoginScreen()));
      await tester.pump();

      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
      expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
    });

    testWidgets('validasi kosong menampilkan pesan wajib isi', (tester) async {
      await tester.pumpWidget(_wrap(const LoginScreen()));
      await tester.pump();

      final Finder submit = find.widgetWithText(FilledButton, 'Masuk');
      await tester.ensureVisible(submit);
      await tester.pump();
      await tester.tap(submit);
      await tester.pump();

      expect(find.text('NIM wajib diisi.'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    });
  });

  group('RegisterScreen', () {
    testWidgets('menampilkan lima field dan helper kode undangan', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const RegisterScreen()));
      await tester.pump();

      expect(find.byType(TextFormField), findsNWidgets(5));
      expect(find.text('Minta kode undangan ke pengurus.'), findsOneWidget);
      expect(find.text('Minimal 6 karakter.'), findsOneWidget);
    });

    testWidgets('validasi kosong menampilkan pesan wajib isi', (tester) async {
      await tester.pumpWidget(_wrap(const RegisterScreen()));
      await tester.pump();

      final Finder submit = find.widgetWithText(FilledButton, 'Daftar');
      await tester.ensureVisible(submit);
      await tester.pump();
      await tester.tap(submit);
      await tester.pump();

      expect(find.text('NIM wajib diisi.'), findsOneWidget);
      expect(find.text('Nama lengkap wajib diisi.'), findsOneWidget);
      expect(find.text('Kode undangan wajib diisi.'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
      expect(find.text('Konfirmasi kata sandi wajib diisi.'), findsOneWidget);
    });
  });
}
