import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the session token in the Android Keystore-backed storage (AM-02).
abstract interface class TokenStore {
  Future<void> save(String token);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  const SecureTokenStore([this._storage = const FlutterSecureStorage()]);

  static const _key = 'session_token';
  final FlutterSecureStorage _storage;

  @override
  Future<void> save(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
