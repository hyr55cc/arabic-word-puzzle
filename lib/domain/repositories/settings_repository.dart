import '../entities/app_settings.dart';

/// مستودع الإعدادات.
abstract interface class SettingsRepository {
  AppSettings load();

  Future<void> save(AppSettings settings);
}
