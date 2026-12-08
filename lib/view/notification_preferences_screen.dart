import 'package:flutter/material.dart';

// UC5 (Settings and Notification Preferences, SCRUM-28).
// Toggles are kept in local state for now. Persisting them (Firestore or
// shared_preferences) is the follow-up once Brandon's settings logic exists.
class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  bool _pushEnabled = true;
  bool _studyReminders = true;
  bool _communityReplies = true;
  bool _quizResults = false;
  bool _announcements = true;

  void _save() {
    // TODO: save preferences through a repository.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Preferences saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Notification Preferences'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Enable notifications'),
            subtitle: const Text('Turn all notifications on or off'),
            value: _pushEnabled,
            onChanged: (v) => setState(() => _pushEnabled = v),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Study reminders'),
            value: _studyReminders && _pushEnabled,
            onChanged: _pushEnabled
                ? (v) => setState(() => _studyReminders = v)
                : null,
          ),
          SwitchListTile(
            title: const Text('Community replies'),
            value: _communityReplies && _pushEnabled,
            onChanged: _pushEnabled
                ? (v) => setState(() => _communityReplies = v)
                : null,
          ),
          SwitchListTile(
            title: const Text('Quiz results'),
            value: _quizResults && _pushEnabled,
            onChanged: _pushEnabled
                ? (v) => setState(() => _quizResults = v)
                : null,
          ),
          SwitchListTile(
            title: const Text('Announcements'),
            value: _announcements && _pushEnabled,
            onChanged: _pushEnabled
                ? (v) => setState(() => _announcements = v)
                : null,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _save,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }
}
