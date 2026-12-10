import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_exception.dart';
import 'auth_providers.dart';

/// State form autentikasi: sedang memproses dan/atau pesan error.
class AuthFormState {
  const AuthFormState({this.isLoading = false, this.errorMessage});

  final bool isLoading;
  final String? errorMessage;
}

final NotifierProvider<AuthController, AuthFormState> authControllerProvider =
    NotifierProvider<AuthController, AuthFormState>(AuthController.new);

class AuthController extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  Future<bool> register({
    required String nim,
    required String name,
    required String inviteCode,
    required String password,
  }) async {
    state = const AuthFormState(isLoading: true);
    try {
      await ref
          .read(authRepositoryProvider)
          .register(
            nim: nim,
            name: name,
            inviteCode: inviteCode,
            password: password,
          );
      state = const AuthFormState();
      return true;
    } on AuthException catch (error) {
      state = AuthFormState(errorMessage: error.message);
      return false;
    } catch (_) {
      state = const AuthFormState(errorMessage: 'Registrasi gagal. Coba lagi.');
      return false;
    }
  }

  Future<bool> signIn({required String nim, required String password}) async {
    state = const AuthFormState(isLoading: true);
    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(nim: nim, password: password);
      state = const AuthFormState();
      return true;
    } on AuthException catch (error) {
      state = AuthFormState(errorMessage: error.message);
      return false;
    } catch (_) {
      state = const AuthFormState(errorMessage: 'Gagal masuk. Coba lagi.');
      return false;
    }
  }

  Future<void> signOut() async {
    state = const AuthFormState(isLoading: true);
    try {
      await ref.read(authRepositoryProvider).signOut();
    } finally {
      state = const AuthFormState();
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = const AuthFormState();
    }
  }
}
