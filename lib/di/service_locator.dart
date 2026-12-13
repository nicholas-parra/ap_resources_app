import 'package:ap_resources_app/data/repository/account_repository.dart';
import 'package:ap_resources_app/data/repository/student_repository.dart';
import 'package:ap_resources_app/data/service/auth_service.dart';
import 'package:ap_resources_app/data/service/settings_helper.dart';
import 'package:ap_resources_app/providers/settings_provider.dart';
import 'package:ap_resources_app/data/service/firestore_service.dart';
import 'package:ap_resources_app/providers/student_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/repository/auth_repository.dart';
import '../data/repository/record_repository.dart';
import '../data/repository/settings_repository.dart';
import 'package:get_it/get_it.dart'; 

final getIt = GetIt.instance;
void setupLocator() { 
  // Services
  getIt.registerLazySingleton(() => FirestoreService(FirebaseFirestore.instance));
  final firestoreService = getIt<FirestoreService>(); 
  getIt.registerLazySingleton(() => AuthService(FirebaseAuth.instance));
  final authService = getIt<AuthService>();
  getIt.registerLazySingleton(() => SettingsHelper());
  final settingsService = getIt<SettingsHelper>();

  // Repositories
  getIt.registerLazySingleton(() => RecordRepository(firestoreService));
  final recordRepo = getIt<RecordRepository>();
  getIt.registerLazySingleton(() => AuthRepository(authService));
  final authRepo = getIt<AuthRepository>();
  getIt.registerLazySingleton(() => StudentRepository(authRepo, firestoreService));
  final studentRepo = getIt<StudentRepository>();
  getIt.registerLazySingleton(() => SettingsRepository(settingsService));
  final settingsRepo = getIt<SettingsRepository>();
  
  getIt.registerLazySingleton(() => AccountRepository(authRepo, studentRepo, recordRepo, settingsRepo));
  final accountRepo = getIt<AccountRepository>(); 

  // Providers
  getIt.registerFactory(() => StudentProvider(authRepo, accountRepo, studentRepo));
  getIt.registerFactory(() => SettingsProvider(settingsRepo, authRepo));
} 