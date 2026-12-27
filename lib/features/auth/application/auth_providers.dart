import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user_model.dart';
import '../data/auth_repository.dart';
import '../data/firebase_auth_repository.dart';

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((Ref ref) {
      final FirebaseAuthRepository repo = FirebaseAuthRepository(
        FirebaseAuth.instance,
        FirebaseFirestore.instance,
      );
      ref.onDispose(repo.dispose);
      return repo;
    });

/// Profil pengguna aktif; `null` berarti belum login.
final StreamProvider<UserModel?> authStateProvider =
    StreamProvider<UserModel?>((Ref ref) {
      return ref.watch(authRepositoryProvider).authStateChanges();
    });

