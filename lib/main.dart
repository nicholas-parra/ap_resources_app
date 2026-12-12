import 'package:ap_resources_app/providers/student_provider.dart';
import 'package:ap_resources_app/providers/settings_provider.dart';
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
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  setupLocator();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => getIt<StudentProvider>()),
        ChangeNotifierProvider(create: (_) => getIt<SettingsProvider>()),
      ],
      // Rebuilds the app when the user saves new appearance settings
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) => MaterialApp(
          title: 'Flutter Demo',
          theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
          darkTheme: ThemeData(
            colorScheme: .fromSeed(
              seedColor: Colors.deepPurple,
              brightness: .dark,
            ),
          ),
          themeMode: settings.themeMode,
          // Apply the chosen text size on top of the phone's own text size
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            final systemScale = mediaQuery.textScaler.scale(1);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(systemScale * settings.textScale),
              ),
              child: child!,
            );
          },
          home: AuthGate(),
        ),
      ),
    ),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StudentProvider>(
      builder: (context, provider, snapshot) {
        if (provider.isInitializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (!provider.isSignedIn) {
          return SignInScreen();
        }
        return HomeScreen();
      },
    );
  }
}
