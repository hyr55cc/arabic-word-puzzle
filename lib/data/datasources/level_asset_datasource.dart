import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../core/constants/app_constants.dart';
import '../models/level_model.dart';

/// مصدر بيانات المراحل والقاموس من ملفات الأصول.
class LevelAssetDataSource {
  const LevelAssetDataSource();

  Future<List<LevelModel>> loadLevels() async {
    final String raw = await rootBundle.loadString(AppConstants.levelsAsset);
    final Map<String, dynamic> data =
        jsonDecode(raw) as Map<String, dynamic>;
    final List<dynamic> list = data['levels'] as List<dynamic>;
    return list
        .map((dynamic e) => LevelModel.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<Set<String>> loadDictionary() async {
    final String raw =
        await rootBundle.loadString(AppConstants.dictionaryAsset);
    return raw
        .split('\n')
        .map((String w) => w.trim())
        .where((String w) => w.isNotEmpty)
        .toSet();
  }
}
