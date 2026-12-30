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

/// DD-04: what the farmer can read about a disease.
class Disease {
  const Disease(this._json);

  final Map<String, dynamic> _json;

  String get id => _json['disease_id'] as String;
  String get cropId => _json['crop_id'] as String;
  bool get active => _json['active'] as bool? ?? true;
  String name(String language) => _text('name', language);
  String symptoms(String language) => _text('symptoms', language);
  String cause(String language) => _text('cause', language);
  String spread(String language) => _text('spread', language);

  List<String> get sourceIds => [
    ...(_json['source_ids'] as List<dynamic>? ?? const []).cast<String>(),
  ];

  String _text(String field, String language) =>
      _json['${field}_${language == 'ur' ? 'ur' : 'en'}'] as String? ?? '';
}

class Source {
  Source.fromJson(Map<String, dynamic> json)
    : id = json['source_id'] as String,
      title = json['title'] as String,
      organisation = json['organisation'] as String,
      year = json['year'] as int,
      url = json['url'] as String?;

  final String id;
  final String title;
  final String organisation;
  final int year;
  final String? url;
}

class Content {
  Content.fromJson(Map<String, dynamic> json)
    : version = json['version'] as int,
      crops = [
        for (final crop in _list(json, 'crops'))
          Crop(
            id: crop['crop_id'] as String,
            nameEn: crop['name_en'] as String,
            nameUr: crop['name_ur'] as String,
            active: crop['active'] as bool,
          ),
      ],
      diseases = {
        for (final disease in _list(json, 'diseases'))
          disease['disease_id'] as String: Disease(disease),
      },
      sources = {
        for (final source in _list(json, 'sources'))
          source['source_id'] as String: Source.fromJson(source),
      };

  static List<Map<String, dynamic>> _list(
    Map<String, dynamic> json,
    String key,
  ) => (json[key] as List<dynamic>).cast<Map<String, dynamic>>();

  final int version;
  final List<Crop> crops;
  final Map<String, Disease> diseases;
  final Map<String, Source> sources;

  String cropName(String id, String language) {
    for (final crop in crops) {
      if (crop.id == id) return crop.name(language);
    }
    return id;
  }

  String diseaseName(String id, String language) =>
      diseases[id]?.name(language) ?? id;
}

/// Knowledge-base content for offline use. The app starts with the bundled file and
/// downloads a new one when an administrator changed something (KB-05).
class ContentRepository {
  ContentRepository(this._db, this._api);

  static const _key = 'content';
  final AppDatabase _db;
  final ApiClient _api;

  Future<Content> load() async => Content.fromJson(await _load());

  /// Returns true when there is new content. Being offline is not an error.
  Future<bool> update() async {
    try {
      final current = (await _load())['version'] as int;
      if (await _api.contentVersion() <= current) return false;
      final content = await _api.content();
      Content.fromJson(content); // do not store something the app cannot read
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
}
