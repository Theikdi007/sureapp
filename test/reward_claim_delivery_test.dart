import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sure_app/core/core_providers.dart';
import 'package:sure_app/core/network/interceptors.dart';
import 'package:sure_app/core/platform/device_caps.dart';
import 'package:sure_app/design_system/theme/app_theme.dart';
import 'package:sure_app/features/home/data/home_dtos.dart';
import 'package:sure_app/features/rewards/data/rewards_dtos.dart';
import 'package:sure_app/features/rewards/data/rewards_repository.dart';
import 'package:sure_app/features/rewards/presentation/reward_detail_screen.dart';

import 'support/mock_overrides.dart';

const _caps = DeviceCaps(
  platform: 'ios',
  osMajorVersion: 18,
  deviceName: 'test',
  appVersion: '1.0.0',
  isLowRamDevice: false,
  reduceTransparency: true,
);

/// Wraps [MockRewardsRepository] to simulate a backend echoing a non-'delivery'
/// method string on delivery claims (e.g. 'shop' or 'Delivery').
class _MismatchedMethodRewardsRepo extends MockRewardsRepository {
  _MismatchedMethodRewardsRepo({required this.echoedMethod})
    : super(latency: Duration.zero);

  final String echoedMethod;

  @override
  Future<RewardClaimDto> claim(
    String id, {
    required String method,
    String? shopCode,
    String? addressId,
    required IdempotencyKey key,
  }) async {
    final res = await super.claim(
      id,
      method: method,
      shopCode: shopCode,
      addressId: addressId,
      key: key,
    );
    return res.copyWith(method: echoedMethod);
  }
}

void main() {
  setUp(() {
    MockAddressBook.reset();
    FlutterSecureStorage.setMockInitialValues({
      'auth.access_token': 'access',
      'auth.refresh_token': 'refresh',
      'auth.member': jsonEncode({
        'memberId': 'm1',
        'name': 'Demo',
        'phone': MockAuthRepository.demoPhone,
        'phoneDisplay': '09 776 234 118',
        'tier': 'classic',
        'tierLabel': 'Classic',
      }),
    });
  });

  tearDown(MockAddressBook.reset);

  Future<void> pumpRewardDetail(
    WidgetTester tester, {
    RewardsRepository? rewards,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...mockOverrides(rewards: rewards),
          deviceCapsProvider.overrideWithValue(_caps),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const RewardDetailScreen(id: 'rw5'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openDeliverToSheet(WidgetTester tester) async {
    await tester.tap(find.text('Claim Now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deliver to me'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Deliver to'), findsOneWidget);
  }

  testWidgets(
    'long address list scrolls and keeps Deliver here button reachable',
    (tester) async {
      MockAddressBook.items
        ..clear()
        ..addAll([
          for (var i = 1; i <= 10; i++)
            AddressDto(
              id: 'addr-$i',
              label: 'Address $i',
              recipientName: 'Thiri Aung',
              recipientPhone: '09776234118',
              line1: 'No. $i, Pyay Road',
              township: 'Hlaing',
              city: 'Yangon',
              isDefault: i == 1,
              shortLabel: 'Hlaing, Yangon',
              fullText: 'No. $i, Pyay Road, Hlaing, Yangon',
            ),
        ]);

      await pumpRewardDetail(tester);
      await openDeliverToSheet(tester);

      // Deliver here button is visible and within the viewport despite 10 items.
      final deliverBtn = find.text('Deliver here');
      expect(deliverBtn, findsOneWidget);
      final btnRect = tester.getRect(deliverBtn);
      final screenSize = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(btnRect.bottom, lessThanOrEqualTo(screenSize.height));

      // The list can be scrolled to reach the last address.
      await tester.scrollUntilVisible(
        find.text('Address 10'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Address 10'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'empty address list shows empty state and Add an address button',
    (tester) async {
      MockAddressBook.items.clear();

      await pumpRewardDetail(tester);
      await openDeliverToSheet(tester);

      expect(find.text('No saved addresses'), findsOneWidget);
      expect(find.text('Add an address'), findsOneWidget);
      expect(find.text('Deliver here'), findsNothing);

      // Tapping Add an address opens the Add New Address sheet.
      await tester.tap(find.text('Add an address'));
      await tester.pumpAndSettle();
      expect(find.text('Add New Address'), findsOneWidget);
    },
  );

  testWidgets(
    'delivery claim shows On its way to you after PIN confirm even if API echoes another method',
    (tester) async {
      await pumpRewardDetail(
        tester,
        rewards: _MismatchedMethodRewardsRepo(echoedMethod: 'shop'),
      );
      await openDeliverToSheet(tester);

      await tester.tap(find.text('Deliver here'));
      await tester.pumpAndSettle();

      // Confirm with PIN.
      expect(find.text('Confirm with your PIN'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        MockAuthRepository.demoPassword,
      );
      await tester.pump();
      await tester.tap(find.text('Claim'));
      await tester.pumpAndSettle();

      // Result sheet shows "On its way to you" and the selected address.
      expect(find.text('On its way to you'), findsOneWidget);
      expect(find.textContaining('Home'), findsOneWidget);
    },
  );
}
