import 'package:ap_resources_app/view/register_screen.dart';

import '../data/models/user.dart';
import 'package:ap_resources_app/di/service_locator.dart';
import 'package:ap_resources_app/data/repository/auth_repository.dart';
import 'package:flutter/material.dart';

class SignInScreen extends StatelessWidget {
  SignInScreen({super.key});

  final AuthRepository _auth = getIt<AuthRepository>();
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
              ElevatedButton(
                onPressed: () async {
                  FocusManager.instance.primaryFocus?.unfocus(); 
                  final result = await _auth.signIn(
                    email: _emailController.text,
                    password: _passwordController.text,
                  ).then<User?>((user) => user, onError: (Object error) => null);
                  if (!context.mounted) return;
                  if (result == null) {
                    final msg = "Failed to sign in";
                    final notification = SnackBar(content: Text(msg));
                    ScaffoldMessenger.of(context).showSnackBar(notification);
                  } else {
                    final msg = "Signed in! UID: ${result.uid}";
                    final notification = SnackBar(content: Text(msg));
                    ScaffoldMessenger.of(context).showSnackBar(notification);
                    // Navigator.of(context).push(
                    //   MaterialPageRoute(builder: (context) => const HomeScreen())
                    // );
                  }
                },
                child: Text("Sign In")
              ),
              const Divider(height: 40),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RegisterScreen()),
                ),
                child: const Text("Don't have an account? Register Now!"),
              ),
                  // ElevatedButton(
                  //   onPressed: () async {
                  //     FocusManager.instance.primaryFocus?.unfocus(); 
                  //     final result = await _auth.register(
                  //       email: _emailController.text,
                  //       password: _passwordController.text,
                  //     ).then<User?>((user) => user, onError: (Object error) => null);
                  //     if (!context.mounted) return;
                  //     if (result == null) {
                  //       final msg = "Failed to create user";
                  //       final notification = SnackBar(content: Text(msg));
                  //       ScaffoldMessenger.of(context).showSnackBar(notification);
                  //     } else {
                  //       final msg = "Created User! UID: ${result.uid}";
                  //       final notification = SnackBar(content: Text(msg));
                  //       ScaffoldMessenger.of(context).showSnackBar(notification);
                  //     }
                  //   },
                  //   child: Text("Create User")
                  // )
            ],
          ),
        )
      )
    );
  }
}