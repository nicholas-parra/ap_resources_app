import 'package:ap_resources_app/di/service_locator.dart';
import 'package:ap_resources_app/features/login/view/home_screen.dart';
import 'package:ap_resources_app/features/login/data/repository/auth_repository.dart';
import 'package:flutter/material.dart';

class SignInScreen extends StatelessWidget {
  new({super.key});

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
              Row(
                mainAxisAlignment: .center,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      FocusManager.instance.primaryFocus?.unfocus(); 
                      final result = await _auth.signInWithEmail(_emailController.text, _passwordController.text);
                      if (result == null) {
                        final msg = "Failed to sign in";
                        final notification = SnackBar(content: Text(msg));
                        ScaffoldMessenger.of(context).showSnackBar(notification);
                      } else {
                        final msg = "Signed in! UID: ${result.uid}";
                        final notification = SnackBar(content: Text(msg));
                        ScaffoldMessenger.of(context).showSnackBar(notification);
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => HomeScreen())
                        );
                      }
                    },
                    child: Text("Sign In")
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      FocusManager.instance.primaryFocus?.unfocus(); 
                      final result = await _auth.createUserWithEmail(_emailController.text, _passwordController.text);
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