import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:localfixers/core/constants/firebase_collections.dart';
import 'package:localfixers/core/errors/app_exception.dart';
import 'package:localfixers/features/auth/data/models/user_model.dart';

class UserRemoteDatasource {
  final FirebaseFirestore? _firestoreInstance;

  UserRemoteDatasource({FirebaseFirestore? firestore})
      : _firestoreInstance = firestore;

  FirebaseFirestore get _firestore =>
      _firestoreInstance ?? FirebaseFirestore.instance;

  Future<void> createUserProfile(UserModel user) async {
    try {
      await _firestore
          .collection(FirebaseCollections.users)
          .doc(user.uid)
          .set(user.toMap());
    } catch (e) {
      throw AuthAppException('Failed to create user profile: $e');
    }
  }

  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc =
          await _firestore.collection(FirebaseCollections.users).doc(uid).get();
      final data = doc.data();
      if (data == null) return null;
      return UserModel.fromMap(data, uid);
    } catch (_) {
      throw const AuthAppException('Failed to fetch user role');
    }
  }

  Future<String?> getUserRole(String uid) async {
    try {
      final doc =
          await _firestore.collection(FirebaseCollections.users).doc(uid).get();
      return doc.data()?['role'] as String?;
    } catch (_) {
      throw const AuthAppException('Failed to fetch user role');
    }
  }
}
