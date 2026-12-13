import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../service/auth_service.dart';

class AuthRepository {
  AuthRepository(this._authService);
  
  final AuthService _authService;

  Stream<String?> get uidChanges =>
    _authService.instance.authStateChanges()
        .map((user) => user?.uid)
        .distinct();

  firebase_auth.User? get currentUser =>
      _authService.getUser();

  String? get currentUid => currentUser?.uid;


  Future<void> updateProfile({
    required String displayName, String? photoUrl
  }) async {
    await _authService.updateProfile(displayName, photoUrl);
  }

  Future<String> register({
    required String username, required String email, required String password
  }) async {
    final firebaseUser = await _authService.createUserWithEmail(email, password);

    if (firebaseUser == null) {
      throw StateError('Account creation did not return a user.');
    }

    return firebaseUser.uid;
  }

  Future<void> signIn({
    required String email, required String password
  }) async {
    final firebaseUser = await _authService.signInWithEmail(email, password);

    if (firebaseUser == null) {
      throw StateError('Sign-in did not return a user.');
    }
  }

  Future<void> logOut() => _authService.logOut();

  Future<void> reauthenticateUser({required String password}) async {
    await _authService.reauthenticateWithEmailAndPassword(
      password: password,
    );
  }

  // Future<void> deleteUser({required String password}) async {
  //   await reauthenticateUser(password: password);
  //   // TODO: Coordinate account deletion in StudentRepository, 
  //   //  as AuthRepository should be independent of app-specific data 
  //   await _dbRepo.deleteRecords(uid: _authService.getUser()!.uid);
  //   await _authService.deleteCurrentUser();
  // }

  Future<void> deleteCurrentAccount({
    required String uid,
  }) async {
    if (currentUid != uid) {
      throw StateError(
        'The authenticated account has changed.',
      );
    }

    await _authService.deleteCurrentUser();
  }
}