import 'dart:convert';

import 'package:flutter/services.dart';

import 'api_client.dart';
import 'database.dart';

class Crop {
  const Crop({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.active,
  });

  final String id;
  final String nameEn;
  final String nameUr;

  /// False for the crops of phase 2, which are shown as "coming soon".
  final bool active;

  String name(String language) => language == 'ur' ? nameUr : nameEn;
}

/// Knowledge-base content for offline use. The app starts with the bundled file and
/// downloads a new one when an administrator changed something (KB-05).
class ContentRepository {
  ContentRepository(this._db, this._api);

  static const _key = 'content';
  final AppDatabase _db;
  final ApiClient _api;

  Future<List<Crop>> crops() async => _parse(await _load());

  /// Returns true when there is new content. Being offline is not an error.
  Future<bool> update() async {
    try {
      final current = (await _load())['version'] as int;
      if (await _api.contentVersion() <= current) return false;
      final content = await _api.content();
      _parse(content); // do not store something the app cannot read
      await _db.writeSetting(_key, jsonEncode(content));
      return true;
    } on ApiFailure {
      return false;
    }
  }

  Future<Map<String, dynamic>> _load() async {
    final saved = (await _db.readSettings())[_key];
    final text = saved ?? await rootBundle.loadString('assets/content.json');
    return jsonDecode(text) as Map<String, dynamic>;
  }

  List<Crop> _parse(Map<String, dynamic> json) => [
    for (final crop
        in (json['crops'] as List<dynamic>).cast<Map<String, dynamic>>())
      Crop(
        id: crop['crop_id'] as String,
        nameEn: crop['name_en'] as String,
        nameUr: crop['name_ur'] as String,
        active: crop['active'] as bool,
      ),
  ];
}
