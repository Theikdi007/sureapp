import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../design_system/components/list_layout.dart';
import '../../../design_system/components/page_scaffold.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/sheet_components.dart';
import '../../../design_system/components/sure_toast.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../../core/core_providers.dart';
import '../../../core/settings/theme_setting.dart';
import '../../auth/presentation/app_lock.dart';
import '../../auth/presentation/app_lock_screen.dart' show LockMethodText;
import '../../auth/presentation/auth_providers.dart';
import '../../kyc/presentation/kyc_state.dart';
import '../../loyalty/data/loyalty_repository.dart';
import '../../orders/data/order_dtos.dart' show HomeSetupBookingStatus;
import '../../orders/presentation/orders_screen.dart';
import '../../repairs/data/repairs_repository.dart';
import '../../repairs/presentation/repairs_screen.dart' show LoadingBlock;
import '../data/profile_repository.dart';
import 'profile_providers.dart';
import 'profile_widgets.dart';

/// Profile tab (prototype `PROFILE`): member header, Shopping Points,
/// loyalty actions, settings and log out.
///
/// Calls `GET me`, `GET loyalty/summary`, `GET home-setup/bookings`,
/// `GET repairs`, `GET payment-methods`, `PATCH me/preferences`.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x730A140F),
      builder: (ctx) {
        final c = ctx.colors;
        return Dialog(
          backgroundColor: c.raised,
          shape: RoundedRectangleBorder(
            borderRadius: SureRadius.all(SureRadius.xl),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0x1AE22C2C),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEE2E2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        LucideIcons.logOut,
                        size: 24,
                        color: Color(0xFFC82828),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Log out of Sure?',
                    textAlign: TextAlign.center,
                    style: SureTypography.style(
                      size: 20,
                      weight: SureTypography.bold,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "You'll need your phone number and password to sign back "
                    'in. Your cart, points and orders stay safe.',
                    textAlign: TextAlign.center,
                    style: SureTypography.style(
                      size: 13,
                      height: 19 / 13,
                      color: c.inkFaded,
                    ),
                  ),
                  const SizedBox(height: 18),
                  PressScale(
                    scale: 0.98,
                    onTap: () => Navigator.pop(ctx, true),
                    child: Container(
                      width: double.infinity,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626),
                        borderRadius: SureRadius.all(SureRadius.pill),
                      ),
                      child: Text(
                        'Log out',
                        style: SureTypography.style(
                          size: 15,
                          weight: SureTypography.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  PressScale(
                    scale: 0.98,
                    onTap: () => Navigator.pop(ctx, false),
                    child: Container(
                      width: double.infinity,
                      height: 44,
                      alignment: Alignment.center,
                      child: Text(
                        'Cancel',
                        style: SureTypography.style(
                          size: 15,
                          weight: FontWeight.w600,
                          color: c.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (ok != true || !mounted) return;
    setState(() => _signingOut = true);
    await ref.read(sessionProvider.notifier).signOut();
  }

  Future<void> _setPush(bool on) async {
    try {
      await ref.read(preferencesProvider.notifier).setPush(on);
    } on Object catch (e) {
      if (!mounted) return;
      SureToast.show(
        context,
        e is ApiException ? e.userMessage : "Couldn't change that. Try again.",
        icon: LucideIcons.circleAlert,
        color: SureToastColor.critical,
      );
    }
  }

  Future<void> _setAppLock(bool on) async {
    final result = await ref.read(appLockProvider.notifier).setEnabled(on);
    if (!mounted) return;
    final ios = ref.read(deviceCapsProvider).isIOS;
    final method = ref.read(appLockProvider).method.name(ios: ios);
    switch (result) {
      case AppLockChange.done:
        SureToast.show(
          context,
          on ? 'App Lock on — $method' : 'App Lock turned off',
          icon: on ? LucideIcons.lock : LucideIcons.lockOpen,
          color: on ? SureToastColor.positive : SureToastColor.primary,
        );
      case AppLockChange.unavailable:
        SureToast.show(
          context,
          'Set up a screen lock, Face ID or fingerprint on your phone first',
          icon: LucideIcons.lock,
          color: SureToastColor.neutral,
        );
      case AppLockChange.cancelled:
        break;
    }
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(profileProvider)
      ..invalidate(loyaltySummaryProvider)
      ..invalidate(preferencesProvider)
      ..invalidate(paymentMethodsProvider)
      ..invalidate(homeSetupBookingsProvider)
      ..invalidate(repairListProvider);
    await Future.wait([
      ref.read(profileProvider.future),
      ref.read(loyaltySummaryProvider.future),
    ]).catchError((_) => const <Object>[]);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return PageScaffold(
      title: 'Profile',
      // Prototype: no page header; the member header comes first.
      showHeader: false,
      headerGap: 20,
      showBack: false,
      maxContentWidth: 720,
      onRefresh: _refresh,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: PageScaffold.sidePadding,
          ),
          sliver: SliverList.list(
            children: [
              switch (profile) {
                AsyncData(:final value) => _ProfileHeader(profile: value),
                AsyncError(:final error) when !profile.isLoading => EmptyState(
                  icon: LucideIcons.userX,
                  title: "Couldn't load your profile",
                  description: error is ApiException ? error.userMessage : null,
                  action: SureLink(
                    'Try again',
                    onTap: () => ref.invalidate(profileProvider),
                  ),
                ),
                _ => const LoadingBlock(height: 72),
              },
              const SizedBox(height: SureSpace.x5),
              const _KycBannerCard(),
              const SizedBox(height: SureSpace.x5),
              _SettingsList(onPush: _setPush, onAppLock: _setAppLock),
              const SizedBox(height: SureSpace.x5),
              PressScale(
                scale: 0.98,
                onTap: _signingOut ? null : _signOut,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xFF2B181A)
                        : const Color(0xFFFEF2F2),
                    borderRadius: SureRadius.all(SureRadius.pill),
                    border: Border.all(
                      color: const Color(0xFFE22C2C).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_signingOut)
                        const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFC82828),
                          ),
                        )
                      else ...[
                        const Icon(
                          LucideIcons.logOut,
                          size: 18,
                          color: Color(0xFFC82828),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Log out',
                          style: SureTypography.style(
                            size: 15,
                            weight: SureTypography.bold,
                            color: const Color(0xFFC82828),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: SureSpace.x3),
              Builder(
                builder: (context) {
                  final caps = ref.watch(deviceCapsProvider);
                  final build = caps.buildNumber.isEmpty
                      ? ''
                      : ' (${caps.buildNumber})';
                  return Text(
                    'Version ${caps.appVersion}$build',
                    textAlign: TextAlign.center,
                    style: SureTypography.style(
                      size: 12,
                      color: c.inkFaded,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Design system `ProfileHeader`: avatar, featured-3 name, body-3 meta,
/// edit button.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final ProfileDto profile;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = profile;
    final meta = [
      '${p.tierLabel} Member',
      if (p.memberSinceYear case final y?) 'Since $y',
    ].join(' · ');
    return Row(
      children: [
        MemberAvatar(name: p.name, photoUrl: p.photoUrl),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.name.isEmpty ? 'Sure member' : p.name,
                style: SureText.featured3().copyWith(color: c.ink),
              ),
              Text(meta, style: SureText.body3().copyWith(color: c.inkFaded)),
              if (p.birthdayToday)
                Text(
                  'Happy birthday! 🎉',
                  style: SureText.caption1(SureTypography.medium)
                      .copyWith(color: c.primaryInk),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Account Verification (KYC) status card from `Sure App Final.html`.
class _KycBannerCard extends ConsumerWidget {
  const _KycBannerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final kyc = ref.watch(kycProvider);
    final (
      Gradient? grad,
      Color bg,
      Color? border,
      Color iconBg,
      Color iconFg,
      IconData icon,
      String pill,
      Color pillBg,
      Color pillFg,
      String sub,
      String route,
    ) = switch (kyc.status) {
      KycStatus.none => (
        dark
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFFAEC), Color(0xFFFFF0CD)],
              ),
        dark ? const Color(0xFF282214) : const Color(0xFFFFFAEC),
        const Color(0x40EE9A00),
        dark ? c.raised : Colors.white,
        const Color(0xFFBA7800),
        LucideIcons.shieldAlert,
        'Not verified',
        dark ? c.raised : Colors.white,
        const Color(0xFFBA7800),
        'Verify once to unlock full points, transfers & services',
        AppRoutes.kycIntro,
      ),
      KycStatus.pending => (
        null,
        dark ? const Color(0xFF282214) : const Color(0xFFFFFAEE),
        const Color(0x40EE9A00),
        dark ? const Color(0xFF3A2F16) : const Color(0xFFFFF3D8),
        const Color(0xFFBA7800),
        LucideIcons.hourglass,
        'Under review',
        dark ? const Color(0xFF3A2F16) : const Color(0xFFFFF3D8),
        const Color(0xFFBA7800),
        "We're checking your details, usually within 24 hours",
        AppRoutes.kycStatus,
      ),
      KycStatus.verified => (
        dark
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF2FCE6), Color(0xFFD6F5B2)],
              ),
        dark ? const Color(0xFF17271E) : const Color(0xFFF2FCE6),
        null,
        SureBrand.darkGreen,
        SureBrand.neon,
        LucideIcons.badgeCheck,
        'Verified',
        SureBrand.darkGreen,
        SureBrand.neon,
        'Your identity is confirmed. All features unlocked',
        AppRoutes.kycStatus,
      ),
      KycStatus.rejected => (
        null,
        dark ? const Color(0xFF2B181A) : const Color(0xFFFEF2F2),
        const Color(0x40E22C2C),
        dark ? c.raised : Colors.white,
        const Color(0xFFC82828),
        LucideIcons.shieldX,
        'Action needed',
        dark ? c.raised : Colors.white,
        const Color(0xFFC82828),
        "We couldn't verify you. Tap to try again",
        AppRoutes.kycStatus,
      ),
    };

    return PressScale(
      scale: 0.985,
      semanticLabel: 'Account Verification, $pill',
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: grad == null ? bg : null,
          gradient: grad,
          borderRadius: SureRadius.all(SureRadius.larger),
          border: border != null ? Border.all(color: border) : null,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: SureRadius.all(14),
              ),
              child: Icon(icon, size: 22, color: iconFg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Account Verification',
                        style: SureTypography.style(
                          size: 15,
                          weight: SureTypography.bold,
                          color: c.ink,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: SureRadius.all(SureRadius.pill),
                        ),
                        child: Text(
                          pill,
                          style: SureTypography.style(
                            size: 10.5,
                            weight: SureTypography.bold,
                            color: pillFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: SureTypography.style(
                      size: 12,
                      height: 17 / 12,
                      color: c.inkFaded,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(LucideIcons.chevronRight, size: 16, color: c.inkFaded),
          ],
        ),
      ),
    );
  }
}

class _SettingsList extends ConsumerWidget {
  const _SettingsList({required this.onPush, required this.onAppLock});

  final ValueChanged<bool> onPush;
  final ValueChanged<bool> onAppLock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider).value;
    final payments = ref.watch(paymentMethodsProvider).value;
    final visits = ref.watch(homeSetupBookingsProvider).value;
    final repairs = ref.watch(repairListProvider).value;

    final defaultPay = payments?.where((p) => p.isDefault).firstOrNull;
    final upcoming = visits?.where((b) => b.isScheduled).length ?? 0;
    final activeRepairs = repairs?.where((r) => r.active).length ?? 0;
    final services = [
      if (upcoming > 0)
        '$upcoming upcoming home ${upcoming == 1 ? 'visit' : 'visits'}',
      if (activeRepairs > 0)
        '$activeRepairs ${activeRepairs == 1 ? 'repair' : 'repairs'}',
    ];
    final push = prefs?.pushEnabled;
    final lock = ref.watch(appLockProvider);
    final ios = ref.watch(deviceCapsProvider).isIOS;
    final theme = ref.watch(themeSettingProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;

    final c = context.colors;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.raised,
        borderRadius: SureRadius.all(SureRadius.xl),
        border: Border.all(color: c.boxBorder),
      ),
      child: Column(
        children: [
          // Green gradient Settings header banner from `Sure App Final.html`
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dark
                    ? const [Color(0xFF1A2C23), Color(0xFF14241C)]
                    : const [Color(0xFFF2FCE6), Color(0xFFD6F5B2)],
              ),
              border: Border(
                bottom: BorderSide(
                  color: const Color(0xFF73D755).withValues(alpha: 0.3),
                ),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -18,
                  top: -18,
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: SureBrand.neon.withValues(
                        alpha: dark ? 0.14 : 0.35,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: SureBrand.darkGreen,
                          borderRadius: SureRadius.all(14),
                        ),
                        child: const Icon(
                          LucideIcons.settings,
                          size: 22,
                          color: SureBrand.neon,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Settings',
                              style: SureTypography.style(
                                size: 18,
                                height: 24 / 18,
                                weight: SureTypography.bold,
                                color: dark ? Colors.white : SureBrand.darkGreen,
                              ),
                            ),
                            Text(
                              'Account, notifications & app preferences',
                              style: SureTypography.style(
                                size: 12,
                                color: dark
                                    ? Colors.white.withValues(alpha: 0.72)
                                    : SureBrand.darkGreen
                                          .withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ListGroup(
            bordered: false,
            children: [
              ListRow(
                icon: LucideIcons.user,
                title: 'Account & Security',
                subtitle: 'Name, phone, PIN and addresses',
                onTap: () => context.push(AppRoutes.account),
              ),
              ListRow(
                icon: LucideIcons.shoppingBag,
                title: 'My Cart',
                subtitle: "Items you're about to buy",
                onTap: () => context.push(AppRoutes.cart),
              ),
              ListRow(
                icon: LucideIcons.heart,
                title: 'Wishlist',
                subtitle: 'Products you saved',
                onTap: () => context.push(AppRoutes.wishlist),
              ),
              ListRow(
                icon: LucideIcons.calendarCheck,
                title: 'Scheduled Home Services',
                subtitle: services.isEmpty
                    ? 'Home setup visits and repairs'
                    : services.join(' · '),
                onTap: () {
                  ref.read(requestedOrdersTabProvider.notifier).request('setup');
                  context.go(AppRoutes.orders);
                },
              ),
              ListRow(
                icon: LucideIcons.creditCard,
                title: 'Payment',
                subtitle: defaultPay == null
                    ? 'Choose how you like to pay'
                    : '${defaultPay.title} is your default',
                onTap: () => context.push(AppRoutes.paymentMethods),
              ),
              ListRow(
                icon: LucideIcons.bell,
                title: 'Notification',
                subtitle: 'Order updates and offers',
                semanticLabel:
                    'Notification, order updates and offers, '
                    '${push == null
                        ? 'loading'
                        : push
                        ? 'on'
                        : 'off'}',
                trailing: SureSwitch(
                  value: push ?? false,
                  onChanged: push == null ? null : onPush,
                ),
                onTap: push == null ? null : () => onPush(!push),
              ),
              ListRow(
                // Prototype: the Face ID icon on iPhone.
                icon: ios || lock.method == LockMethod.face
                    ? LucideIcons.scanFace
                    : LucideIcons.fingerprint,
                title: 'App Lock',
                subtitle: lock.enabled
                    ? 'Unlock with ${lock.method.name(ios: ios)}'
                    : 'Off — tap to secure the app',
                semanticLabel: 'App Lock, ${lock.enabled ? 'on' : 'off'}',
                trailing: SureSwitch(value: lock.enabled, onChanged: onAppLock),
                onTap: () => onAppLock(!lock.enabled),
              ),
              ListRow(
                icon: LucideIcons.moon,
                title: 'Dark Mode',
                subtitle: theme == ThemeMode.system
                    ? 'Follows your phone setting'
                    : 'Easier on the eyes at night',
                semanticLabel:
                    'Dark Mode, ${dark ? 'on' : 'off'}'
                    '${theme == ThemeMode.system ? ', follows your phone' : ''}',
                trailing: SureSwitch(
                  value: dark,
                  onChanged: (v) => ref
                      .read(themeSettingProvider.notifier)
                      .set(v ? ThemeMode.dark : ThemeMode.light),
                ),
                onTap: () => _chooseTheme(context, ref, theme),
              ),
              ListRow(
                icon: LucideIcons.earth,
                title: 'Language',
                subtitle: 'English',
                // Prototype: Burmese isn't ready yet, so the row only says so.
                onTap: () => SureToast.show(
                  context,
                  'Myanmar language coming soon',
                  icon: LucideIcons.earth,
                ),
              ),
              ListRow(
                icon: LucideIcons.fileText,
                title: 'About & Legal',
                subtitle: 'Our story, terms and privacy',
                onTap: () => context.push(AppRoutes.about),
              ),
              ListRow(
                icon: LucideIcons.circleQuestionMark,
                title: 'Help and Support',
                subtitle: 'We reply in minutes',
                onTap: () => context.go(AppRoutes.support),
              ),
              // Staging and debug builds only: every API call since launch.
              if (ref.watch(apiInspectorLogProvider) case final log?)
                ListenableBuilder(
                  listenable: log,
                  builder: (context, _) {
                    final n = log.calls.length;
                    final errors = log.calls.where((c) => c.isError).length;
                    return ListRow(
                      icon: LucideIcons.activity,
                      title: 'API Inspector',
                      subtitle: [
                        '$n ${n == 1 ? 'call' : 'calls'}',
                        if (errors > 0)
                          '$errors ${errors == 1 ? 'error' : 'errors'}',
                        'test build',
                      ].join(' · '),
                      onTap: () => context.push(AppRoutes.apiInspector),
                    );
                  },
                ),
              ListRow(
                icon: LucideIcons.trash2,
                iconColor: const Color(0xFFC82828),
                title: 'Delete account',
                titleColor: const Color(0xFFC82828),
                subtitle: 'Permanently remove your account and data',
                onTap: () => context.push(AppRoutes.deleteAccount),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dark Mode row tap: light, dark or follow the phone.
Future<void> _chooseTheme(
  BuildContext context,
  WidgetRef ref,
  ThemeMode current,
) async {
  final picked = await showSureSheet<ThemeMode>(
    context,
    title: 'Appearance',
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (mode, icon, title) in const [
          (ThemeMode.system, LucideIcons.smartphone, 'Same as my phone'),
          (ThemeMode.light, LucideIcons.sun, 'Light'),
          (ThemeMode.dark, LucideIcons.moon, 'Dark'),
        ]) ...[
          SelectRow(
            icon: icon,
            title: title,
            selected: mode == current,
            onSelect: () => Navigator.pop(context, mode),
          ),
          const SizedBox(height: SureSpace.x2),
        ],
      ],
    ),
  );
  if (picked != null) {
    await ref.read(themeSettingProvider.notifier).set(picked);
  }
}
