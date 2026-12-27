import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/utils/validators.dart';

void main() {
  group('Validators.password', () {
    test('menolak kosong dan null', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password(null), isNotNull);
    });

    test('menolak kurang dari 6 karakter', () {
      expect(Validators.password('12345'), isNotNull);
    });

    test('menerima 6 karakter atau lebih', () {
      expect(Validators.password('123456'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('menolak konfirmasi tidak cocok', () {
      expect(Validators.confirmPassword('abc123', 'abc124'), isNotNull);
    });

    test('menerima konfirmasi cocok', () {
      expect(Validators.confirmPassword('abc123', 'abc123'), isNull);
    });

    test('menolak konfirmasi kosong', () {
      expect(Validators.confirmPassword('', 'abc123'), isNotNull);
    });
  });
}
