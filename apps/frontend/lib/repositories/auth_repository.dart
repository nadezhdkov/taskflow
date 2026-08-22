import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_profile.dart';
import '../services/api_client.dart';

class AuthResult {
  final String accessToken;
  final int expiresIn;
  final String? refreshToken;
  final UserProfile user;

  AuthResult({required this.accessToken, required this.expiresIn, this.refreshToken, required this.user});

  factory AuthResult.fromJson(Map<String, dynamic> json) => AuthResult(
        accessToken: json['access_token'] as String,
        expiresIn: json['expires_in'] as int,
        refreshToken: json['refresh_token'] as String?,
        user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
      );
}

/// No Web, o refresh token nunca passa por aqui — vive só no cookie
/// `httpOnly` que o backend seta, e o navegador reenvia sozinho. No Android
/// (sem cookie jar), guardamos o token bruto no Keystore via
/// `flutter_secure_storage` e o mandamos explicitamente no corpo da
/// requisição — ver CLAUDE.md § Tokens e Autenticação.
class AuthRepository {
  static const _refreshKey = 'taskflow_refresh_token';

  final ApiClient _api;
  final FlutterSecureStorage _storage;

  AuthRepository(this._api, this._storage);

  Future<AuthResult> register({required String email, required String password, required String name}) async {
    final data = await _api.post('/auth/register', {
      'email': email,
      'password': password,
      'name': name,
    }) as Map<String, dynamic>;
    return _handle(data);
  }

  Future<AuthResult> login(String email, String password) async {
    final data = await _api.post('/auth/login', {'email': email, 'password': password}) as Map<String, dynamic>;
    return _handle(data);
  }

  Future<AuthResult> refresh() async {
    final data = await _api.post('/auth/refresh', await _refreshBody()) as Map<String, dynamic>;
    return _handle(data);
  }

  Future<UserProfile> updateProfile({required String name}) async {
    final data = await _api.patch('/auth/me', {'name': name}) as Map<String, dynamic>;
    return UserProfile.fromJson(data);
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout', await _refreshBody());
    } finally {
      if (!kIsWeb) await _storage.delete(key: _refreshKey);
    }
  }

  Future<Map<String, dynamic>> _refreshBody() async {
    if (kIsWeb) return {};
    final stored = await _storage.read(key: _refreshKey);
    return stored == null ? {} : {'refresh_token': stored};
  }

  Future<AuthResult> _handle(Map<String, dynamic> data) async {
    final result = AuthResult.fromJson(data);
    if (!kIsWeb && result.refreshToken != null) {
      await _storage.write(key: _refreshKey, value: result.refreshToken);
    }
    return result;
  }
}
