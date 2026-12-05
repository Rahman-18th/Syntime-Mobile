import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../app/app_routes.dart';
import '../../features/auth/data/sources/auth_local_source.dart';
import '../config/api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(
    this.message, {
    this.statusCode,
  });

  @override
  String toString() => message;
}

class ApiClient {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool _isRedirectingToLogin = false;

  final AuthLocalSource authLocalSource;
  final Duration timeout;
  final Duration uploadTimeout;

  const ApiClient({
    this.authLocalSource = const AuthLocalSource(),
    this.timeout = const Duration(seconds: 15),
    this.uploadTimeout = const Duration(seconds: 30),
  });

  Uri _buildUri(
    String path, {
    Map<String, String>? queryParameters,
  }) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('${ApiConfig.baseUrl}$normalizedPath');

    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    return uri.replace(queryParameters: queryParameters);
  }

  Future<Map<String, String>> _buildHeaders({
    required bool requiresAuth,
    required bool redirectOnUnauthorized,
    bool includeJsonContentType = true,
  }) async {
    final headers = <String, String>{};

    if (includeJsonContentType) {
      headers['Content-Type'] = 'application/json';
    }

    if (requiresAuth) {
      final token = await authLocalSource.getToken();

      if (token == null || token.isEmpty) {
        await _handleUnauthorized(
          redirectOnUnauthorized: redirectOnUnauthorized,
        );
        throw const ApiException(
          'Your session has expired. Please sign in again.',
          statusCode: 401,
        );
      }

      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    bool redirectOnUnauthorized = true,
    List<int> expectedStatusCodes = const [200],
    String defaultErrorMessage = 'Failed to load data.',
  }) async {
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
    );

    final response = await _send(
      () => http
          .get(
            _buildUri(path, queryParameters: queryParameters),
            headers: headers,
          )
          .timeout(timeout),
    );

    return _processResponse(
      response,
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
      expectedStatusCodes: expectedStatusCodes,
      defaultErrorMessage: defaultErrorMessage,
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    bool redirectOnUnauthorized = true,
    List<int> expectedStatusCodes = const [200, 201],
    String defaultErrorMessage = 'Request failed.',
  }) async {
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
    );

    final response = await _send(
      () => http
          .post(
            _buildUri(path, queryParameters: queryParameters),
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout),
    );

    return _processResponse(
      response,
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
      expectedStatusCodes: expectedStatusCodes,
      defaultErrorMessage: defaultErrorMessage,
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    bool redirectOnUnauthorized = true,
    List<int> expectedStatusCodes = const [200],
    String defaultErrorMessage = 'Failed to update data.',
  }) async {
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
    );

    final response = await _send(
      () => http
          .patch(
            _buildUri(path, queryParameters: queryParameters),
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout),
    );

    return _processResponse(
      response,
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
      expectedStatusCodes: expectedStatusCodes,
      defaultErrorMessage: defaultErrorMessage,
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    bool redirectOnUnauthorized = true,
    List<int> expectedStatusCodes = const [200],
    String defaultErrorMessage = 'Failed to update data.',
  }) async {
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
    );

    final response = await _send(
      () => http
          .put(
            _buildUri(path, queryParameters: queryParameters),
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout),
    );

    return _processResponse(
      response,
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
      expectedStatusCodes: expectedStatusCodes,
      defaultErrorMessage: defaultErrorMessage,
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
    bool redirectOnUnauthorized = true,
    List<int> expectedStatusCodes = const [200, 204],
    String defaultErrorMessage = 'Failed to delete data.',
  }) async {
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
    );

    final response = await _send(
      () => http
          .delete(
            _buildUri(path, queryParameters: queryParameters),
            headers: headers,
          )
          .timeout(timeout),
    );

    return _processResponse(
      response,
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
      expectedStatusCodes: expectedStatusCodes,
      defaultErrorMessage: defaultErrorMessage,
    );
  }

  Future<Map<String, dynamic>> multipartPost(
    String path, {
    String method = 'POST',
    required String fileField,
    required String filePath,
    Map<String, String>? fields,
    bool requiresAuth = true,
    bool redirectOnUnauthorized = true,
    List<int> expectedStatusCodes = const [200, 201],
    String defaultErrorMessage = 'Failed to upload file.',
  }) async {
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
      includeJsonContentType: false,
    );

    final file = File(filePath);
    if (!await file.exists()) {
      throw const ApiException('Selected file was not found.');
    }

    final request = http.MultipartRequest(method, _buildUri(path))
      ..headers.addAll(headers);

    if (fields != null && fields.isNotEmpty) {
      request.fields.addAll(fields);
    }

    final spec = await resolveMultipartFileSpec(file, filePath);

    request.files.add(
      await http.MultipartFile.fromPath(
        fileField,
        filePath,
        filename: spec.filename,
        contentType: spec.contentType,
      ),
    );

    final response = await _send(() async {
      final streamed = await request.send().timeout(uploadTimeout);
      return http.Response.fromStream(streamed).timeout(uploadTimeout);
    });

    return _processResponse(
      response,
      requiresAuth: requiresAuth,
      redirectOnUnauthorized: redirectOnUnauthorized,
      expectedStatusCodes: expectedStatusCodes,
      defaultErrorMessage: defaultErrorMessage,
    );
  }

  Future<http.Response> _send(Future<http.Response> Function() requestFn) async {
    try {
      return await requestFn();
    } on TimeoutException {
      throw const ApiException(
        'Connection timed out. Please check your internet connection and try again.',
      );
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please check your network and try again.',
      );
    } on HandshakeException {
      throw const ApiException(
        'Secure connection failed. Please try again later.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Unable to reach the server. Please check your connection and try again.',
      );
    }
  }

  Future<Map<String, dynamic>> _processResponse(
    http.Response response, {
    required bool requiresAuth,
    required bool redirectOnUnauthorized,
    required List<int> expectedStatusCodes,
    required String defaultErrorMessage,
  }) async {
    if (response.statusCode == 401 && requiresAuth) {
      await _handleUnauthorized(
        redirectOnUnauthorized: redirectOnUnauthorized,
      );

      final decoded = _tryDecodeJson(response.body);
      final message = _extractMessage(decoded) ??
          'Your session has expired. Please sign in again.';
      throw ApiException(message, statusCode: 401);
    }

    final decoded = _safeDecodeJson(response.body, response.statusCode);

    if (!expectedStatusCodes.contains(response.statusCode)) {
      final message = _extractMessage(decoded) ??
          '$defaultErrorMessage (HTTP ${response.statusCode})';
      throw ApiException(message, statusCode: response.statusCode);
    }

    if (decoded == null) {
      return <String, dynamic>{};
    }

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw ApiException(
      'Unexpected server response format (HTTP ${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  dynamic _tryDecodeJson(String rawBody) {
    final trimmed = rawBody.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(trimmed);
    } on FormatException {
      return null;
    }
  }

  dynamic _safeDecodeJson(String rawBody, int statusCode) {
    final trimmed = rawBody.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(trimmed);
    } on FormatException {
      throw ApiException(
        'Server returned an unexpected response (HTTP $statusCode). Please try again.',
        statusCode: statusCode,
      );
    }
  }

  String? _extractMessage(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final message = decoded['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  Future<void> _handleUnauthorized({
    required bool redirectOnUnauthorized,
  }) async {
    await authLocalSource.clearSession();

    if (!redirectOnUnauthorized || _isRedirectingToLogin) {
      return;
    }

    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      return;
    }

    _isRedirectingToLogin = true;
    try {
      navigator.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        _isRedirectingToLogin = false;
      });
    }
  }

  static Future<MultipartFileSpec> resolveMultipartFileSpec(
    File file,
    String filePath,
  ) async {
    final baseName = filePath.split(RegExp(r'[/\\]')).last;
    final header = await _readFileHeader(file);

    if (header.length >= 3 &&
        header[0] == 0xff &&
        header[1] == 0xd8 &&
        header[2] == 0xff) {
      return MultipartFileSpec(
        filename: _ensureExtension(baseName, const ['.jpg', '.jpeg'], '.jpg'),
        contentType: MediaType('image', 'jpeg'),
      );
    }

    if (header.length >= 8 &&
        header[0] == 0x89 &&
        header[1] == 0x50 &&
        header[2] == 0x4e &&
        header[3] == 0x47 &&
        header[4] == 0x0d &&
        header[5] == 0x0a &&
        header[6] == 0x1a &&
        header[7] == 0x0a) {
      return MultipartFileSpec(
        filename: _ensureExtension(baseName, const ['.png'], '.png'),
        contentType: MediaType('image', 'png'),
      );
    }

    if (header.length >= 5 &&
        header[0] == 0x25 &&
        header[1] == 0x50 &&
        header[2] == 0x44 &&
        header[3] == 0x46 &&
        header[4] == 0x2d) {
      return MultipartFileSpec(
        filename: _ensureExtension(baseName, const ['.pdf'], '.pdf'),
        contentType: MediaType('application', 'pdf'),
      );
    }

    final lower = baseName.toLowerCase();
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
      return MultipartFileSpec(
        filename: baseName,
        contentType: MediaType('image', 'jpeg'),
      );
    }
    if (lower.endsWith('.png')) {
      return MultipartFileSpec(
        filename: baseName,
        contentType: MediaType('image', 'png'),
      );
    }
    if (lower.endsWith('.pdf')) {
      return MultipartFileSpec(
        filename: baseName,
        contentType: MediaType('application', 'pdf'),
      );
    }

    return MultipartFileSpec(
      filename: baseName.isEmpty ? 'upload.bin' : baseName,
      contentType: null,
    );
  }

  static Future<List<int>> _readFileHeader(File file) async {
    try {
      final stream = file.openRead(0, 8);
      final bytes = <int>[];
      await for (final chunk in stream) {
        bytes.addAll(chunk);
        if (bytes.length >= 8) break;
      }
      return bytes;
    } catch (_) {
      return const [];
    }
  }

  static String _ensureExtension(
    String fileName,
    List<String> validExtensions,
    String fallbackExtension,
  ) {
    final trimmed = fileName.trim();
    if (trimmed.isEmpty) {
      return 'file$fallbackExtension';
    }
    final lower = trimmed.toLowerCase();
    for (final ext in validExtensions) {
      if (lower.endsWith(ext)) {
        final dotIdx = trimmed.lastIndexOf('.');
        return '${trimmed.substring(0, dotIdx)}$ext';
      }
    }
    final dotIdx = trimmed.lastIndexOf('.');
    final stem = dotIdx > 0 ? trimmed.substring(0, dotIdx) : trimmed;
    return '$stem$fallbackExtension';
  }
}

class MultipartFileSpec {
  final String filename;
  final MediaType? contentType;

  const MultipartFileSpec({
    required this.filename,
    required this.contentType,
  });
}
