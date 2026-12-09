import 'package:ap_resources_app/data/repository/record_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../service/auth_helper.dart';
import '../models/user.dart';

class AuthRepository {
  AuthRepository(this._authService, this._dbRepo);
  
  final AuthHelper _authService;
  final RecordRepository _dbRepo;

  Stream<User?> get userChanges => 
    _authService.instance.userChanges().map(_toUser);

  User? _toUser(firebase_auth.User? firebaseUser) {
    if (firebaseUser == null) return null;
    if (firebaseUser.email == null) {
      throw ArgumentError("User does not have email");
    }
    if (firebaseUser.displayName == null) {
      throw ArgumentError("User does not have display name");
    }
    return User(
      uid: firebaseUser.uid, 
      email: firebaseUser.email!, 
      username: firebaseUser.displayName!,
      avatarUrl: firebaseUser.photoURL
    );
  }

  User? get currentUser => _toUser(_authService.getUser());


  Future<void> updateProfile({
    required String displayName, String? photoUrl
  }) async {
    await _authService.updateProfile(displayName, photoUrl);
  }

  Future<User> register({
    required String username, required String email, required String password
  }) async {
    final firebaseUser = await _authService.createUserWithEmail(email, password);

    if (firebaseUser == null) {
      throw StateError('Account creation did not return a user.');
    }

    await updateProfile(displayName: username, photoUrl: null);
      
    final updatedUser = _authService.getUser();

    if (updatedUser == null) {
      throw StateError('Updated user somehow does not exist.');
    }

    return _toUser(updatedUser)!;
  }

  Future<User> signIn({
    required String email, required String password
  }) async {
    final firebaseUser = await _authService.signInWithEmail(email, password);

    if (firebaseUser == null) {
      throw StateError('Account creation did not return a user.');
    }
      
    return _toUser(firebaseUser)!;
  }

  Future<void> logOut() => _authService.logOut();

  Future<void> reauthenticateUser({required String password}) async {
    await _authService.reauthenticateWithEmailAndPassword(
      password: password,
    );
  }

  Future<void> deleteUser({required String password}) async {
    await reauthenticateUser(password: password);
    await _dbRepo.deleteRecords(uid: _authService.getUser()!.uid);
    await _authService.deleteCurrentUser();
  }
}