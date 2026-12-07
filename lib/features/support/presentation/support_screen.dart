import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../design_system/adaptive/window_class.dart';
import '../../../design_system/components/page_scaffold.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/service_components.dart';
import '../../../design_system/components/sure_toast.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../stores/presentation/find_store_screen.dart';
import '../../app_config/data/app_config_repository.dart';
import '../../content/data/content_repository.dart';
import '../../repairs/data/repairs_repository.dart';
import '../../repairs/presentation/repairs_screen.dart';
import 'split_page.dart';

/// Opens the dialer for [phone] (spaces are dropped).
Future<void> callPhone(BuildContext context, String phone) async {
  final uri = Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), ''));
  final ok = await launchUrl(uri);
  if (!ok && context.mounted) {
    SureToast.show(
      context,
      "Couldn't open the phone app. Call $phone",
      icon: LucideIcons.phone,
      color: SureToastColor.neutral,
    );
  }
}

/// Support tab (prototype `SUPPORT`): contact card, services, Repair
/// Tracker and policy links. Calls `GET repairs`, `GET content/{slug}`
/// (via the menu) and `app-config` (support phone).
///
/// No live chat in this release: the prototype's LiveChat card becomes a
/// call card with `supportPhone`, plus `supportChatUrl` when it is set.
class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(remoteAppConfigProvider).value;
    final repairs = ref.watch(repairListProvider);

    final services = [
      ServiceCard(
        icon: LucideIcons.wrench,
        title: 'Repair Service',
        description: 'Book a repair at your nearest store',
        onTap: () => context.push(AppRoutes.repairBook),
      ),
      ServiceCard(
        icon: LucideIcons.shieldCheck,
        title: 'My Warranty',
        description: 'Coverage, protection plans & claims',
        onTap: () => context.push(AppRoutes.warranty),
      ),
      ServiceCard(
        icon: LucideIcons.mapPin,
        title: 'Find a Store',
        // Prototype: the branch names ("Hleden · Kamayut · Junction City").
        description: switch (ref.watch(storeListProvider).value) {
          final s? when s.isNotEmpty =>
            s.take(3).map((x) => x.name).join(' · '),
          _ => 'Branches, opening hours and directions',
        },
        onTap: () => context.push(AppRoutes.findStore),
      ),
      ServiceCard(
        icon: LucideIcons.circleQuestionMark,
        title: 'FAQ',
        description: 'Answers on orders, warranty, points & more',
        onTap: () => context.push(AppRoutes.faq),
      ),
    ];

    return PageScaffold(
      title: 'Support',
      headerGap: 20,
      subtitle: "We're here for your devices",
      showBack: false,
      onRefresh: () async {
        ref.invalidate(repairListProvider);
        await ref.read(repairListProvider.future);
      },
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: PageScaffold.sidePadding,
          ),
          sliver: SliverList.list(
            children: [
              _ContactCard(
                phone: config?.supportPhone ?? '+95 9 776 234 118',
              ),
              const SizedBox(height: SureSpace.x5),
              _ServiceGrid(children: services),
              const SizedBox(height: SureSpace.x5),
              SectionHeader(
                title: 'Repair Tracker',
                description: 'Your active repairs',
                action: switch (repairs) {
                  AsyncData(:final value) when value.isNotEmpty => SureLink(
                    'All repairs',
                    onTap: () => context.push(AppRoutes.repairs),
                  ),
                  _ => null,
                },
              ),
              const SizedBox(height: 14),
              _RepairTracker(repairs: repairs),
              const SizedBox(height: SureSpace.x5),
              const _HomeSetupPromoCard(),
              const SizedBox(height: SureSpace.x5),
              ServiceMenuList(
                items: [
                  ServiceMenuItem(
                    icon: LucideIcons.rotateCcw,
                    label: 'Return policy',
                    onTap: () => context.push(
                      AppRoutes.content(ContentSlugs.returnPolicy),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One column on phones, up to three side by side on wider windows.
class _ServiceGrid extends StatelessWidget {
  const _ServiceGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final cols = switch (WindowClass.fromWidth(constraints.maxWidth)) {
        WindowClass.compact => 1,
        WindowClass.medium => 2,
        WindowClass.expanded => 3,
      };
      const gap = SureSpace.x3;
      final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final c in children) SizedBox(width: w, child: c)],
      );
    },
  );
}

class _RepairTracker extends ConsumerWidget {
  const _RepairTracker({required this.repairs});

  final AsyncValue<List<RepairDto>> repairs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return switch (repairs) {
      AsyncData(:final value) => switch (value.where((r) => r.active)) {
        final active when active.isEmpty => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.pageFaded,
            borderRadius: SureRadius.all(SureRadius.large),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.wrench, size: 20, color: c.inkFaded),
              const SizedBox(width: SureSpace.x3),
              Expanded(
                child: Text(
                  'No active repairs. Tickets from SureStore service desks '
                  'show up here.',
                  style: SureText.body3().copyWith(color: c.inkFaded),
                ),
              ),
            ],
          ),
        ),
        final active => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: spaced([
            for (final r in active) RepairCard(repair: r),
          ], gap: 12),
        ),
      },
      AsyncError(:final error) when !repairs.isLoading => EmptyState(
        icon: LucideIcons.wifiOff,
        title: "Couldn't load your repairs",
        description: error is ApiException ? error.userMessage : null,
        action: SureLink(
          'Try again',
          onTap: () => ref.invalidate(repairListProvider),
        ),
      ),
      _ => const LoadingBlock(),
    };
  }
}

/// LiveChat card matching `Sure App Final.html`: Thiri (Sure Support),
/// light-green avatar disc, Chat Now (opens Sure Assistant) + Call button.
class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.primaryFaded,
        borderRadius: SureRadius.all(SureRadius.large),
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFCDF3A0),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'T',
                  style: SureTypography.style(
                    size: 16,
                    weight: SureTypography.bold,
                    color: SureBrand.darkGreen,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E),
                    shape: BoxShape.circle,
                    border: Border.all(color: c.primaryFaded, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thiri (Sure Support)',
                  style: SureText.body3(SureTypography.bold)
                      .copyWith(color: c.ink),
                ),
                Text(
                  'Avg. reply in 2 minutes',
                  style: SureText.caption1().copyWith(color: c.inkFaded),
                ),
              ],
            ),
          ),
          const SizedBox(width: SureSpace.x2),
          PressScale(
            scale: 0.95,
            semanticLabel: 'Chat now',
            onTap: () => context.push(AppRoutes.assistant),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: SureBrand.neon,
                borderRadius: SureRadius.all(SureRadius.pill),
              ),
              child: Text(
                'Chat now',
                style: SureTypography.style(
                  size: 13,
                  weight: SureTypography.bold,
                  color: SureBrand.darkGreen,
                ),
              ),
            ),
          ),
          const SizedBox(width: SureSpace.x2),
          Semantics(
            button: true,
            label: 'Call Sure Support',
            excludeSemantics: true,
            child: PressScale(
              onTap: () => callPhone(context, phone),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: c.raised,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.boxBorderFaded),
                ),
                child: Icon(LucideIcons.phone, size: 18, color: c.primaryInk),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Do you know?" Home Setup promo card from `Sure App Final.html`.
class _HomeSetupPromoCard extends StatelessWidget {
  const _HomeSetupPromoCard();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF15241D) : const Color(0xFFF9FCF6),
        borderRadius: SureRadius.all(SureRadius.xl),
        border: Border.all(
          color: const Color(0xFF73D755).withValues(alpha: 0.22),
        ),
        gradient: RadialGradient(
          center: Alignment.bottomLeft,
          radius: 1.3,
          colors: dark
              ? [const Color(0x3373D755), const Color(0xFF15241D)]
              : [const Color(0xD9CDF2A0), const Color(0xFFF9FCF6)],
          stops: const [0, 0.62],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: -28,
            child: Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SureBrand.neon.withValues(alpha: dark ? 0.14 : 0.35),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: SureBrand.darkGreen,
                        borderRadius: SureRadius.all(SureRadius.medium),
                      ),
                      child: const Icon(
                        LucideIcons.house,
                        size: 20,
                        color: SureBrand.neon,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'DO YOU KNOW?',
                      style: SureTypography.style(
                        size: 12,
                        weight: SureTypography.bold,
                        letterSpacing: 0.96,
                        color: dark ? SureBrand.neon : SureBrand.darkGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'We set up your new device at home, free',
                  style: SureTypography.style(
                    size: 20,
                    height: 26 / 20,
                    weight: SureTypography.bold,
                    color: dark ? Colors.white : SureBrand.darkGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Buy an eligible iPhone, iPad or Mac and a Sure technician '
                  'comes to your place to move your data, sign in your '
                  'accounts and get everything working. Just tick Home Setup '
                  'at checkout.',
                  style: SureTypography.style(
                    size: 13,
                    height: 19 / 13,
                    color: dark
                        ? Colors.white.withValues(alpha: 0.78)
                        : SureBrand.darkGreen.withValues(alpha: 0.82),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final tag in const [
                      'Data transfer',
                      'Account sign-in',
                      'Wi-Fi & accessories',
                    ])
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: dark
                              ? c.raised.withValues(alpha: 0.75)
                              : Colors.white.withValues(alpha: 0.75),
                          borderRadius: SureRadius.all(SureRadius.pill),
                        ),
                        child: Text(
                          tag,
                          style: SureTypography.style(
                            size: 11,
                            weight: FontWeight.w600,
                            color: dark ? Colors.white : SureBrand.darkGreen,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                PressScale(
                  scale: 0.97,
                  onTap: () =>
                      context.push(AppRoutes.browse(category: 'phone')),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: SureBrand.darkGreen,
                      borderRadius: SureRadius.all(SureRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Browse eligible devices',
                          style: SureTypography.style(
                            size: 14,
                            weight: SureTypography.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
