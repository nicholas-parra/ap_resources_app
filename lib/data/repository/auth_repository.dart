import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../service/auth_helper.dart';
import '../models/user.dart';

class AuthRepository {
  final _authService = AuthHelper();

  User _toUser(firebase_auth.User user) {
    if (user.email == null) {
      throw ArgumentError("User does not have email");
    }
    return User(uid: user.uid, email: user.email!);
  }

  User get currentUser {
    final firebase_auth.User? user = _authService.getUser();
    if (user == null) {
      throw StateError("User not logged in");
    }
    return _toUser(user);
  }

  Future<User> register({
    required String email, required String password
  }) async {
    final firebase_auth.User? user = 
      await _authService.createUserWithEmail(email, password);

    if (user == null) {
      throw StateError('Account creation did not return a user.');
    }
      
    return _toUser(user);
  }

  Future<User> signIn({
    required String email, required String password
  }) async {
    final user = await _authService.signInWithEmail(email, password);

    if (user == null) {
      throw StateError('Account creation did not return a user.');
    }
      
    return _toUser(user);
  }

  Future<void> logOut() => _authService.logOut();

  Future<bool> deleteUser({required String password}) async {
    final email = currentUser.email;

    try {
      await _authService.reauthenticateWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _authService.deleteCurrentUser();
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      log('Reauth error: ${e.code} - ${e.message}');
      return false;
    }
  }
}