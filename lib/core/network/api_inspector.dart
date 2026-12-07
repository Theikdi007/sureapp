import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// One HTTP call as the API inspector shows it. Bodies are kept as dio
/// hands them over (decoded JSON, text, or a multipart description) and
/// redacted only when shown or copied, see [ApiRedact].
class ApiCall {
  ApiCall({
    required this.id,
    required this.method,
    required this.uri,
    required this.startedAt,
    required this.requestHeaders,
    this.requestBody,
  });

  final int id;
  final String method;
  final Uri uri;

  /// UTC.
  final DateTime startedAt;
  final Map<String, String> requestHeaders;
  final Object? requestBody;

  int? statusCode;
  Map<String, String> responseHeaders = const {};
  Object? responseBody;
  Duration? duration;

  /// Network or timeout failure with no HTTP status (e.g. offline).
  String? failure;

  bool get pending => statusCode == null && failure == null;
  bool get ok => statusCode != null && statusCode! >= 200 && statusCode! < 300;
  bool get isError => !pending && !ok;

  /// The API's problem `code` (e.g. `mobile.unauthenticated`) when the
  /// error body has one.
  String? get problemCode {
    final b = responseBody;
    if (b is Map && b['code'] is String) return b['code'] as String;
    return null;
  }

  /// Path under the API root, e.g. `/rewards/143`.
  String get shortPath {
    const root = '/api/mobile/v1';
    final p = uri.path;
    return p.startsWith(root) ? p.substring(root.length) : p;
  }

  /// Response size in bytes, from Content-Length or the encoded body.
  int? get responseBytes {
    final len = int.tryParse(responseHeaders['content-length'] ?? '');
    if (len != null) return len;
    final b = responseBody;
    if (b == null) return null;
    if (b is String) return utf8.encode(b).length;
    try {
      return utf8.encode(jsonEncode(b)).length;
    } on Object {
      return null;
    }
  }
}

/// The last [capacity] calls, newest first. In memory only: nothing is
/// written to disk, and it is empty again after a restart.
class ApiInspectorLog extends ChangeNotifier {
  static const capacity = 200;

  final List<ApiCall> _calls = [];
  int _nextId = 1;

  List<ApiCall> get calls => List.unmodifiable(_calls);

  ApiCall? byId(int id) {
    for (final c in _calls) {
      if (c.id == id) return c;
    }
    return null;
  }

  ApiCall _start(RequestOptions o) {
    final call = ApiCall(
      id: _nextId++,
      method: o.method.toUpperCase(),
      uri: o.uri,
      startedAt: DateTime.now().toUtc(),
      requestHeaders: {
        for (final e in o.headers.entries) e.key: '${e.value}',
        if (o.contentType != null && !o.headers.containsKey('content-type'))
          'content-type': o.contentType!,
      },
      requestBody: _describeBody(o.data),
    );
    _calls.insert(0, call);
    if (_calls.length > capacity) _calls.removeRange(capacity, _calls.length);
    notifyListeners();
    return call;
  }

  void _finish(ApiCall call, {Response<Object?>? response, String? failure}) {
    call.duration = DateTime.now().toUtc().difference(call.startedAt);
    if (response != null) {
      call.statusCode = response.statusCode;
      call.responseHeaders = {
        for (final e in response.headers.map.entries) e.key: e.value.join(', '),
      };
      call.responseBody = response.data;
    }
    call.failure = response == null ? (failure ?? 'No response') : null;
    notifyListeners();
  }

  void clear() {
    _calls.clear();
    notifyListeners();
  }

  static Object? _describeBody(Object? data) {
    if (data is FormData) {
      return {
        for (final f in data.fields) f.key: f.value,
        for (final f in data.files)
          f.key: '<file ${f.value.filename ?? ''} · ${f.value.length} bytes>',
      };
    }
    if (data is Stream || data is List<int>) return '<binary>';
    return data;
  }
}

/// Feeds [ApiInspectorLog]. Added to every dio client, so token refreshes
/// show too; a call retried after a refresh shows as a second entry.
class ApiInspectorInterceptor extends Interceptor {
  ApiInspectorInterceptor(this.log);

  final ApiInspectorLog log;

  static const _key = 'apiInspector.call';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_key] = log._start(options);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final call = response.requestOptions.extra[_key];
    if (call is ApiCall) log._finish(call, response: response);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final call = err.requestOptions.extra[_key];
    if (call is ApiCall) {
      log._finish(
        call,
        response: err.response,
        failure: switch (err.type) {
          DioExceptionType.connectionTimeout => 'Connection timed out',
          DioExceptionType.sendTimeout => 'Send timed out',
          DioExceptionType.receiveTimeout => 'Response timed out',
          DioExceptionType.connectionError => 'No connection',
          DioExceptionType.cancel => 'Cancelled',
          DioExceptionType.badCertificate => 'Bad certificate',
          _ => err.message ?? err.type.name,
        },
      );
    }
    handler.next(err);
  }
}

/// Hides secrets in what the inspector shows or copies: tokens, PINs,
/// passwords and OTP codes. Screenshots and copied cURL commands get
/// shared, so this is never optional.
abstract final class ApiRedact {
  static const mask = '••••••';

  static final _secretKey = RegExp(
    r'^(authorization|cookie|set-cookie|password|currentpassword|'
    r'newpassword|pin|otp|accesstoken|refreshtoken|token|idtoken)$',
    caseSensitive: false,
  );

  static bool isSecret(String key) => _secretKey.hasMatch(key);

  static Map<String, String> headers(Map<String, String> h) => {
    for (final e in h.entries)
      e.key: isSecret(e.key) ? _maskHeader(e.value) : e.value,
  };

  /// Keeps the scheme ("Bearer") so it's clear what was sent.
  static String _maskHeader(String v) {
    final space = v.indexOf(' ');
    return space > 0 ? '${v.substring(0, space)} $mask' : mask;
  }

  static Object? body(Object? b) {
    if (b is Map) {
      return {
        for (final e in b.entries)
          '${e.key}': isSecret('${e.key}') && e.value != null
              ? mask
              : body(e.value),
      };
    }
    if (b is List) return [for (final v in b) body(v)];
    if (b is String) {
      final t = b.trimLeft();
      if (t.startsWith('{') || t.startsWith('[')) {
        try {
          return body(jsonDecode(b));
        } on FormatException {
          return b;
        }
      }
    }
    return b;
  }

  static String pretty(Object? b) {
    final r = body(b);
    if (r == null) return '';
    if (r is String) return r;
    return const JsonEncoder.withIndent('  ').convert(r);
  }

  static Uri uri(Uri u) => u.queryParameters.keys.any(isSecret)
      ? u.replace(
          queryParameters: {
            for (final e in u.queryParameters.entries)
              e.key: isSecret(e.key) ? mask : e.value,
          },
        )
      : u;

  /// A runnable command with secrets masked.
  static String curl(ApiCall c) {
    String q(String s) => "'${s.replaceAll("'", r"'\''")}'";
    final b = StringBuffer('curl -X ${c.method} ${q('${uri(c.uri)}')}');
    for (final e in headers(c.requestHeaders).entries) {
      b.write(' \\\n  -H ${q('${e.key}: ${e.value}')}');
    }
    final body = c.requestBody;
    if (body != null) {
      final data = body is String ? body : jsonEncode(ApiRedact.body(body));
      b.write(' \\\n  --data ${q(data)}');
    }
    return b.toString();
  }
}

/// Whether this build has the inspector: debug builds and the staging
/// flavor (test server). Never in a prod release.
bool apiInspectorAllowed({required bool staging}) => kDebugMode || staging;
