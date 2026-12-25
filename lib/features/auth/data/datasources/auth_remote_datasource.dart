import 'package:firebase_auth/firebase_auth.dart';
import 'package:localfixers/core/errors/app_exception.dart';

class AuthRemoteDatasource {
  final FirebaseAuth? _firebaseAuth;

  AuthRemoteDatasource({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;

  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw const AuthAppException('No user with this email exists.');
      } else if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        throw const AuthAppException('Invalid email or password.');
      }
      throw AuthAppException(e.message ?? 'An error occurred during sign in.');
    } catch (e) {
      throw AuthAppException(e.toString());
    }
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw const AuthAppException('The password provided is too weak.');
      } else if (e.code == 'email-already-in-use') {
        throw const AuthAppException(
          'The account already exists for that email.',
        );
      }
      throw AuthAppException(e.message ?? 'An error occurred during sign up.');
    } catch (e) {
      throw AuthAppException(e.toString());
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
