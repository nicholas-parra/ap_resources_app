import 'package:ap_resources_app/data/models/user.dart';
import 'package:ap_resources_app/data/repository/auth_repository.dart';
import 'package:ap_resources_app/di/service_locator.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthRepository _auth = getIt<AuthRepository>();
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: "Username"),
              ),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: "Password"),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    FocusManager.instance.primaryFocus?.unfocus(); 
                    final result = await _auth.register(
                      username: _usernameController.text,
                      email: _emailController.text,
                      password: _passwordController.text,
                    ).then<User?>((user) => user, onError: (Object error) => null);
                    if (!context.mounted) return;
                    if (result == null) {
                      final msg = "Failed to create user: $result";
                      final notification = SnackBar(content: Text(msg));
                      ScaffoldMessenger.of(context).showSnackBar(notification);
                    } else {
                      final msg = "Created User! UID: ${result.uid}";
                      final notification = SnackBar(content: Text(msg));
                      ScaffoldMessenger.of(context).showSnackBar(notification);
                      Navigator.of(context).pop();
                    }
                  }
                },
                child: Text("Create User")
              )
              // ElevatedButton(
              //   onPressed: () async {
              //     try {
              //       await AuthRepository().signInWithGoogle();
              //     } catch (e) {
              //       ScaffoldMessenger.of(context)
              //           .showSnackBar(SnackBar(content: Text(e.toString())));
              //     }
              //   },
              //   child: const Text("Create account with Google")
              // ),
            ],
          ),
        ),
      )
    );
  }
}
