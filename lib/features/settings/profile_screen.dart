import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_notifier.dart';
import '../collection/collection_notifier.dart';
import '../diary/diary_notifier.dart';
import '../statistics/statistics_screen.dart';
import 'about_screen.dart';
import 'profile_photo.dart';
import 'settings_notifier.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final settings = context.watch<SettingsNotifier>();
    final auth = context.watch<AuthNotifier>();

    final owned = context.select<CollectionNotifier, int>(
      (notifier) => notifier.ownedCount,
    );

    final sessions = context.select<DiaryNotifier, int>(
      (notifier) => notifier.totalSessions,
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'YOUR PERSONAL SPACE',
          style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 2),
        ),

        const SizedBox(height: 8),

        Text(
          'Profile',
          style: theme.textTheme.displaySmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),

        const SizedBox(height: 8),

        const Text('Your personal music journey.'),

        const SizedBox(height: 28),

        const ProfilePhoto(),

        const SizedBox(height: 16),

        Text(
          settings.displayName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
        ),

        const SizedBox(height: 6),

        const Text('Record Collector', textAlign: TextAlign.center),

        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(child: _statCard(context, '$owned', 'Owned Records')),

            const SizedBox(width: 12),

            Expanded(
              child: _statCard(context, '$sessions', 'Listening Sessions'),
            ),
          ],
        ),

        const SizedBox(height: 28),

        Text('Preferences', style: theme.textTheme.headlineSmall),

        const SizedBox(height: 12),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit Profile'),
                trailing: const Icon(Icons.chevron_right),
                enabled: !settings.isSaving && !settings.isLoading,
                onTap: () => _editName(context),
              ),

              const Divider(height: 1),

              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark Mode'),
                subtitle: const Text('Change application appearance'),
                value: settings.isDarkMode,
                onChanged: settings.isSaving || settings.isLoading
                    ? null
                    : (value) async {
                        await context.read<SettingsNotifier>().setDarkMode(
                          value,
                        );
                      },
              ),

              const Divider(height: 1),

              ListTile(
                leading: const Icon(Icons.bar_chart),
                title: const Text('Music Statistics'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const StatisticsScreen(),
                    ),
                  );
                },
              ),

              const Divider(height: 1),

              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About VinylStack'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        if (settings.error != null) ...[
          const SizedBox(height: 16),

          Text(
            settings.error?.message ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.colorScheme.error),
          ),

          OutlinedButton(onPressed: settings.load, child: const Text('Retry')),
        ],

        const SizedBox(height: 32),

        // Sign Out button
        OutlinedButton.icon(
          onPressed: auth.isBusy ? null : () => _confirmLogout(context),
          icon: const Icon(Icons.logout),
          label: Text(auth.isBusy ? 'Signing out...' : 'Sign Out'),
        ),

        // Authentication error
        if (auth.error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              auth.error?.message ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),

        const SizedBox(height: 24),

        Text(
          'VinylStack',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),

        const SizedBox(height: 6),

        const Text('Collect. Listen. Remember.', textAlign: TextAlign.center),
      ],
    );
  }

  Widget _statCard(BuildContext context, String value, String label) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editName(BuildContext context) async {
    final notifier = context.read<SettingsNotifier>();

    var name = notifier.displayName;

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: name,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'Display name'),
              onChanged: (value) => name = value,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your name.';
                }

                return null;
              },
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() == true) {
                  Navigator.pop(dialogContext, name.trim());
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || result == null) return;

    final saved = await notifier.setDisplayName(result);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Profile updated!'
              : notifier.error?.message ?? 'Could not update profile.',
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign Out?'),

          content: const Text(
            'Are you sure you want to sign out of VinylStack?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    await context.read<AuthNotifier>().signOut();
  }
}
