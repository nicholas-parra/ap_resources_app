import 'dart:developer';
import '../../di/service_locator.dart';
import '../repository/record_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthHelper {
  final _dbRepo = getIt<RecordRepository>();
  final _auth = FirebaseAuth.instance;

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
    required String email,
    required String password,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No user is signed in.');

    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    await user.reauthenticateWithCredential(credential);
  }

  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No user is signed in.');

    await _dbRepo.deleteRecords(uid: user.uid);
    await user.delete();
  }

  // Future<bool> deleteUser(String password) async {
  //   final user = _auth.currentUser!;
  //   AuthCredential credentials = EmailAuthProvider.credential(
  //     email: user.email!, // collected from auth service
  //     password: password, // collected from user input
  //   );
  //   try {
  //     await user.reauthenticateWithCredential(credentials);
  //     await _dbRepo.deleteRecords();
  //     await user.delete();
  //     return true;
  //   } on FirebaseAuthException catch (e) {
  //     log('Auth error: ${e.code} - ${e.message}');
  //     return false;
  //   }
    
  // }
}