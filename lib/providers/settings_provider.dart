import 'dart:async';

import 'package:ap_resources_app/data/models/user_settings.dart';
import 'package:ap_resources_app/data/repository/auth_repository.dart';
import 'package:ap_resources_app/data/repository/settings_repository.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/material.dart';

// TODO: Use named parameters
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._settingsRepo, this._authRepo) {
    _subscription = _authRepo.uidChanges.listen(
      (String? uid) => _onUserChanged(uid),
      // Auth errors are already reported by UserProvider
      onError: (Object error) {},
    );
  }

  final SettingsRepository _settingsRepo;
  final AuthRepository _authRepo;
  late final StreamSubscription<String?> _subscription;

  String? _uid;

  UserSettings _settings = const UserSettings();
  UserSettings get settings => _settings;

  ThemeMode get themeMode {
    switch (_settings.theme) {
      case AppTheme.light:
        return ThemeMode.light;
      case AppTheme.dark:
        return ThemeMode.dark;
      case AppTheme.system:
        return ThemeMode.system;
    }
  }

  double get textScale => _settings.textSize.scale;

  bool _isWorking = false;
  // TODO: Add _isInitializing --> isLoading = _isInitializing || _isWorking
  // Can set _isInitializing to false in _execute finally block
  bool get isLoading => _isWorking;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> _onUserChanged(String? uid) async {
    // userChanges also fires on profile updates, so skip if it's the same user
    if (uid == _uid) return;
    _uid = uid;

    // TODO: reset all variables to defaults
    // if uid is null, isInitializing should be false
    // if uid exists, isInitializing should be true
    // _isInitializing = uid != null;

    if (uid == null) {
      // Signed out: go back to the defaults
      _settings = const UserSettings();
      notifyListeners();
      return;
    }

    await _execute(() async {
      final loaded = await _settingsRepo.loadSettings(uid: uid);
      // Ignore the result if a different user signed in while loading
      if (_uid == uid) _settings = loaded;
    });
  }

  Future<bool> saveSettings(UserSettings newSettings) async {
    final uid = _uid;
    if (uid == null) {
      _errorMessage = 'No user is signed in.';
      notifyListeners();
      return false;
    }
    // Apply right away so the app updates instantly, then undo if saving fails
    final previous = _settings;
    _settings = newSettings;
    notifyListeners();

    final result = await _execute(() async {
      await _settingsRepo.saveSettings(uid: uid, settings: newSettings);
    });
    if (!result) {
      _settings = previous;
      notifyListeners();
    }
    return result;
  }

  // TODO: Add updateTheme(AppTheme theme), updateTextSize(TextSize textSize), resetSettings().
  //  Each method creates UserSettings object using _settings.copyWith, then passes to saveSettings.
  //  With this, we avoid having a "do everything" method and UI code can be more readable/maintainable.
  //  UI code shouldn't ever really create/handle model classes directly.

  Future<bool> _execute(Future<void> Function() operation) async {
    // TODO: Add guard that checks _isWorking to prevent simultaneous operations
    _isWorking = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await operation();
      return true;
    } on FirebaseException catch (error) {
      _errorMessage = 'Settings error: ${error.code} - ${error.message}';
      return false;
    } on StateError catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isWorking = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
