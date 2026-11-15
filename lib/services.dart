import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Services {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  static final Services _instance = Services._internal();
  factory Services() { return _instance; }
  Services._internal();

  void addRecord(String msg) async {
    final user = _auth.currentUser!;

    await _db.collection('demoRecords')
      .add({
        'ownerUid': user.uid,
        'message': msg,
        'createdAt': FieldValue.serverTimestamp(),
      });
  }

  Future<List<Map<String, dynamic>>> retrieveRecords() async {
    final user = _auth.currentUser!;

    final snapshot = await _db.collection('demoRecords')
      .where('ownerUid', isEqualTo: user.uid)
      .get();

    List<Map<String, dynamic>> records = [];
    for (final doc in snapshot.docs) { 
      dynamic data = doc.data();
      data['id'] = doc.id;
      records.add(data); 
    }
    return records;
  }

  void updateRecord(String id, String newMsg) async {
    await _db.collection('demoRecords')
      .doc(id)
      .update({
        "message": newMsg
      });
  }

  Future<void> deleteRecords() async {
    final user = _auth.currentUser!;

    final snapshots = await _db.collection('demoRecords')
      .where('ownerUid', isEqualTo: user.uid)
      .get();

    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> deleteRecord(String msgId) async {
    final user = _auth.currentUser!;

    final snapshots = await _db.collection('demoRecords')
      .where('ownerUid', isEqualTo: user.uid)
      .get();

    for (var doc in snapshots.docs) {
      if (doc.id == msgId) {
        await doc.reference.delete();
        return;
      }
    }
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

  Future<void> logOut() async {
    await _auth.signOut(); 
  }

  Future<bool> deleteUser(String password) async {
    final user = _auth.currentUser!;
    AuthCredential credentials = EmailAuthProvider.credential(
      email: user.email!, // collected from auth service
      password: password, // collected from user input
    );
    try {
      await user.reauthenticateWithCredential(credentials);
      await deleteRecords();
      await user.delete();
      return true;
    } on FirebaseAuthException catch (e) {
      log('Auth error: ${e.code} - ${e.message}');
      return false;
    }
    
  }
}