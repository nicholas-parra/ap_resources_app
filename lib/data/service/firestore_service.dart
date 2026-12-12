import 'package:cloud_firestore/cloud_firestore.dart';

// Single service for CRUD operations, LISTEN, QUERY
class FirestoreService {
  FirestoreService(this._db);

  final FirebaseFirestore _db;

  String _documentPath(String collectionPath, String id) =>
    '$collectionPath/$id';

  // CREATE (auto-generated ID)
  Future<String> addDocument({
    required String collectionPath,
    required Map<String, dynamic> data,
  }) async {
    final ref = await _db.collection(collectionPath).add(data);
    return ref.id;
  }

  // CREATE / REPLACE (specified ID)
  Future<void> setDocument({
    required String collectionPath,
    required String id,
    required Map<String, dynamic> data,
    bool merge = false,
  }) async {
    final documentPath = _documentPath(collectionPath, id);
    await _db.doc(documentPath).set(
      data,
      SetOptions(merge: merge),
    );
  }

  // READ (single document)
  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument({
    required String collectionPath,
    required String id
  }) {
    final documentPath = _documentPath(collectionPath, id);
    return _db.doc(documentPath).get();
  }

  // READ (multiple documents)
  // EXAMPLES:

  // Get 10 most recent documents from demoRecords/{uid}/records
  // await _dbService.retrieveDocuments(
  //   colletionPath: 'demoRecords/$uid/records',
  //   queryBuilder: (query) => query
  //       .orderBy('createdAt', descending: true)
  //       .limit(10),
  // );

  // Get *video* resources from courses/{courseId}/units/{unitId}/resources
  // await _dbService.retrieveDocuments(
  //   'courses/$courseId/units/$unitId/resources',
  //   queryBuilder: (query) => query
  //       .where('type', isEqualTo: 'video')
  //       .orderBy('createdAt', descending: true),
  // );
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getDocuments({ 
    required String collectionPath,
    Query<Map<String, dynamic>> Function(
      Query<Map<String, dynamic>>
    )? queryBuilder
  }) async {
    Query<Map<String, dynamic>> query = _db.collection(collectionPath);

    if (queryBuilder != null) {
      query = queryBuilder(query);
    }
    
    final snapshot = await query.get();
    return snapshot.docs;
  }

  // UPDATE
  Future<void> updateDocument({
    required String collectionPath,
    required String id,
    required Map<String, dynamic> data,
  }) {
    final documentPath = _documentPath(collectionPath, id);
    return _db.doc(documentPath).update(data);
  }

  // DELETE (single)
  Future<void> deleteDocument({ 
    required String collectionPath, 
    required String id 
  }) {
    final documentPath = _documentPath(collectionPath, id);
    return _db.doc(documentPath).delete();
  }

  // DELETE (multiple)
  Future<void> deleteDocuments({ required String collectionPath }) async {
    final snapshot = await _db.collection(collectionPath).get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  // LISTEN (real-time updates)
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchDocument({
    required String collectionPath,
    required String id
  }) {
    final documentPath = _documentPath(collectionPath, id);
    return _db.doc(documentPath).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchCollection({
    required String collectionPath,
  }) {
    return _db.collection(collectionPath).snapshots();
  }

  // QUERY
  CollectionReference<Map<String, dynamic>> collection({
    required String collectionPath,
  }) {
    return _db.collection(collectionPath);
  }
}