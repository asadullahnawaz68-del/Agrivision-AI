import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
  const UserProfile({required this.id, required this.name, this.contact});

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['user_id'] as String,
    name: json['name'] as String,
    contact: (json['email'] ?? json['phone']) as String?,
  );

  final String id;
  final String name;
  final String? contact;

  Map<String, dynamic> toJson() => {
    'user_id': id,
    'name': name,
    'email': contact,
  };

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.id == id &&
      other.name == name &&
      other.contact == contact;

  @override
  int get hashCode => Object.hash(id, name, contact);
}

/// The FastAPI backend.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.token,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final String baseUrl;

  /// Gives the current Firebase ID token, or null when nobody is signed in.
  final Future<String?> Function() token;
  final Duration timeout;
  final http.Client _client;

  /// AM-01. Fails with `already_registered` when the phone or email has an account.
  Future<UserProfile> register(String name, String language) async {
    final body = {'name': name, 'language': language};
    return UserProfile.fromJson(await _send('POST', '/users', body: body));
  }

  /// AM-02. Fails with `profile_not_found` when the sign-up was not finished.
  Future<UserProfile> me() async =>
      UserProfile.fromJson(await _send('GET', '/users/me'));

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
    try {
      final token = signedIn ? await this.token() : null;
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
      final text = utf8.decode(response.bodyBytes);
      final json = text.isEmpty ? null : jsonDecode(text);
      if (response.statusCode < 300) {
        return json is Map<String, dynamic> ? json : const {};
      }
      final error = json is Map<String, dynamic> ? json['error'] : null;
      final code = error is Map<String, dynamic> ? error['code'] : null;
      throw ApiFailure(
        response.statusCode,
        code is String ? code : 'unexpected',
      );
    } on TimeoutException {
      throw const ApiFailure(0, 'network');
    } on SocketException {
      throw const ApiFailure(0, 'network');
    } on http.ClientException {
      throw const ApiFailure(0, 'network');
    } on FormatException {
      throw const ApiFailure(0, 'unexpected');
    }
  }
}
