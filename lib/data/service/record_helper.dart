import 'package:cloud_firestore/cloud_firestore.dart';

class RecordHelper {
  final _db = FirebaseFirestore.instance;

  Future<String> addRecord(String uid, Map<String, dynamic> record) async {
    final ref = await _db.collection('demoRecords')
      .doc(uid)
      .collection('records')
      .add(record);
    return ref.id;
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> retrieveRecords(String uid) async {
    final snapshot = await _db.collection('demoRecords')
      .doc(uid)
      .collection('records')
      .get();

    return snapshot.docs;
  }

  Future<void> updateRecord(String uid, String id, String newMsg) async {
    await _db.collection('demoRecords')
      .doc(uid)
      .collection('records')
      .doc(id)
      .update({
        "message": newMsg
      });
  }

  Future<void> deleteRecords(String uid) async {
    final snapshots = await _db.collection('demoRecords')
      .doc(uid)
      .collection('records')
      .get();

    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> deleteRecord(String uid, String msgId) async {
    await _db.collection('demoRecords')
      .doc(uid)
      .collection('records')
      .doc(msgId)
      .delete();
  }
}