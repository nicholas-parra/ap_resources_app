import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';

class AuthHelper {
  AuthHelper(this._auth);

  final FirebaseAuth _auth;

  User? getUser() {
    return _auth.currentUser;
  }

  FirebaseAuth get instance {
    return _auth;
  }

  Future<User?> createUserWithEmail(String email, String password) async {
    try {
      final UserCredential credential =
        await _auth.createUserWithEmailAndPassword(
          email: email, 
          password: password
        );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      log('Auth error: ${e.code} - ${e.message}');
      return null;
    }
  }

  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final UserCredential credential =
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      log('Auth error: ${e.code} - ${e.message}');
      return null;
    }
  }

  Future<void> updateProfile(String displayName, String? photoUrl) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No signed-in user');
    }

    // Apply updates
    await user.updateDisplayName(displayName);

    // Force reload to get fresh data
    await user.reload();
  }

  Future<void> logOut() async {
    await _auth.signOut(); 
  }

  Future<void> reauthenticateWithEmailAndPassword({
    required String password,
  }) async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) throw StateError('No user is signed in.');

    final email = firebaseUser.email;
    if (email == null) {
      throw StateError('Signed-in user has no email address.');
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    await firebaseUser.reauthenticateWithCredential(credential);
  }

  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No user is signed in.');
    await user.delete();
  }
}