import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'core/theme/app_theme.dart';

import 'features/auth/auth_gate.dart';
import 'features/auth/auth_notifier.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/local_auth_repository.dart';

import 'features/diary/diary_notifier.dart';
import 'features/diary/diary_repository.dart';
import 'features/diary/fake_diary_repository.dart';
import 'features/diary/local_diary_repository.dart';

import 'features/settings/app_settings.dart';
import 'features/settings/settings_notifier.dart';
import 'features/settings/settings_repository.dart';
import 'features/settings/fake_settings_repository.dart';
import 'features/settings/local_settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();

  final secureStore = SecureStore();

  final settingsRepository = LocalSettingsRepository(preferences);

  AppSettings initialSettings = const AppSettings();

  try {
    initialSettings = await settingsRepository.load();
  } on Exception {
    // Use default settings when saved data is invalid.
  }

  runApp(
    VinylStackApp(
      diaryRepository: LocalDiaryRepository(preferences),
      settingsRepository: settingsRepository,
      initialSettings: initialSettings,
      authRepository: LocalAuthRepository(secureStore),
      secureStore: secureStore,
      useFakes: Env.useFakes,
    ),
  );
}

class VinylStackApp extends StatelessWidget {
  const VinylStackApp({
    super.key,
    this.diaryRepository,
    this.settingsRepository,
    this.authRepository,
    this.secureStore,
    this.initialSettings = const AppSettings(),
    this.useFakes = true,
  });

  final DiaryRepository? diaryRepository;
  final SettingsRepository? settingsRepository;
  final AuthRepository? authRepository;

  final SecureStore? secureStore;

  final AppSettings initialSettings;

  final bool useFakes;

  @override
  Widget build(BuildContext context) {
    final storage = secureStore ?? SecureStore();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final notifier = AuthNotifier(
              authRepository ?? FakeAuthRepository(signedIn: true),
            );

            unawaited(notifier.initialize());

            return notifier;
          },
        ),

        ChangeNotifierProvider(
          create: (_) {
            final notifier = DiaryNotifier(
              diaryRepository ?? FakeDiaryRepository(),
            );

            unawaited(notifier.load());

            return notifier;
          },
        ),

        ChangeNotifierProvider(
          create: (_) => SettingsNotifier(
            settingsRepository ?? FakeSettingsRepository(),
            initialSettings: initialSettings,
          ),
        ),
      ],

      child: Consumer2<SettingsNotifier, AuthNotifier>(
        builder: (context, settings, auth, child) {
          return MaterialApp(
            key: ValueKey(auth.signedIn),
            title: 'VinylStack',
            debugShowCheckedModeBanner: false,

            theme: AppTheme.light,
            darkTheme: AppTheme.dark,

            themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,

            home: AuthGate(useFakes: useFakes, secureStore: storage),
          );
        },
      ),
    );
  }
}
