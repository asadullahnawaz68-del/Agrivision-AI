import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// A refused request. [code] is one of the codes of the backend, or `network`.
class ApiFailure implements Exception {
  const ApiFailure(this.status, this.code);

  final int status;
  final String code;

  @override
  String toString() => 'ApiFailure($status, $code)';
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    this.contact,
    this.language,
    this.district,
    this.mainCrops = const [],
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['user_id'] as String,
    name: json['name'] as String,
    contact: (json['email'] ?? json['phone']) as String?,
    // These three are missing in a profile that was saved by Sprint 1.
    language: json['language'] as String?,
    district: json['district'] as String?,
    mainCrops: [
      ...(json['main_crops'] as List<dynamic>? ?? const []).cast<String>(),
    ],
  );

  final String id;
  final String name;
  final String? contact;
  final String? language;

  /// An id from assets/districts.json.
  final String? district;
  final List<String> mainCrops;

  Map<String, dynamic> toJson() => {
    'user_id': id,
    'name': name,
    'email': contact,
    'language': language,
    'district': district,
    'main_crops': mainCrops,
  };
}

/// What the server found: the cross-check (DD-05) and the severity (SE-01).
class ServerAnalysis {
  const ServerAnalysis({
    required this.outcome,
    this.cropId,
    this.diseaseId,
    this.confidence,
    this.severityPercent,
    this.severityReason,
  });

  factory ServerAnalysis.fromJson(Map<String, dynamic> json) {
    final server = json['server'] as Map<String, dynamic>?;
    final severity = json['severity'] as Map<String, dynamic>?;
    return ServerAnalysis(
      outcome: json['outcome'] as String,
      cropId: server?['crop_id'] as String?,
      diseaseId: server?['disease_id'] as String?,
      confidence: (server?['confidence'] as num?)?.toDouble(),
      severityPercent: (severity?['percentage'] as num?)?.toDouble(),
      severityReason: severity?['reason'] as String?,
    );
  }

  /// `cross_checked`, `disagreement` or `not_checked`.
  final String outcome;

  /// The prediction of the server. [cropId] is null when the server has no model, and
  /// [diseaseId] alone is null for a healthy leaf.
  final String? cropId;
  final String? diseaseId;
  final double? confidence;

  final double? severityPercent;

  /// `leaf_not_found` or `not_measurable`, when there is no [severityPercent].
  final String? severityReason;
}

/// The FastAPI backend.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.token,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
    this.analysisTimeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client();

  final String baseUrl;

  /// Gives the current Firebase ID token, or null when nobody is signed in.
  final Future<String?> Function() token;
  final Duration timeout;

  /// IC-07. The goal is 5 seconds on 4G (SE-01), but many villages have only 3G.
  final Duration analysisTimeout;
  final http.Client _client;

  /// AM-01. Fails with `already_registered` when the phone or email has an account.
  Future<UserProfile> register(String name, String language) async {
    final body = {'name': name, 'language': language};
    return UserProfile.fromJson(await _send('POST', '/users', body: body));
  }

  /// AM-02. Fails with `profile_not_found` when the sign-up was not finished.
  Future<UserProfile> me() async =>
      UserProfile.fromJson(await _send('GET', '/users/me'));

  /// AM-05. Only the given fields are changed.
  Future<UserProfile> updateProfile(Map<String, dynamic> changes) async =>
      UserProfile.fromJson(await _send('PATCH', '/users/me', body: changes));

  /// AM-06.
  Future<void> deleteAccount() => _send('DELETE', '/users/me');

  /// DD-05 and SE-01. [device] is the result of the phone. Completing [cancel] closes the
  /// request. Fails with `timeout` when the server is too slow.
  Future<ServerAnalysis> analyse(
    Uint8List jpeg,
    Map<String, dynamic> device, {
    Future<void>? cancel,
  }) async {
    final response = await _upload('/analyses', jpeg, {
      'device_result': jsonEncode(device),
    }, cancel: cancel);
    return ServerAnalysis.fromJson(_json(response));
  }

  /// DD-03: a transparent PNG, for a model without class maps.
  Future<Uint8List> heatMap(Uint8List jpeg, String classId) async =>
      (await _upload('/heatmap', jpeg, {'class_id': classId})).bodyBytes;

  /// AM-04.
  Future<bool> isRegistered({String? phone, String? email}) async {
    final body = {'phone': ?phone, 'email': ?email};
    final json = await _send(
      'POST',
      '/accounts/check',
      body: body,
      signedIn: false,
    );
    return json['registered'] as bool;
  }

  /// OH-02.
  Future<void> sendConsent({
    required String termsVersion,
    required DateTime acceptedAt,
    required bool sharePhotos,
  }) => _send(
    'POST',
    '/consents',
    body: {
      'terms_version': termsVersion,
      'accepted_at': acceptedAt.toUtc().toIso8601String(),
      'share_photos': sharePhotos,
    },
  );

  /// KB-05.
  Future<int> contentVersion() async {
    final json = await _send('GET', '/content/version', signedIn: false);
    return json['version'] as int;
  }

  Future<Map<String, dynamic>> content() =>
      _send('GET', '/content', signedIn: false);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool signedIn = true,
  }) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'));
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return _json(
      await _run(
        request,
        signedIn: signedIn,
        timeout: timeout,
        timeoutCode: 'network',
      ),
    );
  }

  Future<http.Response> _upload(
    String path,
    Uint8List jpeg,
    Map<String, String> fields, {
    Future<void>? cancel,
  }) {
    final late = Completer<void>();
    final timer = Timer(analysisTimeout, late.complete);
    final request =
        http.AbortableMultipartRequest(
            'POST',
            Uri.parse('$baseUrl$path'),
            abortTrigger: Future.any([late.future, ?cancel]),
          )
          ..fields.addAll(fields)
          ..files.add(
            http.MultipartFile.fromBytes('image', jpeg, filename: 'leaf.jpg'),
          );
    return _run(
      request,
      signedIn: true,
      timeout: analysisTimeout,
      timeoutCode: 'timeout',
    ).whenComplete(timer.cancel);
  }

  /// Returns only successful responses. Every problem becomes an [ApiFailure].
  Future<http.Response> _run(
    http.BaseRequest request, {
    required bool signedIn,
    required Duration timeout,
    required String timeoutCode,
  }) async {
    try {
      final token = signedIn ? await this.token() : null;
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      if (response.statusCode < 300) return response;
      final error = _json(response)['error'];
      final code = error is Map<String, dynamic> ? error['code'] : null;
      throw ApiFailure(
        response.statusCode,
        code is String ? code : 'unexpected',
      );
    } on TimeoutException {
      throw ApiFailure(0, timeoutCode);
    } on SocketException {
      throw const ApiFailure(0, 'network');
    } on http.ClientException {
      throw const ApiFailure(0, 'network');
    }
  }

  static Map<String, dynamic> _json(http.Response response) {
    try {
      final text = utf8.decode(response.bodyBytes);
      final json = text.isEmpty ? null : jsonDecode(text);
      return json is Map<String, dynamic> ? json : const {};
    } on FormatException {
      throw const ApiFailure(0, 'unexpected');
    }
  }
}
