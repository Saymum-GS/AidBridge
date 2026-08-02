import 'package:aidbridge/core/models/session_data.dart';
import 'package:aidbridge/features/auth/data/auth_local_repository.dart';
import 'package:aidbridge/features/auth/data/firebase_auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/checklist/providers/checklist_provider.dart';
import 'package:aidbridge/features/contacts/providers/contacts_provider.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:aidbridge/features/users/providers/users_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authLocalRepositoryProvider = Provider<AuthLocalRepository>((ref) {
  return AuthLocalRepository(
    ref.watch(usersRepositoryProvider),
    ref.watch(historyRepositoryProvider),
  );
});

class AuthActionState {
  const AuthActionState({this.isLoading = false, this.errorMessage});

  final bool isLoading;
  final String? errorMessage;

  AuthActionState copyWith({bool? isLoading, String? errorMessage}) {
    return AuthActionState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => const AuthActionState();

  Future<bool> login({required String email, required String password}) async {
    state = const AuthActionState(isLoading: true);
    try {
      try {
        await ref
            .read(firebaseAuthRepositoryProvider)
            .login(email: email, password: password);
      } on AuthException catch (e) {
        if (e.message != 'network-error' &&
            e.message != 'Incorrect email or password.') {
          // We only fallback to local if it's a network error or user not found on Firebase.
          // However, for demo accounts, they won't exist on Firebase, so we fallback for incorrect credentials too.
        }
      }

      final session = await ref
          .read(authLocalRepositoryProvider)
          .login(email: email, password: password);
      ref.read(sessionProvider.notifier).setSession(session);
      ref.invalidate(usersControllerProvider);
      state = const AuthActionState();
      return true;
    } on AuthException catch (error) {
      state = AuthActionState(errorMessage: error.message);
      return false;
    }
  }

  Future<bool> signupCitizen({
    required String fullName,
    required String email,
    required String password,
    required String phoneNumber,
    required String neighborhood,
  }) async {
    state = const AuthActionState(isLoading: true);
    try {
      await ref
          .read(firebaseAuthRepositoryProvider)
          .signup(email: email, password: password);

      final session = await ref
          .read(authLocalRepositoryProvider)
          .signupCitizen(
            fullName: fullName,
            email: email,
            password: password,
            phoneNumber: phoneNumber,
            neighborhood: neighborhood,
          );
      ref.read(sessionProvider.notifier).setSession(session);
      ref.invalidate(usersControllerProvider);
      state = const AuthActionState();
      return true;
    } on AuthException catch (error) {
      state = AuthActionState(errorMessage: error.message);
      return false;
    }
  }

  Future<void> logout(SessionData session) async {
    try {
      await ref.read(firebaseAuthRepositoryProvider).logout();
    } catch (_) {}

    await ref.read(authLocalRepositoryProvider).logout(session);
    ref.read(sessionProvider.notifier).clear();
    ref.invalidate(usersControllerProvider);
    ref.invalidate(contactsControllerProvider);
    ref.invalidate(checklistControllerProvider);
  }

  void clearError() {
    state = const AuthActionState();
  }
}

final firebaseAuthRepositoryProvider = Provider<FirebaseAuthRepository>((ref) {
  return FirebaseAuthRepository(FirebaseAuth.instance);
});

final authControllerProvider =
    NotifierProvider<AuthController, AuthActionState>(AuthController.new);
