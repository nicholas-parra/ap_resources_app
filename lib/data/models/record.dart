import 'package:cloud_firestore/cloud_firestore.dart' show FieldValue;

class Record {
  const Record({
    required this.id,
    required this.message,
    required this.createdAt
  });

  factory fromMap(Map<String, dynamic> map) {
    final String id = map['id'];
    final String message = map['message'];
    final FieldValue createdAt = map['createdAt'];
    return Record(id: id, message: message, createdAt: createdAt);
  }

  final String id;
  final String message;
  final FieldValue createdAt;
}