import 'package:ap_resources_app/providers/student_provider.dart';
import 'package:provider/provider.dart';

import '../data/models/record.dart';
import 'package:ap_resources_app/di/service_locator.dart';
import 'package:ap_resources_app/data/repository/record_repository.dart';
import 'package:flutter/material.dart';

class RecordsDemoScreen extends StatefulWidget {
  const RecordsDemoScreen({super.key});

  @override
  State<RecordsDemoScreen> createState() => _RecordsDemoScreenState();
}

class _RecordsDemoScreenState extends State<RecordsDemoScreen> {
  final RecordRepository _db = getIt<RecordRepository>();
  final _messageController = TextEditingController();
  final _editController = TextEditingController();
  final _passwordController = TextEditingController();
  String editId = '';
  bool isEditing = false;
  List<Record> records = [];

  Future<String?> _promptForPassword(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Enter your password'),
          content: TextField(
            controller: _passwordController,
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.pop(context, _passwordController.text);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final student = studentProvider.student;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Flutter Demo Records Page"),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.05,
          vertical: MediaQuery.of(context).size.width * 0.05,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: .center,
            children: [
              Row(
                mainAxisAlignment: .center,
                children: [
                  ElevatedButton(
                    onPressed: isEditing ? null : () async {
                      FocusManager.instance.primaryFocus?.unfocus();
                      String msg = "Logging out";
                      final notification = SnackBar(content: Text(msg));
                      ScaffoldMessenger.of(context).showSnackBar(notification);
                      await studentProvider.logOut();
                      if (!context.mounted) return;
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: Text("Log Out")
                  ),
                  ElevatedButton(
                    onPressed: isEditing ? null : () async {
                      FocusManager.instance.primaryFocus?.unfocus();
                      final password = await _promptForPassword(context);
                      if (password == null) return;
                      final result = await studentProvider.deleteUser(password: password);
                      if (!context.mounted) return;
                      if (result) {
                        String msg = "User Deleted";
                        final notification = SnackBar(content: Text(msg));
                        ScaffoldMessenger.of(context).showSnackBar(notification);
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      } else {
                        String msg = "Deletion Failure: ${studentProvider.errorMessage}";
                        final notification = SnackBar(content: Text(msg));
                        ScaffoldMessenger.of(context).showSnackBar(notification);
                      }
                    },
                    child: Text("Delete User")
                  )
                ]
              ),
              TextField(
                controller: _messageController,
                onTapOutside: (e) => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Message',
                )
              ),
              ElevatedButton(
                onPressed: student == null || isEditing ? null : () async {
                  FocusManager.instance.primaryFocus?.unfocus();
                  await _db.addRecord(
                    uid: student.uid, msg: _messageController.text
                  );
                  String msg = "Added record to database";
                  final notification = SnackBar(content: Text(msg));
                  ScaffoldMessenger.of(context).showSnackBar(notification);
                  final newRecords = await _db.retrieveRecords(uid: student.uid);
                  setState(() {
                    records = newRecords;
                  });
                },
                child: Text("Add Record")
              ),
              ElevatedButton(
                onPressed: student == null || isEditing ? null : () async {
                  String msg = "Retrieving records from database";
                  final notification = SnackBar(content: Text(msg));
                  ScaffoldMessenger.of(context).showSnackBar(notification);
                  final newRecords = await _db.retrieveRecords(uid: student.uid);
                  setState(() {
                    records = newRecords;
                  });
                },
                child: Text("Load Records")
              ),
              ElevatedButton(
                onPressed: student == null || isEditing || records.isEmpty ? null : () async {
                  String msg = "Deleting records from database";
                  final notification = SnackBar(content: Text(msg));
                  ScaffoldMessenger.of(context).showSnackBar(notification);
                  await _db.deleteRecords(uid: student.uid);
                  setState(() {
                    records = [];
                  });
                },
                child: Text("Delete Records")
              ),
              ElevatedButton(
                onPressed: records.isEmpty ? null : () => setState(() => isEditing = true),
                child: Text("Edit Records")
              ),
              if (isEditing) TextField(
                controller: _editController,
                onTapOutside: (e) => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'New Message',
                )
              ),
              if (isEditing) Row(
                mainAxisAlignment: .center,
                children: [
                  ElevatedButton(
                    onPressed: student == null ? null : () async {
                      String msg = "Updating records in database";
                      final notification = SnackBar(content: Text(msg));
                      ScaffoldMessenger.of(context).showSnackBar(notification);
                      await _db.updateRecord(uid: student.uid, msgId: editId, newMsg: _editController.text);
                      final newRecords = await _db.retrieveRecords(uid: student.uid);
                      setState(() {
                        records = newRecords;
                      });
                    },
                    child: Text("Update")
                  ),
                  ElevatedButton(
                    onPressed: student == null ? null : () async {
                      String msg = "Deleting record";
                      final notification = SnackBar(content: Text(msg));
                      ScaffoldMessenger.of(context).showSnackBar(notification);
                      await _db.deleteRecord(uid: student.uid, msgId: editId);
                      final newRecords = await _db.retrieveRecords(uid: student.uid);
                      setState(() {
                        records = newRecords;
                        isEditing = false;
                        editId = '';
                      });
                    },
                    child: Text("Delete")
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() {isEditing = false; editId = '';}),
                    child: Text("Cancel")
                  ),
                ]
              ),
              SizedBox(height:20),
              Text("Records",
                style: TextStyle(fontWeight: .bold, fontSize: 24)
              ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (student == null) {
                      return Text("");
                    // } else if (RecordProvider.isLoading) {
                    //   return CircularProgressIndicator();
                    } else if (records.isEmpty) {
                      return Text("No records to display");
                    } else {
                      return ListView.builder(
                        itemCount: records.length,
                        itemBuilder: (BuildContext context, int index) {
                          final record = records[index];
                          if (!isEditing) {
                            return Card(child:
                              Text('UID ${student.uid}\nMessage: ${record.message}')
                            );
                          } else {
                            return Row(children: [
                              Expanded(child:
                              Card(child:
                                Text(
                                  'UID ${student.uid}\nMessage: ${record.message}',
                                  )
                              ),
                              ),
                              ElevatedButton(
                                onPressed: () => setState(() => editId = record.id),
                                child: Row(
                                  spacing: 20,
                                  children: [
                                    Icon(editId != record.id
                                      ? Icons.edit_off
                                      : Icons.edit
                                    ),
                                    Icon(editId != record.id
                                      ? Icons.remove_circle_outline_outlined
                                      : Icons.remove_circle
                                    )
                                  ]
                                )
                              ),
                            ]);
                          }
                        }
                      );
                    }
                  }
                )
              )
            ],
          ),
        )
      )
    );
  }
}