/// Exception autentikasi dengan pesan ramah pengguna (Bahasa Indonesia).
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
