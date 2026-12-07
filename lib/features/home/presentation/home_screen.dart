import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../design_system/adaptive/window_class.dart';
import '../../../design_system/components/flash_timer.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/sure_button.dart';
import '../../../design_system/components/sure_image.dart';
import '../../../design_system/components/page_scaffold.dart'
    show StatusBarStrip, refreshQuietly;
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../catalog/data/catalog_dtos.dart';
import '../../catalog/presentation/shop_state.dart';
import '../../loyalty/data/loyalty_repository.dart';
import '../data/home_dtos.dart';
import '../../catalog/presentation/widgets/catalog_widgets.dart';
import 'home_providers.dart';
import '../../cart/presentation/location_sheet.dart';

/// Home tab (prototype `HomeScreen`): deliver-to header with wishlist and
/// bell, hero carousel, tier card, Rewards banner, What's New, Flash Deals,
/// Shop by Store, Shop by Brand, For You.
///
/// Calls `GET home`, `GET notifications/unread-count`, `GET products/feed`
/// and, for the tier card's points, `GET loyalty/summary`.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis == Axis.vertical && n.metrics.extentAfter < 400) {
      ref.read(forYouFeedProvider.notifier).loadMore();
    }
    return false;
  }

  Future<void> _refresh() async {
    ref.invalidate(homeDataProvider);
    ref.invalidate(loyaltySummaryProvider);
    await ref.read(homeDataProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeDataProvider);
    final c = context.colors;

    final Widget body = switch (home) {
      AsyncData(:final value) => _HomeContent(home: value),
      AsyncError(:final error) when !home.isLoading => _HomeError(
        error: error,
        onRetry: () => ref.invalidate(homeDataProvider),
      ),
      _ => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: _Loader()),
      ),
    };

    return Scaffold(
      backgroundColor: c.page,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: RefreshIndicator(
          color: c.primaryInk,
          edgeOffset: MediaQuery.paddingOf(context).top,
          onRefresh: () => refreshQuietly(_refresh),
          child: CustomScrollView(
            key: const PageStorageKey('home'),
            slivers: [
              const StatusBarStrip(),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: _HomeHeaderRow.height,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _maxHomeWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        // The member's pick, else the API's default.
                        child: _HomeHeader(
                          deliverTo:
                              ref.watch(deliveryAddressProvider) ??
                              home.value?.deliverTo,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

/// Max width of home content on tablets/desktop so rows stay readable.
const double _maxHomeWidth = 1040;

/// The deliver-to row's height. As in the prototype it scrolls away with
/// the page; only the status bar strip stays.
abstract final class _HomeHeaderRow {
  static const double height = 56;
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader({required this.deliverTo});

  final AddressDto? deliverTo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final counts = ref.watch(shopCountsProvider);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: 'Deliver to ${deliverTo?.shortLabel ?? 'choose an address'}',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final picked = await showLocationSheet(
                  context,
                  selectedId: deliverTo?.id,
                );
                if (picked != null) {
                  ref.read(deliveryAddressProvider.notifier).choose(picked);
                }
              },
              child: Row(
                children: [
                  Icon(LucideIcons.mapPinHouse, size: 20, color: c.ink),
                  const SizedBox(width: SureSpace.x2),
                  Flexible(
                    child: Text(
                      deliverTo?.shortLabel ?? 'Add an address',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SureText.body1(SureTypography.bold)
                          .copyWith(color: c.ink),
                    ),
                  ),
                  const SizedBox(width: SureSpace.x2),
                  Icon(LucideIcons.chevronDown, size: 18, color: c.inkFaded),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: SureSpace.x3),
        _CountIconButton(
          icon: LucideIcons.heart,
          label: 'Wishlist',
          count: counts.wishlist,
          onTap: () => context.push(AppRoutes.wishlist),
        ),
        const SizedBox(width: 2),
        _CountIconButton(
          icon: LucideIcons.bell,
          label: 'Notifications',
          count: counts.unreadNotifications,
          onTap: () => context.push(AppRoutes.notifications),
        ),
      ],
    );
  }
}

/// 40 pt round icon button with the prototype's red count dot (15 pt,
/// 10/750, top 5 right 6).
class _CountIconButton extends StatelessWidget {
  const _CountIconButton({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: count > 0 ? '$label, $count' : label,
      excludeSemantics: true,
      child: PressScale(
        onTap: onTap,
        scale: 0.94,
        child: SizedBox.square(
          dimension: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 22, color: c.ink),
              if (count > 0)
                Positioned(
                  top: 5,
                  right: 6,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 15,
                      minHeight: 15,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.badge,
                      borderRadius: SureRadius.all(SureRadius.pill),
                    ),
                    // Capped like a system badge: it sits on a 22 pt
                    // icon, and the count is in the button's label.
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.2),
                      style: TextStyle(
                        fontFamily: SureTypography.fontFamily,
                        fontSize: 10,
                        height: 1,
                        fontWeight: SureTypography.bold,
                        color: c.onBadge,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.home});

  final HomeDto home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final feed = ref.watch(forYouFeedProvider);
    final flashItems = home.flashDeals.items.isNotEmpty
        ? home.flashDeals.items
        : (() {
            final discounted = feed.items
                .where(
                  (p) =>
                      p.compareAt != null ||
                      (p.discountPercent ?? 0) > 0,
                )
                .toList();
            return discounted.isNotEmpty
                ? discounted
                : feed.items.take(6).toList();
          })();
    final flashEndsAt =
        home.flashDeals.endsAt ??
        DateTime.now().add(const Duration(hours: 4, minutes: 30)).toUtc().toIso8601String();
    // (section, padded). Unpadded sections bleed to the edges: the
    // horizontal rails (which pad their own headers).
    final sections = <(Widget, bool)>[
      if (home.hero.isNotEmpty) (_HeroCarousel(banners: home.hero), true),
      (const _RewardsBanner(), true),
      if (home.whatsNew.isNotEmpty) (_WhatsNew(banners: home.whatsNew), false),
      if (flashItems.isNotEmpty)
        (
          _FlashDeals(
            deals: FlashDealsDto(endsAt: flashEndsAt, items: flashItems),
          ),
          false,
        ),
      (const _Categories(), true),
      if (home.brands.isNotEmpty) (_Brands(brands: home.brands), true),
      (const _ForYou(), true),
    ];
    // Prototype gaps: 24 between sections, What's New 4 closer to Benefits.
    double gapBefore(Widget w) => switch (w) {
      _WhatsNew() => 20,
      _ => 24,
    };
    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxHomeWidth),
          child: Padding(
            // 8 under the 56 pt header row's 40 pt buttons + 16 = the
            // prototype's 24 gap.
            padding: EdgeInsets.only(top: 16, bottom: bottom + 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < sections.length; i++) ...[
                  if (i > 0) SizedBox(height: gapBefore(sections[i].$1)),
                  if (sections[i].$2)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _side),
                      child: sections[i].$1,
                    )
                  else
                    sections[i].$1,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Home's side padding (prototype 20).
const double _side = 20;

class _HomeError extends StatelessWidget {
  const _HomeError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(SureSpace.x6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.wifiOff, size: 32, color: context.colors.inkFaded),
            const SizedBox(height: SureSpace.x3),
            Text(
              error is ApiException
                  ? (error as ApiException).userMessage
                  : 'Something went wrong. Try again.',
              textAlign: TextAlign.center,
              style: SureText.body2().copyWith(color: context.colors.ink),
            ),
            const SizedBox(height: SureSpace.x5),
            SureButton(
              label: 'Try again',
              fullWidth: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Design system `Loader` (medium, 20 pt, primary).
class _Loader extends StatelessWidget {
  const _Loader();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 20,
    child: CircularProgressIndicator(
      strokeWidth: 2.5,
      color: context.colors.primaryInk,
      backgroundColor: context.colors.primaryInk.withValues(alpha: 0.22),
    ),
  );
}

// ─── Hero ────────────────────────────────────────────────────────────────

/// 16:9, radius 24, auto-advances every 4.5 s; dots 28/10 × 10 (neon /
/// rgb(225,229,235)), 12 pt under the image.
class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel({required this.banners});

  final List<BannerDto> banners;

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _pages = PageController();
  Timer? _auto;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _auto = Timer.periodic(const Duration(milliseconds: 4500), (_) {
      if (!mounted || widget.banners.length < 2 || !_pages.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      _pages.animateToPage(
        (_index + 1) % widget.banners.length,
        duration: SureMotion.slow,
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _auto?.cancel();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: SureRadius.all(SureRadius.xl),
            child: ColoredBox(
              color: c.pageFaded,
              child: PageView.builder(
                controller: _pages,
                itemCount: widget.banners.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final b = widget.banners[i];
                  return PressScale(
                    scale: 1,
                    semanticLabel: b.title ?? 'Banner ${i + 1}',
                    onTap: () => openLink(context, b.link),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        SureImage(b.imageUrl),
                        if (i == 0)
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Transform.rotate(
                              angle: -12 * 3.1415926535 / 180,
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: SureBrand.neon,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    width: 4,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x4014372D),
                                      offset: Offset(0, 6),
                                      blurRadius: 14,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'PROMO',
                                      style: SureTypography.style(
                                        size: 9,
                                        weight: SureTypography.bold,
                                        height: 1,
                                        letterSpacing: 1.08,
                                        color: SureBrand.darkGreen,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '15%',
                                      style: SureTypography.style(
                                        size: 24,
                                        weight: SureTypography.black,
                                        height: 1,
                                        color: SureBrand.darkGreen,
                                      ),
                                    ),
                                    Text(
                                      'OFF',
                                      style: SureTypography.style(
                                        size: 11,
                                        weight: SureTypography.bold,
                                        height: 1,
                                        letterSpacing: 0.88,
                                        color: SureBrand.darkGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: SureSpace.x3),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.banners.length; i++) ...[
              if (i > 0) const SizedBox(width: SureSpace.x1),
              GestureDetector(
                onTap: () => _pages.animateToPage(
                  i,
                  duration: SureMotion.slow,
                  curve: Curves.easeOutCubic,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: i == _index ? 28 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: i == _index ? SureBrand.neon : c.dotInactive,
                    borderRadius: SureRadius.all(SureRadius.pill),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ─── Benefits banner ─────────────────────────────────────────────────────

class _RewardsBanner extends StatelessWidget {
  const _RewardsBanner();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PressScale(
      scale: 0.985,
      semanticLabel: 'Benefits. Turn points into coupons, gear and services',
      onTap: () => context.go(AppRoutes.rewards),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: c.primaryFaded,
          borderRadius: SureRadius.all(SureRadius.larger),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.raised,
                borderRadius: SureRadius.all(SureRadius.medium),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0F000000),
                    offset: Offset(0, 1),
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Icon(LucideIcons.gift, size: 20, color: c.primaryInk),
            ),
            const SizedBox(width: SureSpace.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Benefits',
                    style: TextStyle(
                      fontFamily: SureTypography.fontFamily,
                      fontSize: 15,
                      fontWeight: SureTypography.bold,
                      color: c.ink,
                    ),
                  ),
                  Text(
                    'Turn points into coupons, gear and services',
                    style: SureText.caption1().copyWith(color: c.inkFaded),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 16, color: c.inkFaded),
          ],
        ),
      ),
    );
  }
}

class _WhatsNew extends StatelessWidget {
  const _WhatsNew({required this.banners});

  final List<BannerDto> banners;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tiles = banners.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Padded(
          SectionHeader(
            title: "What's New",
            description: "Don't miss the new products",
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final tileW = ((constraints.maxWidth - 40 - 12) * 5 / 7)
                .clamp(220.0, 380.0);
            return _HorizontalRail(
              gap: 12,
              children: [
                for (var i = 0; i < tiles.length; i++)
                  SizedBox(
                    width: tileW,
                    child: AspectRatio(
                      aspectRatio: 10 / 7,
                      child: PressScale(
                        scale: 0.97,
                        semanticLabel:
                            tiles[i].title ?? "What's new ${i + 1}",
                        onTap: () => openLink(context, tiles[i].link),
                        child: ClipRRect(
                          borderRadius: SureRadius.all(SureRadius.large),
                          child: ColoredBox(
                            color: c.pageFaded,
                            child: SureImage(tiles[i].imageUrl),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ─── Product rows ────────────────────────────────────────────────────────

class _FlashDeals extends StatelessWidget {
  const _FlashDeals({required this.deals});

  final FlashDealsDto deals;

  @override
  Widget build(BuildContext context) {
    final ends = deals.endsAt == null ? null : DateTime.tryParse(deals.endsAt!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Padded(
          SectionHeader(
            title: 'Flash Deals',
            icon: LucideIcons.zap,
            action: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (ends != null) FlashTimer(endsAt: ends),
                const SizedBox(width: 10),
                SureLink(
                  'See All',
                  onTap: () =>
                      context.push(AppRoutes.browse(category: 'on_sale')),
                ),
              ],
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardW = ((constraints.maxWidth - 40 - 28) * 3 / 7)
                .clamp(148.0, 210.0);
            return _HorizontalRail(
              gap: 14,
              children: [
                for (final p in deals.items)
                  SizedBox(
                    width: cardW,
                    child: ProductCardTile(product: p),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Full-bleed horizontal row (prototype: padding 14 20 4, edge to edge).
class _HorizontalRail extends StatelessWidget {
  const _HorizontalRail({required this.children, required this.gap});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(_side, 14, _side, 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          children[i],
        ],
      ],
    ),
  );
}

/// Shop by Category (prototype `CATEGORIES`): 4-column grid with custom
/// brand-colored SVG illustrations.
class _Categories extends StatelessWidget {
  const _Categories();

  static const _items = [
    (
      'phone',
      'Phones',
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect x="20" y="8" width="24" height="48" rx="6" fill="#14372D"/><rect x="23" y="13" width="18" height="36" rx="3" fill="#A0F04B"/><rect x="28" y="10" width="8" height="2" rx="1" fill="#73D755"/><circle cx="32" cy="52.5" r="1.6" fill="#73D755"/></svg>',
    ),
    (
      'watch',
      'Watches',
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect x="24" y="4" width="16" height="14" rx="4" fill="#73D755"/><rect x="24" y="46" width="16" height="14" rx="4" fill="#73D755"/><rect x="17" y="16" width="30" height="32" rx="9" fill="#14372D"/><rect x="21" y="20" width="22" height="24" rx="6" fill="#A0F04B"/><path d="M32 26v6l4 3" stroke="#14372D" stroke-width="2.4" fill="none" stroke-linecap="round"/><rect x="47" y="26" width="3" height="8" rx="1.5" fill="#14372D"/></svg>',
    ),
    (
      'audio',
      'Audio',
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><path d="M12 38V32a20 20 0 0 1 40 0v6" stroke="#14372D" stroke-width="5" fill="none" stroke-linecap="round"/><rect x="8" y="34" width="13" height="20" rx="6" fill="#A0F04B"/><rect x="43" y="34" width="13" height="20" rx="6" fill="#A0F04B"/><rect x="13" y="39" width="4" height="10" rx="2" fill="#14372D"/><rect x="47" y="39" width="4" height="10" rx="2" fill="#14372D"/></svg>',
    ),
    (
      'speaker',
      'Speakers',
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect x="10" y="18" width="44" height="30" rx="15" fill="#73D755"/><rect x="14" y="22" width="36" height="22" rx="11" fill="#14372D"/><circle cx="24" cy="33" r="6" fill="#A0F04B"/><circle cx="40" cy="33" r="6" fill="#A0F04B"/><circle cx="24" cy="33" r="2.2" fill="#14372D"/><circle cx="40" cy="33" r="2.2" fill="#14372D"/></svg>',
    ),
    (
      'power',
      'Power',
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect x="16" y="10" width="32" height="46" rx="8" fill="#14372D"/><path d="M35 18L24 35h8l-3 13 11-17h-8z" fill="#A0F04B"/><rect x="26" y="6" width="12" height="5" rx="2" fill="#73D755"/></svg>',
    ),
    (
      'case',
      'Cases',
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect x="17" y="6" width="30" height="52" rx="9" fill="#73D755"/><rect x="21" y="10" width="22" height="44" rx="6" fill="#F4FFF3"/><rect x="23" y="12" width="14" height="14" rx="4" fill="#14372D"/><circle cx="27.5" cy="16.5" r="2.4" fill="#A0F04B"/><circle cx="32.5" cy="21.5" r="2.4" fill="#A0F04B"/></svg>',
    ),
    (
      'laptop',
      'Laptops',
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect x="12" y="12" width="40" height="28" rx="4" fill="#14372D"/><rect x="15" y="15" width="34" height="22" rx="2" fill="#A0F04B"/><path d="M6 44h52l-4 7H10z" fill="#73D755"/><rect x="27" y="44" width="10" height="2" rx="1" fill="#14372D"/></svg>',
    ),
    (
      'mount',
      'Mounts',
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect x="22" y="6" width="22" height="38" rx="5" fill="#14372D"/><rect x="25" y="10" width="16" height="30" rx="3" fill="#A0F04B"/><circle cx="33" cy="48" r="5" fill="#0F50F5"/><rect x="31" y="48" width="4" height="10" rx="2" fill="#14372D"/><rect x="20" y="56" width="26" height="4" rx="2" fill="#73D755"/></svg>',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cols = switch (WindowClass.of(context)) {
      WindowClass.compact => 4,
      WindowClass.medium => 4,
      WindowClass.expanded => 8,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Shop by Category',
          description: 'Phones, audio, power and more',
          action: SureLink(
            'See All',
            onTap: () => context.push(AppRoutes.products),
          ),
        ),
        const SizedBox(height: 14),
        _Grid(
          columns: cols,
          rowGap: 12,
          colGap: 10,
          children: [
            for (final (id, label, svg) in _items)
              PressScale(
                scale: 0.96,
                semanticLabel: label,
                onTap: () => context.push(AppRoutes.browse(category: id)),
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.primaryFaded,
                          borderRadius: SureRadius.all(SureRadius.larger),
                        ),
                        alignment: Alignment.center,
                        child: FractionallySizedBox(
                          widthFactor: 0.62,
                          heightFactor: 0.62,
                          child: SvgPicture.string(svg),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: SureTypography.style(
                        size: 11,
                        height: 14 / 11,
                        weight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Brands extends StatelessWidget {
  const _Brands({required this.brands});

  final List<BrandDto> brands;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cols = switch (WindowClass.of(context)) {
      WindowClass.compact => 4,
      WindowClass.medium => 5,
      WindowClass.expanded => 8,
    };
    final visible = brands.take(8).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Shop by Brand',
          description: 'Official partner stores',
          action: SureLink(
            'See All',
            onTap: () => context.push(AppRoutes.brands),
          ),
        ),
        const SizedBox(height: 14),
        _Grid(
          columns: cols,
          rowGap: 10,
          colGap: 10,
          children: [
            for (final b in visible)
              PressScale(
                scale: 0.97,
                semanticLabel: b.name,
                onTap: () => context.push(
                  AppRoutes.browse(brand: b.id, brandName: b.name),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: c.raised,
                    borderRadius: SureRadius.all(SureRadius.large),
                    border: Border.all(color: c.boxBorderFaded),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 48,
                        height: 32,
                        child: ClipRRect(
                          borderRadius: SureRadius.all(SureRadius.small),
                          child: SureImage(
                            b.logoUrl,
                            fit: BoxFit.contain,
                            fallback: _BrandInitial(brand: b),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        b.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SureTypography.style(
                          size: 11,
                          weight: SureTypography.medium,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BrandInitial extends StatelessWidget {
  const _BrandInitial({required this.brand});

  final BrandDto brand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = parseApiColor(brand.backgroundColor);
    final fg = parseApiColor(brand.color);
    // Brand colours from the API when set; theme tokens otherwise, so the
    // fallback tile isn't a light block in dark mode.
    return ColoredBox(
      color: bg == null ? c.neutralFaded : Color(bg),
      child: Center(
        child: Text(
          brand.initial.isEmpty ? brand.name.substring(0, 1) : brand.initial,
          style: SureText.featured3().copyWith(
            color: fg == null ? c.ink : Color(fg),
          ),
        ),
      ),
    );
  }
}

class _ForYou extends ConsumerWidget {
  const _ForYou();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final feed = ref.watch(forYouFeedProvider);
    final cols = switch (WindowClass.of(context)) {
      WindowClass.compact => 2,
      WindowClass.medium => 3,
      WindowClass.expanded => 4,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'For You',
          description: 'The best picks tailored for you',
          action: SureLink(
            'See All',
            onTap: () => context.push(AppRoutes.products),
          ),
        ),
        const SizedBox(height: 14),
        _Grid(
          columns: cols,
          rowGap: 20,
          colGap: 14,
          children: [
            for (var i = 0; i < feed.items.length; i++)
              KeyedSubtree(
                key: ValueKey('fy$i'),
                child: ProductCardTile(product: feed.items[i]),
              ),
          ],
        ),
        if (feed.loading)
          const Padding(
            padding: EdgeInsets.fromLTRB(0, 18, 0, 4),
            child: Center(child: _Loader()),
          )
        else if (feed.error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 18, 0, 4),
            child: Center(
              child: SureLink(
                'Couldn\'t load more. Tap to retry',
                onTap: () => ref.read(forYouFeedProvider.notifier).loadMore(),
              ),
            ),
          )
        else if (feed.done)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 18, 0, 4),
            child: Center(
              child: Text(
                "You're all caught up",
                style: SureText.caption1().copyWith(color: c.inkFaded),
              ),
            ),
          ),
      ],
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _side),
    child: child,
  );
}

/// Rows of [columns] equal-width cells, top-aligned.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.columns,
    required this.rowGap,
    required this.colGap,
    required this.children,
  });

  final int columns;
  final double rowGap;
  final double colGap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (rows.isNotEmpty) rows.add(SizedBox(height: rowGap));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) SizedBox(width: colGap),
              Expanded(
                child: i + j < children.length
                    ? children[i + j]
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
