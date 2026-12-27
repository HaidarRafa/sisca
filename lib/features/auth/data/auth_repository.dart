import '../../../core/models/user_model.dart';

/// Antarmuka autentikasi (PRD §10 F1). Akses Firebase hanya di implementasi.
abstract class AuthRepository {
  /// Profil pengguna aktif; `null` berarti belum login / sesi berakhir.
  Stream<UserModel?> authStateChanges();

  /// Profil yang sedang aktif (hasil cache dari stream), untuk akses sinkron.
  UserModel? get currentUser;

  Future<UserModel> register({
    required String nim,
    required String name,
    required String inviteCode,
    required String password,
  });

  Future<UserModel> signIn({required String nim, required String password});

  Future<void> signOut();

  Future<UserModel?> fetchProfile(String uid);
}
