import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sure_app/features/auth/data/auth_repository.dart';
import 'package:sure_app/features/auth/presentation/auth_providers.dart';
import 'package:sure_app/features/catalog/presentation/shop_state.dart';
import 'package:sure_app/features/cart/presentation/location_sheet.dart';
import 'package:sure_app/features/home/data/home_dtos.dart';
import 'package:sure_app/features/profile/data/profile_repository.dart';
import 'package:sure_app/features/profile/presentation/profile_providers.dart';

import 'support/mock_overrides.dart';

/// Counts the member calls that need a token.
class _CountingProfile extends MockProfileRepository {
  _CountingProfile() : super(latency: Duration.zero);

  int calls = 0;

  @override
  Future<ProfileDto> me() {
    calls++;
    return super.me();
  }

  @override
  Future<PreferencesDto> preferences() {
    calls++;
    return super.preferences();
  }

  @override
  Future<List<AddressDto>> addresses() {
    calls++;
    return super.addresses();
  }
}

void _signedInAs(String memberId) =>
    FlutterSecureStorage.setMockInitialValues({
      'auth.access_token': 'a',
      'auth.refresh_token': 'r',
      'auth.member': jsonEncode({
        'memberId': memberId,
        'name': 'Ko Ko',
        'phone': '09443727617',
        'phoneDisplay': '09 443 727 617',
        'tier': 'classic',
        'tierLabel': 'Classic',
      }),
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('signing out loads no member data (no token: 401s)', () async {
    _signedInAs('m1');
    final profile = _CountingProfile();
    final container = ProviderContainer(
      overrides: mockOverrides(profile: profile),
    );
    addTearDown(container.dispose);
    // What the Profile screen and bag button keep alive.
    container
      ..listen(profileProvider, (_, _) {})
      ..listen(preferencesProvider, (_, _) {})
      ..listen(bagProvider, (_, _) {})
      ..listen(deliveryAddressProvider, (_, _) {});
    await container.read(sessionProvider.future);
    await container.read(profileProvider.future);
    await container.read(preferencesProvider.future);
    await container.read(bagProvider.future);
    await Future<void>.delayed(Duration.zero);

    final before = profile.calls;
    await container.read(sessionProvider.notifier).signOut();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(profile.calls, before);
    expect(container.read(bagProvider).isLoading, isTrue);
  });

  test("signing in as someone else drops the last member's data", () async {
    FlutterSecureStorage.setMockInitialValues({
      'auth.access_token': 'a',
      'auth.refresh_token': 'r',
      'auth.member': jsonEncode({
        'memberId': 'someone-else',
        'name': 'Ko Ko',
        'phone': '09443727617',
        'phoneDisplay': '09 443 727 617',
        'tier': 'classic',
        'tierLabel': 'Classic',
      }),
    });
    final container = ProviderContainer(overrides: mockOverrides());
    addTearDown(container.dispose);
    // Keep them alive the way screens do.
    container
      ..listen(shopCountsProvider, (_, _) {})
      ..listen(wishedProductsProvider, (_, _) {});
    await container.read(sessionProvider.future);

    container
        .read(shopCountsProvider.notifier)
        .seed(const HomeCountsDto(unreadNotifications: 10, wishlist: 3));
    container.read(wishedProductsProvider.notifier).state = {'p1': true};

    await container.read(sessionProvider.notifier).signOut();
    expect(container.read(shopCountsProvider).unreadNotifications, 0);

    final tokens = await container
        .read(authRepositoryProvider)
        .login(
          phone: MockAuthRepository.demoPhone,
          password: MockAuthRepository.demoPassword,
        );
    await container.read(sessionProvider.notifier).signIn(tokens);

    expect(container.read(shopCountsProvider).unreadNotifications, 0);
    expect(container.read(shopCountsProvider).wishlist, 0);
    expect(container.read(wishedProductsProvider), isEmpty);
  });
}
