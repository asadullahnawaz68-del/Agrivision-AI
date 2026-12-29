import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef District = ({String id, String nameEn, String nameUr});

/// AM-05: the fixed list, bundled with the app. The server has the same file in
/// backend/app/modules/accounts/districts.json. Change both together.
final districtsProvider = FutureProvider<List<District>>((ref) async {
  final text = await rootBundle.loadString('assets/districts.json');
  return [
    for (final item
        in (jsonDecode(text) as List<dynamic>).cast<Map<String, dynamic>>())
      (
        id: item['id'] as String,
        nameEn: item['name_en'] as String,
        nameUr: item['name_ur'] as String,
      ),
  ];
});
