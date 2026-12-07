import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';
import '../service/auth_helper.dart';
import '../models/user.dart';

class AuthRepository extends ChangeNotifier {
  final _authService = AuthHelper();
  firebase_auth.User? _user;
  firebase_auth.User? get user => _user;

  AuthRepository() {
    // Listen to changes and notify the UI
    _authService.instance.authStateChanges().listen((firebase_auth.User? user) {
      _user = user;
      notifyListeners();
    });
  }

  User _toUser(firebase_auth.User user) {
    if (user.email == null) {
      throw ArgumentError("User does not have email");
    }
    if (user.displayName == null) {
      throw ArgumentError("User does not have display name");
    }
    return User(uid: user.uid, email: user.email!, username: user.displayName!);
  }

  User get currentUser {
    final firebase_auth.User? user = _authService.getUser();
    if (user == null) {
      throw StateError("User not logged in");
    }
    return _toUser(user);
  }

  Future<bool> updateProfile({
    required String displayName, String? photoUrl
  }) async {
    try {
      await _authService.updateProfile(displayName, photoUrl);
      return true;
    } on StateError catch (e) {
      log('Profile update error: ${e.message}');
      return false;
    }
  }

  Future<User> register({
    required String username, required String email, required String password
  }) async {
    final firebase_auth.User? user = await _authService.createUserWithEmail(email, password);

    if (user == null) {
      throw StateError('Account creation did not return a user.');
    }

    final profileUpdateResult = await updateProfile(displayName: username, photoUrl: null);

    if (profileUpdateResult == false) {
      throw StateError('Issue with profile update');
    }
      
    final updatedUser = await _authService.getUser();

    if (updatedUser == null) {
      throw StateError('Updated user somehow does not exist.');
    }

    return _toUser(updatedUser);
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