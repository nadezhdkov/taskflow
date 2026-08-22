import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../core/config/app_config.dart';
import 'http_client_factory.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Único ponto que fala HTTP com o backend. UI e providers nunca chamam
/// `http.*` diretamente — sempre por meio de um Repository que usa esta
/// classe (regra de arquitetura do CLAUDE.md).
class ApiClient {
  final http.Client _client;
  final String baseUrl;
  final String? Function()? getAccessToken;
  final Future<bool> Function()? onUnauthorized;

  ApiClient({
    http.Client? client,
    this.baseUrl = AppConfig.apiBaseUrl,
    this.getAccessToken,
    this.onUnauthorized,
  }) : _client = client ?? createHttpClient();

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Map<String, String> _headers({bool json = true}) {
    final headers = <String, String>{if (json) 'Content-Type': 'application/json'};
    final token = getAccessToken?.call();
    if (token != null) headers['Authorization'] = 'Bearer $token';
    return headers;
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }
    throw ApiException(response.statusCode, response.body);
  }

  /// Retenta uma vez após um 401, dando chance de um refresh silencioso
  /// renovar o access token — mas nunca para as próprias rotas de auth
  /// (senão um login com senha errada dispararia um refresh sem sentido).
  Future<T> _withRetry<T>(String path, Future<T> Function() action) async {
    try {
      return await action();
    } on ApiException catch (e) {
      if (e.statusCode == 401 && onUnauthorized != null && !path.startsWith('/auth/')) {
        final refreshed = await onUnauthorized!();
        if (refreshed) return action();
      }
      rethrow;
    }
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) {
    return _withRetry(path, () async => _decode(await _client.get(_uri(path, query), headers: _headers())));
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) {
    return _withRetry(
      path,
      () async => _decode(await _client.post(_uri(path), headers: _headers(), body: jsonEncode(body))),
    );
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) {
    return _withRetry(
      path,
      () async => _decode(await _client.patch(_uri(path), headers: _headers(), body: jsonEncode(body))),
    );
  }

  Future<dynamic> delete(String path) {
    return _withRetry(path, () async => _decode(await _client.delete(_uri(path), headers: _headers())));
  }

  Future<dynamic> postMultipart(
    String path, {
    required String fieldName,
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) {
    return _withRetry(path, () async {
      final request = http.MultipartRequest('POST', _uri(path));
      request.headers.addAll(_headers(json: false));
      request.files.add(http.MultipartFile.fromBytes(
        fieldName,
        bytes,
        filename: filename,
        contentType: MediaType.parse(contentType),
      ));
      final streamed = await _client.send(request);
      final response = await http.Response.fromStream(streamed);
      return _decode(response);
    });
  }
}
