import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sure_app/core/core_providers.dart';
import 'package:sure_app/core/platform/device_caps.dart';
import 'package:sure_app/design_system/theme/app_theme.dart';
import 'package:sure_app/features/auth/presentation/pin_confirm.dart';

import 'support/mock_overrides.dart';

const _caps = DeviceCaps(
  platform: 'ios',
  osMajorVersion: 18,
  deviceName: 'test',
  appVersion: '1.0.0',
  isLowRamDevice: false,
  reduceTransparency: true,
);

void main() {
  late bool? result;

  Future<ProviderContainer> pump(WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'auth.access_token': 'old-access',
      'auth.refresh_token': 'old-refresh',
      'auth.member': jsonEncode({
        'memberId': 'm1',
        'name': 'Demo',
        'phone': MockAuthRepository.demoPhone,
        'phoneDisplay': '09 776 234 118',
        'tier': 'classic',
        'tierLabel': 'Classic',
      }),
    });
    result = null;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...mockOverrides(),
          deviceCapsProvider.overrideWithValue(_caps),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async => result = await confirmWithPin(
                    context,
                    title: 'Confirm with your PIN',
                    message: 'Send 100 points to Ko Ko.',
                    confirmLabel: 'Send points',
                  ),
                  child: const Text('go'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.text('go')));
  }

  testWidgets('wrong PIN stays open with an error', (tester) async {
    await pump(tester);
    expect(find.text('Send 100 points to Ko Ko.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nope');
    await tester.pump(); // the button enables on the next frame
    await tester.tap(find.text('Send points'));
    await tester.pumpAndSettle();

    expect(find.text("That PIN isn't right. Try again."), findsOneWidget);
    expect(find.text('Send 100 points to Ko Ko.'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('right PIN confirms and keeps the fresh tokens', (tester) async {
    final container = await pump(tester);

    await tester.enterText(
      find.byType(TextField),
      MockAuthRepository.demoPassword,
    );
    await tester.pump();
    await tester.tap(find.text('Send points'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(find.text('Send 100 points to Ko Ko.'), findsNothing);
    final tokens = await container.read(tokenStorageProvider).read();
    expect(tokens!.accessToken, isNot('old-access'));
  });

  testWidgets('closing the sheet cancels', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });
}
