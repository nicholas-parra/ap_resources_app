// UC5 (Settings and Notification Preferences).

enum AppTheme { system, light, dark }

enum TextSize {
  small(0.85),
  normal(1.0),
  large(1.15);

  const TextSize(this.scale);

  final double scale;
}

class UserSettings {
  const UserSettings({
    this.theme = AppTheme.system,
    this.textSize = TextSize.normal,
  });

  final AppTheme theme;
  final TextSize textSize;

  UserSettings copyWith({AppTheme? theme, TextSize? textSize}) {
    return UserSettings(
      theme: theme ?? this.theme,
      textSize: textSize ?? this.textSize,
    );
  }

  // Stored as plain strings so the Firestore document is readable
  Map<String, dynamic> toMap() {
    return {
      'theme': theme.name,
      'textSize': textSize.name,
    };
  }

  // Missing or unknown values fall back to the defaults
  factory UserSettings.fromMap(Map<String, dynamic> map) {
    return UserSettings(
      theme: AppTheme.values.firstWhere(
        (value) => value.name == map['theme'],
        orElse: () => AppTheme.system,
      ),
      textSize: TextSize.values.firstWhere(
        (value) => value.name == map['textSize'],
        orElse: () => TextSize.normal,
      ),
    );
  }
}
