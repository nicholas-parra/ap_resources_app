import '../service/settings_helper.dart';
import '../models/user_settings.dart';

// TODO: Replace settingsService with firestoreService (dependency injection),
//  remove settings_helper.dart
class SettingsRepository {
  SettingsRepository(this._settingsService);

  final SettingsHelper _settingsService;

  // Users who have never saved settings get the defaults
  Future<UserSettings> loadSettings({required String uid}) async {
    final data = await _settingsService.getSettings(uid);
    if (data == null) return const UserSettings();
    return UserSettings.fromMap(data);
  }

  Future<void> saveSettings({
    required String uid, required UserSettings settings
  }) async {
    await _settingsService.saveSettings(uid, settings.toMap());
  }

  Future<void> deleteSettings({required String uid}) async {
    await _settingsService.deleteSettings(uid);
  }
}
