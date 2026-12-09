import 'package:ap_resources_app/data/service/auth_helper.dart';
import 'package:ap_resources_app/providers/user_provider.dart';

import '../data/repository/auth_repository.dart';
import '../data/repository/record_repository.dart';
import 'package:get_it/get_it.dart'; 

final getIt = GetIt.instance; 
// final getIt = GetIt.instance; is the standard way to grab the global service locator 
// singleton from the get_it package in Dart and Flutter 
void setupLocator() { 
  getIt.registerLazySingleton(() => AuthHelper());
  getIt.registerLazySingleton(() => RecordRepository());
  getIt.registerLazySingleton(() => AuthRepository(getIt<AuthHelper>(), getIt<RecordRepository>())); 
  getIt.registerFactory(() => UserProvider(getIt<AuthRepository>()));
} 