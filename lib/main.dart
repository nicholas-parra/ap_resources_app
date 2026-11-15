import 'package:flutter/material.dart';
// Import Firebase Core 
import 'package:firebase_core/firebase_core.dart'; 
// Import the generated Firebase options file 
import 'firebase_options.dart'; 
// Your other imports for app pages/widgets 
import 'services.dart';

void main() async { 
  WidgetsFlutterBinding.ensureInitialized(); 
  // Initialize Firebase 
  await Firebase.initializeApp( 
    options: DefaultFirebaseOptions.currentPlatform, 
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: HomePage()
    );
  }
}

class HomePage extends StatelessWidget {
  new({super.key});

  final services = Services();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Flutter Demo Home Page"),
      ),
      body: Padding(
        padding: .all(10),
        child: Center(
          child: Column(
            spacing: 10,
            mainAxisAlignment: .center,
            children: [
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Email',
                )
              ),
              TextField(
                controller: _passwordController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Password',
                )
              ),
              Row(
                mainAxisAlignment: .center,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      FocusManager.instance.primaryFocus?.unfocus(); 
                      final result = await services.signInWithEmail(_emailController.text, _passwordController.text);
                      if (result == null) {
                        final msg = "Failed to sign in";
                        final notification = SnackBar(content: Text(msg));
                        ScaffoldMessenger.of(context).showSnackBar(notification);
                      } else {
                        final msg = "Signed in! UID: ${result.uid}";
                        final notification = SnackBar(content: Text(msg));
                        ScaffoldMessenger.of(context).showSnackBar(notification);
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => RecordsScreen())
                        );
                      }
                    },
                    child: Text("Sign In")
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      FocusManager.instance.primaryFocus?.unfocus(); 
                      final result = await services.createUserWithEmail(_emailController.text, _passwordController.text);
                      if (result == null) {
                        final msg = "Failed to create user";
                        final notification = SnackBar(content: Text(msg));
                        ScaffoldMessenger.of(context).showSnackBar(notification);
                      } else {
                        final msg = "Created User! UID: ${result.uid}";
                        final notification = SnackBar(content: Text(msg));
                        ScaffoldMessenger.of(context).showSnackBar(notification);
                      }
                    },
                    child: Text("Create User")
                  )
                ]
              )
            ],
          ),
        )
      )
    );
  }
}

class RecordsScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final services = Services();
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
                      await services.logOut();
                      Navigator.pop(context);
                    },
                    child: Text("Log Out")
                  ),
                  ElevatedButton(
                    onPressed: isEditing ? null : () async {
                      FocusManager.instance.primaryFocus?.unfocus(); 
                      final password = await _promptForPassword(context);
                      if (password == null) return;
                      final result = await services.deleteUser(password);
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
                  services.addRecord(_messageController.text);
                  String msg = "Added record to database";
                  final notification = SnackBar(content: Text(msg));
                  ScaffoldMessenger.of(context).showSnackBar(notification);
                  final newRecords = await services.retrieveRecords();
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
                  final newRecords = await services.retrieveRecords();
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
                  await services.deleteRecords();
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
                      services.updateRecord(editId, _editController.text);
                      final newRecords = await services.retrieveRecords();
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
                      await services.deleteRecord(editId);
                      final newRecords = await services.retrieveRecords();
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