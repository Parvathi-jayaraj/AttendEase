import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // SIGNUP
  Future<UserCredential> signUp({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    // Create Firebase Auth account
    UserCredential userCredential =
        await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = userCredential.user!;

    // Create user model
    UserModel userModel = UserModel(
      uid: user.uid,
      fullName: fullName,
      email: email,
      role: role,
      createdAt: DateTime.now().toIso8601String(),
    );

    // Save to Firestore
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(userModel.toMap());

    return userCredential;
  }

  // LOGIN
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  // CURRENT USER
  User? get currentUser {
    return _auth.currentUser;
  }
}