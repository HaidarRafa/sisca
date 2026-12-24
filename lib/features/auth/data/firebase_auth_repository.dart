import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/models/user_model.dart';
import 'auth_exception.dart';
import 'auth_repository.dart';

/// Implementasi [AuthRepository] memakai Firebase Auth + Cloud Firestore.
///
/// Login memakai email sintetis `nim@himpunan.app` (PRD §13 O-1).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._firestore) {
    _authSubscription = _auth.authStateChanges().listen((User? user) async {
      if (user == null) {
        _cached = null;
        if (!_profileController.isClosed) {
          _profileController.add(null);
        }
      } else {
        try {
          final UserModel? profile = await fetchProfile(user.uid);
          _cached = profile;
          if (!_profileController.isClosed) {
            _profileController.add(profile);
          }
        } catch (_) {
          _cached = null;
          if (!_profileController.isClosed) {
            _profileController.add(null);
          }
        }
      }
    });
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  UserModel? _cached;
  final StreamController<UserModel?> _profileController =
      StreamController<UserModel?>.broadcast();
  StreamSubscription<User?>? _authSubscription;

  static const String _emailDomain = 'himpunan.app';

  @override
  UserModel? get currentUser => _cached;

  String _emailFor(String nim) => '${nim.trim()}@$_emailDomain';

  @override
  Stream<UserModel?> authStateChanges() async* {
    final User? currentFirebaseUser = _auth.currentUser;
    if (currentFirebaseUser == null) {
      _cached = null;
      yield null;
    } else {
      try {
        final UserModel? profile = await fetchProfile(currentFirebaseUser.uid);
        _cached = profile;
        yield profile;
      } catch (_) {
        _cached = null;
        yield null;
      }
    }
    yield* _profileController.stream;
  }

  @override
  Future<UserModel?> fetchProfile(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .get();
    if (!doc.exists) {
      return null;
    }
    return UserModel.fromFirestore(doc);
  }

  @override
  Future<UserModel> register({
    required String nim,
    required String name,
    required String inviteCode,
    required String password,
  }) async {
    User? createdUser;
    try {
      final UserCredential credential = await _auth
          .createUserWithEmailAndPassword(
            email: _emailFor(nim),
            password: password,
          );
      createdUser = credential.user;

      final DocumentSnapshot<Map<String, dynamic>> codeDoc = await _firestore
          .collection(FirestorePaths.inviteCodes)
          .doc(inviteCode.trim())
          .get();
      final bool codeActive = (codeDoc.data()?['active'] as bool?) ?? false;
      if (!codeDoc.exists || !codeActive) {
        throw const AuthException(
          'Kode undangan tidak valid atau sudah tidak aktif.',
        );
      }

      final UserModel model = UserModel(
        uid: createdUser!.uid,
        nim: nim.trim(),
        name: name.trim(),
        role: UserRole.member,
        active: true,
      );
      final DocumentReference<Map<String, dynamic>> userRef = _firestore
          .collection(FirestorePaths.users)
          .doc(model.uid);

      await _firestore.runTransaction((Transaction transaction) async {
        final DocumentSnapshot<Map<String, dynamic>> existing =
            await transaction.get(userRef);
        if (existing.exists) {
          throw const AuthException('NIM sudah terdaftar.');
        }
        transaction.set(userRef, model.toCreateMap());
      });

      _cached = model;
      if (!_profileController.isClosed) {
        _profileController.add(model);
      }
      return model;
    } on AuthException {
      await _deleteAccount(createdUser);
      rethrow;
    } on FirebaseAuthException catch (error) {
      await _deleteAccount(createdUser);
      throw AuthException(_mapAuthError(error));
    } on FirebaseException catch (error) {
      await _deleteAccount(createdUser);
      throw AuthException('Gagal mengakses database: ${error.message}');
    } catch (_) {
      await _deleteAccount(createdUser);
      throw const AuthException('Registrasi gagal. Coba lagi.');
    }
  }

  @override
  Future<UserModel> signIn({
    required String nim,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: _emailFor(nim),
        password: password,
      );
      final UserModel? profile = await fetchProfile(credential.user!.uid);
      if (profile == null) {
        await _auth.signOut();
        throw const AuthException(
          'Data akun tidak ditemukan. Hubungi pengurus.',
        );
      }
      if (!profile.active) {
        await _auth.signOut();
        throw const AuthException('Akun Anda tidak aktif. Hubungi pengurus.');
      }
      _cached = profile;
      if (!_profileController.isClosed) {
        _profileController.add(profile);
      }
      return profile;
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_mapAuthError(error));
    } on FirebaseException catch (error) {
      throw AuthException('Gagal mengakses database: ${error.message}');
    } catch (_) {
      throw const AuthException('Gagal masuk. Coba lagi.');
    }
  }

  @override
  Future<void> signOut() async {
    _cached = null;
    if (!_profileController.isClosed) {
      _profileController.add(null);
    }
    await _auth.signOut();
  }

  void dispose() {
    _authSubscription?.cancel();
    _profileController.close();
  }

  Future<void> _deleteAccount(User? user) async {
    if (user == null) {
      return;
    }
    try {
      await user.delete();
    } on FirebaseAuthException {
      // Abaikan; akun yatim bisa dibersihkan manual di Firebase Console.
    }
  }

  String _mapAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'NIM sudah terdaftar.';
      case 'invalid-email':
        return 'Format NIM tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'NIM atau kata sandi salah.';
      case 'user-disabled':
        return 'Akun Anda dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Koneksi bermasalah. Periksa jaringan Anda.';
      default:
        return 'Gagal memproses autentikasi. Coba lagi.';
    }
  }
}

