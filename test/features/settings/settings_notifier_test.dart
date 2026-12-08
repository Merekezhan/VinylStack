import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/features/settings/app_settings.dart';
import 'package:vinylstack/features/settings/fake_settings_repository.dart';
import 'package:vinylstack/features/settings/settings_notifier.dart';

void main() {
  late FakeSettingsRepository repository;
  late SettingsNotifier notifier;

  setUp(() {
    repository = FakeSettingsRepository();
    notifier = SettingsNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  test('loads default settings', () async {
    await notifier.load();

    expect(notifier.displayName, 'Vinyl Lover');
    expect(notifier.isDarkMode, isFalse);
  });

  test('enables dark mode', () async {
    final saved = await notifier.setDarkMode(true);

    expect(saved, isTrue);
    expect(notifier.isDarkMode, isTrue);
  });

  test('updates display name', () async {
    await notifier.setDisplayName('Mereke');

    expect(notifier.displayName, 'Mereke');
  });

  test('rejects empty name', () async {
    final saved = await notifier.setDisplayName(' ');

    expect(saved, isFalse);
    expect(notifier.displayName, 'Vinyl Lover');
  });

  test('saved settings can be loaded again', () async {
    await notifier.setDarkMode(true);
    await notifier.setDisplayName('Mereke');

    final restored = SettingsNotifier(repository);

    addTearDown(restored.dispose);

    await restored.load();

    expect(restored.isDarkMode, isTrue);
    expect(restored.displayName, 'Mereke');
  });

  test('handles no connection error', () async {
    repository.failure = const NoConnectionException();

    await notifier.load();

    expect(notifier.error, isA<NoConnectionException>());
  });

  test('JSON round-trip preserves settings', () {
    const settings = AppSettings(displayName: 'Mereke', isDarkMode: true);

    final restored = AppSettings.fromJson(settings.toJson());

    expect(restored.toJson(), settings.toJson());
  });

  test('rejects invalid dark mode type', () {
    expect(
      () => AppSettings.fromJson({'isDarkMode': 'yes'}),
      throwsA(isA<TypeError>()),
    );
  });
  test('saves profile photo path', () async {
    final saved = await notifier.setPhotoPath('/documents/profile.jpg');

    expect(saved, isTrue);
    expect(notifier.photoPath, '/documents/profile.jpg');
  });

  test('removes profile photo', () async {
    await notifier.setPhotoPath('/documents/profile.jpg');

    final removed = await notifier.removePhoto();

    expect(removed, isTrue);
    expect(notifier.photoPath, isNull);
  });

  test('profile photo survives settings reload', () async {
    await notifier.setPhotoPath('/documents/profile.jpg');

    final restored = SettingsNotifier(repository);

    addTearDown(restored.dispose);

    await restored.load();

    expect(restored.photoPath, '/documents/profile.jpg');
  });

  test('failed photo save preserves previous photo', () async {
    await notifier.setPhotoPath('/documents/old.jpg');

    repository.failure = const NoConnectionException();

    final saved = await notifier.setPhotoPath('/documents/new.jpg');

    expect(saved, isFalse);
    expect(notifier.photoPath, '/documents/old.jpg');
  });
}
