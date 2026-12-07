// Screenshots the API Inspector (list and one call) with real calls to the
// test server's public endpoints, light and dark.
//
//   flutter drive --driver=test_driver/screenshot_driver.dart \
//     --target=integration_test/api_inspector_screens_test.dart -d <device>

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sure_app/core/config/app_config.dart';
import 'package:sure_app/core/core_providers.dart';
import 'package:sure_app/core/network/api_inspector.dart';
import 'package:sure_app/core/platform/device_caps.dart';
import 'package:sure_app/core/router/routes.dart';
import 'package:sure_app/design_system/glass/glass_lens.dart';
import 'package:sure_app/design_system/theme/app_theme.dart';
import 'package:sure_app/features/dev/presentation/api_inspector_screen.dart';

import '../test/support/mock_overrides.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('api inspector screens', (tester) async {
    final caps = await DeviceCaps.load();
    if (caps.supportsLiquidGlass) await GlassLens.preload();
    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();

    final log = ApiInspectorLog();
    final dio = Dio(
      BaseOptions(
        baseUrl: '${AppConfig.stagingBaseUrl}${AppConfig.apiBasePath}/',
      ),
    )..interceptors.add(ApiInspectorInterceptor(log));
    Future<void> call(String path, [Map<String, Object?>? q]) async {
      try {
        await dio.get<Object?>(path, queryParameters: q);
      } on DioException {
        // Errors are part of what the screen shows.
      }
    }

    await tester.runAsync(() async {
      await call('home');
      await call('products', {'limit': 5});
      await call('brands');
      await call('rewards/home'); // 401 without a token
      await call('stores');
    });

    for (final dark in [false, true]) {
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
          key: ValueKey(dark),
          overrides: [
            ...mockOverrides(),
            deviceCapsProvider.overrideWithValue(caps),
            apiInspectorLogProvider.overrideWithValue(log),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final m = dark ? 'dark' : 'light';
      await binding.takeScreenshot('inspector_list_$m');

      // The products call: a JSON list response.
      final products = log.calls.firstWhere((c) => c.shortPath == '/products');
      router.push(AppRoutes.apiInspectorCall(products.id));
      await tester.pumpAndSettle();
      await binding.takeScreenshot('inspector_call_$m');

      await tester.tap(find.text('Request'));
      await tester.pumpAndSettle();
      await binding.takeScreenshot('inspector_request_$m');

      router.pop();
      await tester.pumpAndSettle();
      final failed = log.calls.firstWhere((c) => c.isError);
      router.push(AppRoutes.apiInspectorCall(failed.id));
      await tester.pumpAndSettle();
      await binding.takeScreenshot('inspector_error_$m');
    }
  });
}
