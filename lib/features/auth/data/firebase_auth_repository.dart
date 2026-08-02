import 'package:aidbridge/features/auth/data/auth_local_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthRepository {
  FirebaseAuthRepository(this._firebaseAuth);

  final FirebaseAuth _firebaseAuth;

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        throw const AuthException('Incorrect email or password.');
      } else if (e.code == 'network-request-failed') {
        throw const AuthException(
          'network-error',
        ); // Special code to trigger local fallback
      }
      throw AuthException(e.message ?? 'Authentication failed.');
    } catch (e) {
      throw const AuthException('An unexpected error occurred during login.');
    }
  }

  Future<UserCredential> signup({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw const AuthException('An account with this email already exists.');
      } else if (e.code == 'weak-password') {
        throw const AuthException('The password provided is too weak.');
      } else if (e.code == 'network-request-failed') {
        throw const AuthException(
          'Network error. Unable to connect to Firebase.',
        );
      }
      throw AuthException(e.message ?? 'Failed to create account.');
    } catch (e) {
      throw const AuthException('An unexpected error occurred during signup.');
    }
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }
}
