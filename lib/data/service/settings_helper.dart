import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsHelper {
  final _db = FirebaseFirestore.instance;

  // One settings document per user: userSettings/{uid}
  Future<Map<String, dynamic>?> getSettings(String uid) async {
    final snapshot = await _db.collection('userSettings')
      .doc(uid)
      .get();

    return snapshot.data();
  }

  Future<void> saveSettings(String uid, Map<String, dynamic> settings) async {
    await _db.collection('userSettings')
      .doc(uid)
      .set(settings, SetOptions(merge: true));
  }

  Future<void> deleteSettings(String uid) async {
    await _db.collection('userSettings')
      .doc(uid)
      .delete();
  }
}
