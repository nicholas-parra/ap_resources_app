import '../data/repository/auth_repository.dart';
import '../data/repository/record_repository.dart';
import 'package:get_it/get_it.dart'; 

final getIt = GetIt.instance; 
// final getIt = GetIt.instance; is the standard way to grab the global service locator 
// singleton from the get_it package in Dart and Flutter 
void setupLocator() { 
  getIt.registerLazySingleton(() => AuthRepository()); 
  getIt.registerLazySingleton(() => RecordRepository());
} 