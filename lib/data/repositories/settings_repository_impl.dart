import 'dart:convert';

import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

/// حفظ الإعدادات محليًا عبر Hive.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl() : _box = Hive.box<dynamic>(AppConstants.settingsBox);

  static const String _key = 'app_settings';

  final Box<dynamic> _box;

  @override
  AppSettings load() {
    final String? raw = _box.get(_key) as String?;
    if (raw == null) return const AppSettings();
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _box.put(_key, jsonEncode(settings.toJson()));
  }
}
