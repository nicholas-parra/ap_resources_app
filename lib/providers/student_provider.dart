import 'dart:async';

import 'package:ap_resources_app/data/models/course.dart';
import 'package:ap_resources_app/data/models/student.dart';
import 'package:ap_resources_app/data/repository/account_repository.dart';
import 'package:ap_resources_app/data/repository/auth_repository.dart';
import 'package:ap_resources_app/data/repository/student_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';

class StudentProvider extends ChangeNotifier {
  StudentProvider(this._authRepo, this._accountRepo, this._studentRepo) {
    _subscription = _studentRepo.studentChanges.listen(
      (Student? student) {
        _student = student;
        _isInitializing = false;
        _isWorking = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _student = null;
        _isInitializing = false;
        _isWorking = false;
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  final AuthRepository _authRepo;
  final AccountRepository _accountRepo;
  final StudentRepository _studentRepo;

  late final StreamSubscription<Student?> _subscription; 

  Student? _student;
  Student? get student => _student;

  List<Course> _courses = [];
  List<Course> get courses => _courses;

  bool _isInitializing = true;
  bool get isInitializing => _isInitializing;

  bool _isWorking = false;
  bool get isLoading => _isInitializing || _isWorking;

  bool get isSignedIn => _authRepo.currentUser != null;
  // Handles case where user creates account for authentication/registration 
  //  but user document isn't created by StudentService yet
  // Authenticated and "Loaded" are separate states
  bool get hasStudent => _student != null;

  // TODO: Separate into operationError and streamError
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    return _execute(() async {
      await _studentRepo.registerStudent(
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
      await _authRepo.signIn(
        email: email,
        password: password,
      );
    });
  }

  Future<bool> updateProfile({
    required String username,
    String? bio,
  }) async {
    return _execute(() async {
      await _studentRepo.updateProfile(
        username: username,
        bio: bio,
      );
    });
  }

  Future<bool> logOut() async {
    return _execute(() async {
      await _authRepo.logOut();
    });
  }

  Future<bool> deleteUser({required String password}) async {
    return _execute(() async {
      await _accountRepo.deleteAccount(password: password);
    });
  }

  Future<bool> _execute(Future<void> Function() operation) async {
    if (_isWorking) return false;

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