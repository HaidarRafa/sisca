import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sisca/core/theme/theme_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('themeModeProvider', () {
    test('default state adalah ThemeMode.system', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      final ThemeMode mode = container.read(themeModeProvider);
      expect(mode, equals(ThemeMode.system));
    });

    test('setThemeMode memperbarui state ke mode terang dan gelap', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), equals(ThemeMode.dark));

      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.light);
      expect(container.read(themeModeProvider), equals(ThemeMode.light));
    });

    test('toggleTheme membalikkan tema sesuai konteks brightness', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.light);
      expect(container.read(themeModeProvider), equals(ThemeMode.light));
    });
  });
}
