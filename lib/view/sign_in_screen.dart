import 'package:ap_resources_app/providers/user_provider.dart';
import 'package:ap_resources_app/view/sign_up_screen.dart';
import 'package:provider/provider.dart';

import 'package:flutter/material.dart';

class SignInScreen extends StatelessWidget {
  SignInScreen({super.key});

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final userProvider = context.read<UserProvider>();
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
                  final result = await userProvider.signIn(
                    email: _emailController.text,
                    password: _passwordController.text,
                  );
                  if (!context.mounted) return;
                  if (result) {
                    final msg = "Signed in! UID: ${userProvider.user!.uid}";
                    final notification = SnackBar(content: Text(msg));
                    ScaffoldMessenger.of(context).showSnackBar(notification);
                  } else {
                    final msg = 'Failed to sign in: ${userProvider.errorMessage}';
                    final notification = SnackBar(content: Text(msg));
                    ScaffoldMessenger.of(context).showSnackBar(notification);
                  }
                },
                child: Text("Sign In")
              ),
              const Divider(height: 40),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SignUpScreen()),
                ),
                child: const Text("Don't have an account? Register Now!"),
              ),
            ]
          ),
        )
      )
    );
  }
}