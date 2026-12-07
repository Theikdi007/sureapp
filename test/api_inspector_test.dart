import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sure_app/core/core_providers.dart';
import 'package:sure_app/core/network/api_inspector.dart';
import 'package:sure_app/core/platform/device_caps.dart';
import 'package:sure_app/core/router/routes.dart';
import 'package:sure_app/design_system/theme/app_theme.dart';
import 'package:sure_app/features/dev/presentation/api_inspector_screen.dart';

import 'support/mock_overrides.dart';

/// Answers every request locally: 200 with JSON, or 401 for `/fail`.
class _FakeAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.endsWith('fail')) {
      return ResponseBody.fromString(
        '{"code":"mobile.unauthenticated","title":"Sign in again"}',
        401,
        headers: {
          'content-type': ['application/json'],
        },
      );
    }
    return ResponseBody.fromString(
      '{"id":"143","title":"New Mobile Engraving","cost":10,'
      '"accessToken":"secret-token","tags":["a","b"]}',
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(ApiInspectorLog log) =>
    Dio(BaseOptions(baseUrl: 'https://x.test/api/mobile/v1/'))
      ..httpClientAdapter = _FakeAdapter()
      ..interceptors.add(ApiInspectorInterceptor(log));

void main() {
  test('records requests and responses, newest first', () async {
    final log = ApiInspectorLog();
    final dio = _dio(log);
    await dio.get<Object?>('rewards/143', queryParameters: {'limit': 20});
    await expectLater(
      dio.post<Object?>('fail', data: {'phone': '09', 'password': '123456'}),
      throwsA(isA<DioException>()),
    );

    expect(log.calls, hasLength(2));
    final failed = log.calls.first;
    expect(failed.method, 'POST');
    expect(failed.statusCode, 401);
    expect(failed.isError, isTrue);
    expect(failed.problemCode, 'mobile.unauthenticated');

    final ok = log.calls.last;
    expect(ok.shortPath, '/rewards/143');
    expect(ok.uri.queryParameters['limit'], '20');
    expect(ok.ok, isTrue);
    expect(ok.duration, isNotNull);
    expect((ok.responseBody! as Map)['title'], 'New Mobile Engraving');
  });

  test('never shows secrets', () {
    final body = ApiRedact.pretty({
      'phone': '09443727617',
      'password': '123456',
      'nested': {'refreshToken': 'r', 'pin': '111111'},
    });
    expect(body, contains('09443727617'));
    expect(body, isNot(contains('123456')));
    expect(body, isNot(contains('111111')));
    expect(body, isNot(contains('"r"')));

    expect(
      ApiRedact.headers({'Authorization': 'Bearer abc.def'})['Authorization'],
      'Bearer ${ApiRedact.mask}',
    );

    final call = ApiCall(
      id: 1,
      method: 'POST',
      uri: Uri.parse('https://x.test/api/mobile/v1/auth/login'),
      startedAt: DateTime.utc(2026),
      requestHeaders: {'authorization': 'Bearer abc'},
      requestBody: {'password': '123456'},
    );
    final curl = ApiRedact.curl(call);
    expect(curl, startsWith("curl -X POST 'https://x.test/"));
    expect(curl, isNot(contains('123456')));
    expect(curl, isNot(contains('abc')));
  });

  test('keeps only the last calls', () async {
    final log = ApiInspectorLog();
    final dio = _dio(log);
    for (var i = 0; i < ApiInspectorLog.capacity + 5; i++) {
      await dio.get<Object?>('ping');
    }
    expect(log.calls, hasLength(ApiInspectorLog.capacity));
  });

  testWidgets('list → detail shows the response as a tree', (tester) async {
    final log = ApiInspectorLog();
    // Real I/O: dio's timers don't run under the test's fake clock.
    await tester.runAsync(() => _dio(log).get<Object?>('rewards/143'));

    final router = GoRouter(
      initialLocation: AppRoutes.apiInspector,
      routes: [
        GoRoute(
          path: AppRoutes.apiInspector,
          builder: (_, _) => const ApiInspectorScreen(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (_, s) =>
                  ApiCallScreen(id: int.parse(s.pathParameters['id']!)),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...mockOverrides(),
          deviceCapsProvider.overrideWithValue(
            const DeviceCaps(
              platform: 'ios',
              osMajorVersion: 18,
              deviceName: 'test',
              appVersion: '1.0.0',
              isLowRamDevice: false,
              reduceTransparency: true,
            ),
          ),
          apiInspectorLogProvider.overrideWithValue(log),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('/rewards/143'), findsOneWidget);
    expect(find.text('200'), findsOneWidget);

    await tester.tap(find.text('/rewards/143'));
    await tester.pumpAndSettle();

    expect(find.text('GET /rewards/143'), findsOneWidget);
    expect(find.text('200 OK'), findsWidgets);
    // Tree: keys and typed values, secrets masked.
    expect(
      find.textContaining('"New Mobile Engraving"', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('secret-token', findRichText: true),
      findsNothing,
    );
    expect(
      find.textContaining(ApiRedact.mask, findRichText: true),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
