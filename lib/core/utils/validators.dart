/// Validator input form. Pesan error menyebut penyebab, bukan kode teknis
/// (PRD §11).
class Validators {
  const Validators._();

  static String? requiredField(String? value, {String label = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    return null;
  }

  static String? nim(String? value) {
    final String? base = requiredField(value, label: 'NIM');
    if (base != null) {
      return base;
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value!.trim())) {
      return 'NIM hanya boleh berisi angka.';
    }
    return null;
  }

  static String? minLength(
    String? value,
    int min, {
    String label = 'Kolom ini',
  }) {
    final String? base = requiredField(value, label: label);
    if (base != null) {
      return base;
    }
    if (value!.trim().length < min) {
      return '$label minimal $min karakter.';
    }
    return null;
  }

  static String? password(String? value, {int min = 6}) {
    final String? base = requiredField(value, label: 'Kata sandi');
    if (base != null) {
      return base;
    }
    if (value!.length < min) {
      return 'Kata sandi minimal $min karakter.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final String? base = requiredField(value, label: 'Konfirmasi kata sandi');
    if (base != null) {
      return base;
    }
    if (value != original) {
      return 'Konfirmasi kata sandi tidak cocok.';
    }
    return null;
  }
}
