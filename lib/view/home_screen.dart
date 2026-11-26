import 'package:ap_resources_app/di/service_locator.dart';
import 'package:ap_resources_app/features/login/data/repository/auth_repository.dart';
import 'package:ap_resources_app/features/login/data/repository/record_repository.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthRepository _auth = getIt<AuthRepository>();
  final RecordRepository _db = getIt<RecordRepository>();
  final _messageController = TextEditingController();
  final _editController = TextEditingController();
  final _passwordController = TextEditingController();
  String editId = '';
  bool isEditing = false;
  List<Map<String, dynamic>> records = [];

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
                      await _auth.logOut();
                      Navigator.pop(context);
                    },
                    child: Text("Log Out")
                  ),
                  ElevatedButton(
                    onPressed: isEditing ? null : () async {
                      FocusManager.instance.primaryFocus?.unfocus(); 
                      final password = await _promptForPassword(context);
                      if (password == null) return;
                      final result = await _auth.deleteUser(password: password);
                      if (result) {
                        String msg = "User Deleted";
                        final notification = SnackBar(content: Text(msg));
                        ScaffoldMessenger.of(context).showSnackBar(notification);
                        Navigator.pop(context);
                      } else {
                        String msg = "Deletion Failure";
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
                onPressed: isEditing ? null : () async {
                  FocusManager.instance.primaryFocus?.unfocus(); 
                  await _db.addRecord(
                    uid: _auth.currentUser.uid, msg: _messageController.text
                  );
                  String msg = "Added record to database";
                  final notification = SnackBar(content: Text(msg));
                  ScaffoldMessenger.of(context).showSnackBar(notification);
                  final newRecords = await _db.retrieveRecords();
                  setState(() {
                    records = newRecords;
                  });
                },
                child: Text("Add Record")
              ),
              ElevatedButton(
                onPressed: isEditing ? null : () async {
                  String msg = "Retrieving records from database";
                  final notification = SnackBar(content: Text(msg));
                  ScaffoldMessenger.of(context).showSnackBar(notification);
                  final newRecords = await _db.retrieveRecords();
                  setState(() {
                    records = newRecords;
                  });
                },
                child: Text("Load Records")
              ),
              ElevatedButton(
                onPressed: isEditing || records.isEmpty ? null : () async {
                  String msg = "Deleting records from database";
                  final notification = SnackBar(content: Text(msg));
                  ScaffoldMessenger.of(context).showSnackBar(notification);
                  await _db.deleteRecords();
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
                    onPressed: () async {
                      String msg = "Updating records in database";
                      final notification = SnackBar(content: Text(msg));
                      ScaffoldMessenger.of(context).showSnackBar(notification);
                      _db.updateRecord(editId, _editController.text);
                      final newRecords = await _db.retrieveRecords();
                      setState(() {
                        records = newRecords;
                      });
                    },
                    child: Text("Update")
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      String msg = "Deleting record";
                      final notification = SnackBar(content: Text(msg));
                      ScaffoldMessenger.of(context).showSnackBar(notification);
                      await _db.deleteRecord(editId);
                      final newRecords = await _db.retrieveRecords();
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
              Expanded(child:
                records.isEmpty ? Text("No records loaded to display")
                : ListView.builder(
                  itemCount: records.length,
                  itemBuilder: (BuildContext context, int index) {
                    final record = records[index];
                    if (!isEditing) {
                      return Card(child:
                        Text('UID ${record["ownerUid"]}\nMessage: ${record["message"]}')
                      );
                    } else {
                      return Row(children: [
                        Expanded(child:
                        Card(child:
                          Text(
                            'UID ${record["ownerUid"]}\nMessage: ${record["message"]}',
                            )
                        ),
                        ),
                        ElevatedButton(
                          onPressed: () => setState(() => editId = record['id']),
                          child: Row(
                            spacing: 20,
                            children: [
                              Icon(editId != record['id'] 
                                ? Icons.edit_off
                                : Icons.edit
                              ),
                              Icon(editId != record['id'] 
                                ? Icons.remove_circle_outline_outlined
                                : Icons.remove_circle
                              )
                            ]
                          )
                        ),
                      ]);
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