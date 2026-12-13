import 'auth_repository.dart';
import 'student_repository.dart';
import 'record_repository.dart';
import 'settings_repository.dart';

class AccountRepository {
  AccountRepository(
    this._authRepo,
    this._studentRepo,
    this._recordRepo,
    this._settingsRepo,
  );

  final AuthRepository _authRepo;
  final StudentRepository _studentRepo;
  final RecordRepository _recordRepo;
  final SettingsRepository _settingsRepo;

  // TODO: move registration operations into this class

  Future<void> deleteAccount({
    required String password,
  }) async {
    final uid = _authRepo.currentUid;

    if (uid == null) {
      throw StateError('No signed-in user.');
    }

    await _authRepo.reauthenticateUser(
      password: password,
    );

    if (_authRepo.currentUid != uid) {
      throw StateError(
        'The authenticated account has changed.',
      );
    }

    await _deleteAccountData(uid);

    // Deleting the authentication account *last*
    await _authRepo.deleteCurrentAccount(uid: uid);
  }

  Future<void> _deleteAccountData(String uid) async {
    await Future.wait<void>([
      _recordRepo.deleteRecords(uid: uid),
      _settingsRepo.deleteSettings(uid: uid)
    ]);

    // Make sure the other deletions occur before deleting student document, just in case
    await _studentRepo.deleteStudent(uid: uid);
  }
}