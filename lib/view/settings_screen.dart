import 'package:ap_resources_app/data/models/user_settings.dart';
import 'package:ap_resources_app/providers/settings_provider.dart';
import 'package:ap_resources_app/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// UC5 (Settings and Notification Preferences).
// Appearance sections. Appearance changes apply and save immediately.
// Personal Info and Change Password are layout only for now
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Notification toggles are local only until the Notification Center exists
  bool _upcomingDates = true;
  bool _studyReminders = true;
  bool _learningReminders = true;
  bool _communityActivity = true;
  bool _productNews = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<StudentProvider>().student;
    _firstNameController.text = user?.firstName ?? '';
    _lastNameController.text = user?.lastName ?? '';
    _emailController.text = user?.email ?? '';
    _ageController.text = user?.age?.toString() ?? '';
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showNotAvailable(String feature) {
    // TODO: hook up once profile saving / password changes exist.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is not available yet')),
    );
  }

  // TODO: For theme, replace with _saveTheme, then call settingsProvider.updateTheme(theme).
  //  Likewise, for text size, replace with _saveTextSize, then call settingsProvider.updateTextSize(textSize).
  
  // TODO (After doing the above): Refactor error display.
  //  Can refactor by extracting mounted check and snackbar creation to _showError(String errorMessage)
  //  EX: if (!mounted || result) return; _showError(settingsProvider.errorMessage);
  Future<void> _saveAppearance(UserSettings newSettings) async {
    final settingsProvider = context.read<SettingsProvider>();
    final result = await settingsProvider.saveSettings(newSettings);
    if (!mounted || result) return;

    final msg = 'Failed to save: ${settingsProvider.errorMessage}';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<StudentProvider>().student;
    final settings = context.watch<SettingsProvider>().settings;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const _SectionHeader('Account'),
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(user?.username ?? ''),
            subtitle: Text(user?.email ?? ''),
          ),
          ExpansionTile(
            leading: const Icon(Icons.badge_outlined),
            title: const Text('Personal Info'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: _textField(_firstNameController, 'First Name'),
                  ),
                  Expanded(
                    child: _textField(_lastNameController, 'Last Name (optional)'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: _textField(
                      _emailController,
                      'Email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),
                  Expanded(
                    child: _textField(
                      _ageController,
                      'Age (optional)',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => _showNotAvailable('Personal info saving'),
                child: const Text('Save Changes'),
              ),
            ],
          ),
          ExpansionTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Change Password'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              _textField(
                _currentPasswordController,
                'Current Password',
                obscureText: true,
              ),
              const SizedBox(height: 10),
              _textField(
                _newPasswordController,
                'New Password',
                obscureText: true,
              ),
              const SizedBox(height: 10),
              _textField(
                _confirmPasswordController,
                'Confirm New Password',
                obscureText: true,
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => _showNotAvailable('Password changes'),
                child: const Text('Save Changes'),
              ),
            ],
          ),
          const Divider(),

          const _SectionHeader('Notifications'),
          SwitchListTile(
            title: const Text('Upcoming dates'),
            value: _upcomingDates,
            onChanged: (v) => setState(() => _upcomingDates = v),
          ),
          SwitchListTile(
            title: const Text('Study reminders'),
            value: _studyReminders,
            onChanged: (v) => setState(() => _studyReminders = v),
          ),
          SwitchListTile(
            title: const Text('Learning reminders'),
            value: _learningReminders,
            onChanged: (v) => setState(() => _learningReminders = v),
          ),
          SwitchListTile(
            title: const Text('Community activity'),
            value: _communityActivity,
            onChanged: (v) => setState(() => _communityActivity = v),
          ),
          SwitchListTile(
            title: const Text('Product news'),
            value: _productNews,
            onChanged: (v) => setState(() => _productNews = v),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Notification preferences are not saved yet.',
              style: textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(),

          const _SectionHeader('Appearance'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text('Theme', style: textTheme.bodyLarge),
                SegmentedButton<AppTheme>(
                  segments: const [
                    ButtonSegment(value: AppTheme.system, label: Text('System')),
                    ButtonSegment(value: AppTheme.dark, label: Text('Dark')),
                    ButtonSegment(value: AppTheme.light, label: Text('Light')),
                  ],
                  selected: {settings.theme},
                  onSelectionChanged: (selection) => _saveAppearance(
                    settings.copyWith(theme: selection.first),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Text Size', style: textTheme.bodyLarge),
                SegmentedButton<TextSize>(
                  segments: const [
                    ButtonSegment(value: TextSize.small, label: Text('Small')),
                    ButtonSegment(value: TextSize.normal, label: Text('Default')),
                    ButtonSegment(value: TextSize.large, label: Text('Large')),
                  ],
                  selected: {settings.textSize},
                  onSelectionChanged: (selection) => _saveAppearance(
                    settings.copyWith(textSize: selection.first),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  TextField _textField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: label,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
