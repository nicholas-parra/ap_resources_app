import '../service/record_helper.dart';
import '../models/record.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RecordRepository {
  final _dbService = RecordHelper();

  Future<Record> addRecord({
    required String uid, required String msg
  }) async {
    final timestamp = FieldValue.serverTimestamp();
    final record = {
      'message': msg,
      'createdAt': timestamp,
    };
    final recordId = await _dbService.addRecord(uid, record);
    return Record(id: recordId, message: msg, createdAt: null);
  }

  Future<List<Record>> retrieveRecords({required String uid}) async {
    final docs = await _dbService.retrieveRecords(uid);

    List<Record> records = [];
    for (final doc in docs) { 
      Map<String, dynamic> data = doc.data();
      data['id'] = doc.id;
      records.add(Record.fromMap(data)); 
    }
    return records;
  }

  Future<void> updateRecord({
    required String uid, required String msgId, required String newMsg
  }) async {
    await _dbService.updateRecord(uid, msgId, newMsg);
  }

  Future<void> deleteRecords({required String uid}) async {
    await _dbService.deleteRecords(uid);
  }

  Future<void> deleteRecord({
    required String uid, required String msgId
  }) async {
    await _dbService.deleteRecord(uid, msgId);
  }
}