import 'package:ap_resources_app/data/repository/auth_repository.dart';
import 'package:ap_resources_app/view/home_screen.dart';
import 'package:ap_resources_app/view/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'di/service_locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  setupLocator();
  runApp(
    ChangeNotifierProvider(
      create: (_) => getIt<AuthRepository>(),
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: .fromSeed(seedColor: Colors.deepPurple),
        ),
        home: RootGate()
      )
    ),
  );
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepo = context.watch<AuthRepository>();
    // Automatic redirection based on auth state
    if (authRepo.user == null) {
      return SignInScreen();
    }
    return HomeScreen();
  }
}