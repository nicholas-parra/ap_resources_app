import 'dart:async';

import 'package:ap_resources_app/data/models/course.dart';
import 'package:ap_resources_app/data/models/user.dart';
import 'package:ap_resources_app/data/repository/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  UserProvider(this._authRepo) {
    _subscription = _authRepo.userChanges.listen( 
      (User? user) {
        _user = user;
        _isInitializing = false;
        notifyListeners();
      },
      onError: (Object error) {
        _isInitializing = false;
        _errorMessage = error.toString();
        notifyListeners();
      }
    );
  }

  final AuthRepository _authRepo;
  late final StreamSubscription<User?> _subscription; 

  User? _user;
  User? get user => _user;
  List<Course> _courses = [];
  List<Course> get courses => _courses;

  bool _isInitializing = true;
  bool get isInitializing => _isInitializing;
  bool _isWorking = false;
  bool get isLoading => _isInitializing || _isWorking;

  bool get isSignedIn => _user != null;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    return _execute(() async {
      _user = await _authRepo.register(
        username: username,
        email: email,
        password: password,
      );
    });
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _execute(() async {
      _user = await _authRepo.signIn(
        email: email,
        password: password,
      );
    });
  }

  Future<bool> updateProfile({
    required String displayName,
    String? photoUrl,
  }) async {
    return _execute(() async {
      await _authRepo.updateProfile(
        displayName: displayName,
        photoUrl: photoUrl,
      );
    });
  }

  Future<bool> logOut() async {
    return _execute(() async {
      await _authRepo.logOut();
      _user = null;
    });
  }

  Future<bool> deleteUser({required String password}) async {
    return _execute(() async {
      await _authRepo.deleteUser(password: password);
      _user = null;
    });
  }

  Future<bool> _execute(Future<void> Function() operation) async {
    _isWorking = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await operation();
      return true;
    } on FirebaseAuthException catch (error) {
      _errorMessage = 'Auth error: ${error.code} - ${error.message}';
      return false;
    } on StateError catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      // Return value is saved before 'finally' block is executed then returned after
      _isWorking = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}