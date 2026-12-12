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
  getIt.registerLazySingleton(() => FirestoreService(FirebaseFirestore.instance));
  getIt.registerLazySingleton(() => AuthService(FirebaseAuth.instance));

  getIt.registerLazySingleton(() => RecordRepository(getIt<FirestoreService>()));
  getIt.registerLazySingleton(() => AuthRepository(getIt<AuthService>(), getIt<RecordRepository>()));
  getIt.registerLazySingleton(() => StudentRepository(getIt<AuthRepository>(), getIt<FirestoreService>()));
  getIt.registerFactory(() => StudentProvider(getIt<AuthRepository>(), getIt<StudentRepository>()));
  getIt.registerLazySingleton(() => SettingsHelper());
  getIt.registerLazySingleton(() => SettingsRepository(getIt<SettingsHelper>()));
  getIt.registerFactory(() => SettingsProvider(getIt<SettingsRepository>(), getIt<AuthRepository>()));
} 