import 'package:ap_resources_app/data/service/auth_helper.dart';
import 'package:ap_resources_app/data/service/settings_helper.dart';
import 'package:ap_resources_app/providers/settings_provider.dart';
import 'package:ap_resources_app/data/service/firestore_service.dart';
import 'package:ap_resources_app/providers/user_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/repository/auth_repository.dart';
import '../data/repository/record_repository.dart';
import '../data/repository/settings_repository.dart';
import 'package:get_it/get_it.dart'; 

final getIt = GetIt.instance;
void setupLocator() { 
  getIt.registerLazySingleton(() => FirestoreService(FirebaseFirestore.instance));
  getIt.registerLazySingleton(() => AuthHelper());
  getIt.registerLazySingleton(() => RecordRepository(getIt<FirestoreService>()));
  getIt.registerLazySingleton(() => AuthRepository(getIt<AuthHelper>(), getIt<RecordRepository>())); 
  getIt.registerFactory(() => UserProvider(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => SettingsHelper());
  getIt.registerLazySingleton(() => SettingsRepository(getIt<SettingsHelper>()));
  getIt.registerFactory(() => SettingsProvider(getIt<SettingsRepository>(), getIt<AuthRepository>()));
} 