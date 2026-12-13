import 'package:ap_resources_app/data/service/firestore_service.dart';
// import 'package:ap_resources_app/data/service/student_service.dart';
import 'package:rxdart/rxdart.dart';

import '../models/student.dart';
import 'auth_repository.dart';

class StudentRepository {
  StudentRepository(this._authRepo, this._firestoreService);

  final AuthRepository _authRepo;
  final FirestoreService _firestoreService;
  static const _collectionPath = "students";

  String _requireUid() {
    final uid = _authRepo.currentUid;

    if (uid == null) {
      throw StateError('No signed-in user.');
    }

    return uid;
  }

  Stream<Student?> get studentChanges {
    return _authRepo.uidChanges.switchMap<Student?>((uid) {
      if (uid == null) {
        return Stream<Student?>.value(null);
      }

      return _firestoreService.watchDocument(collectionPath: _collectionPath, id: uid).map(
        (snapshot) {
          final data = snapshot.data();
          if (data == null) return null;

          return Student.fromMap(uid, data);
        }
      ).startWith(null);
    });
  }

  Future<Student?> retrieveStudent() async {
    final uid = _requireUid();
    final snapshot = await _firestoreService.getDocument(collectionPath: _collectionPath, id: uid);
    final data = snapshot.data();

    if (data == null) return null;

    return Student.fromMap(uid, data);
  }

  Future<void> updateProfile({
    String? username,
    String? firstName,
    String? lastName,
    int? age,
    String? bio,
  }) async {
    final uid = _requireUid();

    final data = {
      'username': ?username,
      'firstName': ?firstName,
      'lastName': ?lastName,
      'age': ?age,
      'bio': ?bio,
    };

    if (data.isEmpty) return;

    await _firestoreService.updateDocument(
      collectionPath: _collectionPath, 
      id: uid,
      data: data
    );
  }

  Future<void> registerStudent({
    required String username,
    required String email,
    required String password,
  }) async {
    final uid = await _authRepo.register(
      username: username,
      email: email,
      password: password,
    );

    final student = Student(
      uid: uid,
      email: email,
      username: username,
    );

    await _firestoreService.setDocument(
      collectionPath: _collectionPath, 
      id: uid, 
      data: student.toMap()
    );
  }

  Future<void> deleteStudent({
    required String uid,
  }) async {
    await _firestoreService.deleteDocument(
      collectionPath: 'students',
      id: uid,
      recursive: true
    );
  }
}