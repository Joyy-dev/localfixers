import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:localfixers/services/session_manager.dart';

class SessionRestoreResult {
  final String? role;
  final bool expiredByInactivity;

  const SessionRestoreResult({
    this.role,
    this.expiredByInactivity = false,
  });
}

class Auth {
  static const String roleBuyer = 'Purchase A Service';
  static const String roleSeller = 'Sell a Service';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SessionManager _sessionManager;

  Auth({SessionManager? sessionManager})
      : _sessionManager = sessionManager ?? SessionManager();

  Future<UserCredential?> signUP({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String password,
    required String userRole,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        try {
          await _firestore.collection('users').doc(userCredential.user!.uid).set({
            'uid': userCredential.user!.uid,
            'fullName': fullName,
            'email': email,
            'phoneNumber': phoneNumber,
            'role': userRole,
            'createdAt': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          // Clean up the newly created Auth user if writing the Firestore profile fails.
          await userCredential.user!.delete();
          rethrow;
        }
      }
      return userCredential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception('The password provided is too weak.');
      } else if (e.code == 'email-already-in-use') {
        throw Exception('The account already exists for that email.');
      }
      throw Exception(e.message ?? 'An error occurred during sign up.');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<UserCredential> signIn({required String email, required String password}) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('No user with this email exists.');
      } else if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        throw Exception('Invalid email or password.');
      }
      throw Exception(e.message ?? 'An error occurred during sign in.');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> signOut() async {
    await _sessionManager.clearSession();
    await _auth.signOut();
  }

  Future<SessionRestoreResult> restoreActiveSession() async {
    final user = _auth.currentUser;
    if (user == null) {
      return const SessionRestoreResult();
    }

    final isValid = await _sessionManager.isSessionValid();
    if (!isValid) {
      final expired = await _sessionManager.didExpireDueToInactivity();
      await signOut();
      return SessionRestoreResult(expiredByInactivity: expired);
    }

    await _sessionManager.recordActivity();
    try {
      final role = await getUserRole(user.uid);
      return SessionRestoreResult(role: role);
    } catch (_) {
      final cachedRole = await _sessionManager.getCachedRole();
      return SessionRestoreResult(role: cachedRole);
    }
  }

  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      
      final data = doc.data();

      return data?['role'];
    } catch (e) {
      throw Exception('Failed to fetch user role');
    }
  }
}