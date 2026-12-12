import 'package:ap_resources_app/data/service/firestore_service.dart';
import '../models/record.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RecordRepository {
  RecordRepository(this._dbService);

  final FirestoreService _dbService;

  String _collectionPath(String uid) =>
    'demoRecords/$uid/records';


  Future<Record> addRecord({
    required String uid, required String msg
  }) async {
    final timestamp = FieldValue.serverTimestamp();
    final record = {
      'message': msg,
      'createdAt': timestamp,
    };
    final recordId = await _dbService.addDocument(
      collectionPath: _collectionPath(uid), data: record
    );
    return Record(id: recordId, message: msg, createdAt: null);
  }

  Future<List<Record>> retrieveRecords({ required String uid }) async {
    final docs = await _dbService.getDocuments(
      collectionPath: _collectionPath(uid)
    );

    return docs.map((doc) {
      return Record.fromMap({
        ...doc.data(), 
        "id": doc.id
      });
    }).toList();
  }

  Future<void> updateRecord({
    required String uid, required String msgId, required String newMsg
  }) async {
    await _dbService.updateDocument(
      collectionPath: _collectionPath(uid), 
      id: msgId, 
      data: {"message": newMsg}
    );
  }

  Future<void> deleteRecords({required String uid}) async {
    // await _dbService.deleteDocuments(collectionPath: _collectionPath(uid));
    await _dbService.deleteDocument(
      collectionPath: 'demoRecords',
      id: uid,
      recursive: true,
    );
  }

  Future<void> deleteRecord({
    required String uid, required String msgId
  }) async {
    await _dbService.deleteDocument(collectionPath: _collectionPath(uid), id: msgId);
  }
}