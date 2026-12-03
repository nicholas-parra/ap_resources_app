import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

class Record {
  const Record({
    required this.id,
    required this.message,
    required this.createdAt
  });

  factory Record.fromMap(Map<String, dynamic> map) {
    final String id = map['id'];
    final String message = map['message'];
    final Timestamp? createdAt = map['createdAt'];
    return Record(id: id, message: message, createdAt: createdAt);
  }

  final String id;
  final String message;
  final Timestamp? createdAt;
}