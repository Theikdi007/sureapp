import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../design_system/components/page_scaffold.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../catalog/presentation/shop_state.dart';
import '../../loyalty/data/loyalty_repository.dart';
import '../../loyalty/presentation/points_screen.dart' show showPayInStore;
import '../data/rewards_dtos.dart';
import '../data/rewards_repository.dart';
import 'reward_widgets.dart';

part 'rewards_screen.g.dart';

@riverpod
Future<RewardsHomeDto> rewardsHome(Ref ref) =>
    ref.watch(rewardsRepositoryProvider).home();

/// Rewards tab (prototype "REWARDS HUB"). `GET rewards/home`.
class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  static const _descriptions = {
    'coupon': 'Partner discounts for your points',
    'goods': 'Gear you can claim with points',
    'engraving': 'Personalise your gear at the counter',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(rewardsHomeProvider);
    final mq = MediaQuery.of(context);
    Future<void> refresh() async {
      ref.invalidate(rewardsHomeProvider);
      await ref.read(rewardsHomeProvider.future);
    }

    void open(RewardCardDto r) => context.push(AppRoutes.reward(r.id));

    final Widget body = switch (v) {
      AsyncData(:final value) => ListView(
        padding: EdgeInsets.only(bottom: mq.padding.bottom + 60),
        children: [
          _PointsHero(home: value),
          const SizedBox(height: 20),
          if (value.featured.isNotEmpty) ...[
            RewardSection(
              title: 'Featured Picks',
              description: 'Picked for you this month',
              children: [
                for (final r in value.featured)
                  RewardTile(reward: r, featured: true, onTap: () => open(r)),
              ],
            ),
            const SizedBox(height: 20),
          ],
          if (_birthdayReward(value) case final b?) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _BirthdayBanner(
                reward: b,
                unlocked: value.birthdayToday,
                onTap: () => open(b),
              ),
            ),
            const SizedBox(height: 20),
          ],
          for (final s in value.sections) ...[
            RewardSection(
              title: s.title,
              description: _descriptions[s.key] ?? '',
              children: [
                for (final r in s.items)
                  s.key == 'coupon'
                      ? CouponTicket(reward: r, onTap: () => open(r))
                      : RewardTile(reward: r, onTap: () => open(r)),
              ],
            ),
            const SizedBox(height: 20),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: _MemberCouponsRow(),
          ),
        ],
      ),
      AsyncError(:final error) when !v.isLoading => ListView(
        children: [
          SizedBox(height: mq.padding.top + 80),
          EmptyState(
            icon: LucideIcons.wifiOff,
            title: "Couldn't load rewards",
            description: error is ApiException ? error.userMessage : null,
            action: SureLink(
              'Try again',
              onTap: () => ref.invalidate(rewardsHomeProvider),
            ),
          ),
        ],
      ),
      _ => Center(
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: context.colors.primaryInk,
          ),
        ),
      ),
    };

    return Scaffold(
      backgroundColor: context.colors.page,
      body: RefreshIndicator(
        color: context.colors.primaryInk,
        edgeOffset: mq.padding.top,
        onRefresh: () => refreshQuietly(refresh),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: body,
          ),
        ),
      ),
    );
  }

  static RewardCardDto? _birthdayReward(RewardsHomeDto h) {
    for (final r in [...h.featured, for (final s in h.sections) ...s.items]) {
      if (r.birthday) return r;
    }
    return null;
  }
}

/// Benefits Hub hero from `Sure App Final.html`: greeting + points + bell,
/// Member Level card with 3D gift graphic, 2-column Bento (Redeem + Club
/// Scores ring), and 4-action quick bar (Top-up · QR · Transfer · Invoices).
class _PointsHero extends ConsumerWidget {
  const _PointsHero({required this.home});

  final RewardsHomeDto home;

  static String _giftSvgForTier(String tier) {
    final (box, ribbon) = switch (tier.toLowerCase()) {
      'exclusive' => ('#CDB8F5', '#A0F04B'),
      'vsp' => ('#F2C35B', '#A0F04B'),
      'vvsp' => ('#E6EAF0', '#A0F04B'),
      'xsp' => ('#A0F04B', '#FFFFFF'),
      _ => ('#C9D2DE', '#A0F04B'),
    };
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
        '<path d="M50 30 C40 14 22 14 26 24 C29 31 42 31 50 30 Z" fill="none" stroke="$ribbon" stroke-width="6" stroke-linejoin="round"/>'
        '<path d="M50 30 C60 14 78 14 74 24 C71 31 58 31 50 30 Z" fill="none" stroke="$ribbon" stroke-width="6" stroke-linejoin="round"/>'
        '<rect x="20" y="47" width="60" height="43" rx="5" fill="$box"/>'
        '<rect x="20" y="47" width="60" height="43" rx="5" fill="#000" fill-opacity="0.14"/>'
        '<rect x="13" y="31" width="74" height="18" rx="5" fill="$box"/>'
        '<rect x="44" y="31" width="12" height="59" fill="$ribbon"/>'
        '<circle cx="50" cy="30" r="5" fill="$ribbon"/>'
        '</svg>';
  }

  static String _shortScore(int score) {
    if (score >= 1000000) return '${(score / 1000000).toStringAsFixed(1)}M';
    if (score >= 1000) {
      return '${(score / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}K';
    }
    return '$score';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = MediaQuery.paddingOf(context).top;
    final summary = ref.watch(loyaltySummaryProvider).value;
    final session = ref.watch(sessionProvider).value;
    final member = session is SignedIn ? session.member : null;
    final counts = ref.watch(shopCountsProvider);

    final fullName = member?.name ?? 'Member';
    final firstName = fullName.trim().isEmpty
        ? 'Member'
        : fullName.trim().split(RegExp(r'\s+')).first;
    final tierName = summary?.tierLabel ?? member?.tierLabel ?? 'Exclusive';
    final points = summary?.points ?? home.points;
    final clubScore = summary?.clubScore ?? 0;
    final nextTier = summary?.nextTierLabel ?? 'max';
    final progressPct = (summary?.progressPercent ?? 0).clamp(0, 100);

    return Container(
      decoration: BoxDecoration(
        color: dark ? c.pageFaded : const Color(0xFFFAFBFA),
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.1,
          colors: dark
              ? [const Color(0x3373D755), c.page]
              : [const Color(0xD9D6F5B2), const Color(0xFFFAFBFA)],
          stops: const [0, 0.55],
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, top + 12, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      firstName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SureTypography.style(
                        size: 28,
                        height: 34 / 28,
                        weight: SureTypography.bold,
                        color: dark ? Colors.white : SureBrand.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    PressScale(
                      scale: 0.98,
                      semanticLabel: '${fmtPoints(points)} Shopping Points',
                      onTap: () => context.push(AppRoutes.points),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const PointsCoin(size: 18),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${fmtPoints(points)} Shopping Points',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SureTypography.style(
                                size: 15,
                                weight: SureTypography.medium,
                                color: dark
                                    ? Colors.white.withValues(alpha: 0.8)
                                    : SureBrand.darkGreen
                                          .withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              PressScale(
                scale: 0.95,
                semanticLabel: 'Notifications',
                onTap: () => context.push(AppRoutes.notifications),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: dark ? c.raised : Colors.white,
                    borderRadius: SureRadius.all(14),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1414372D),
                        offset: Offset(0, 1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        LucideIcons.bell,
                        size: 22,
                        color: dark ? Colors.white : SureBrand.darkGreen,
                      ),
                      if (counts.unreadNotifications > 0)
                        Positioned(
                          top: 10,
                          right: 11,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE22C2C),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Member Level Card (1.586:1 credit-card aspect ratio)
          PressScale(
            scale: 0.99,
            semanticLabel: '$tierName Member level, ${fmtPoints(points)} points',
            onTap: () => context.push(AppRoutes.tiers),
            child: AspectRatio(
              aspectRatio: 1.586,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: SureRadius.all(SureRadius.xl),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE8FAD2), Color(0xFFCDF3A5)],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 3,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F14372D),
                      offset: Offset(0, 10),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: 14,
                      bottom: 12,
                      child: Image.asset(
                        'assets/images/benefits_gift.png',
                        width: 132,
                        height: 132,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tierName,
                            style: SureTypography.style(
                              size: 30,
                              height: 34 / 30,
                              weight: SureTypography.bold,
                              color: const Color(0xFF14161B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Member level',
                            style: SureTypography.style(
                              size: 13,
                              color: const Color(0x9914161B),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            fmtPoints(points),
                            style: SureTypography.style(
                              size: 20,
                              weight: SureTypography.bold,
                              color: const Color(0xFF14161B),
                            ),
                          ),
                          Text(
                            'Shopping Points',
                            style: SureTypography.style(
                              size: 12,
                              color: const Color(0x9914161B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // 2-column Bento row: Redeem + Club Scores ring
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: SureRadius.all(SureRadius.xl),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFF6F0FF), Color(0xFFECE2FF)],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.string(
                          _giftSvgForTier(summary?.tier ?? member?.tier ?? ''),
                          width: 64,
                          height: 56,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Redeem your points now!',
                          textAlign: TextAlign.center,
                          style: SureTypography.style(
                            size: 14,
                            height: 18 / 14,
                            weight: FontWeight.w700,
                            color: const Color(0xFF14161B),
                          ),
                        ),
                        const SizedBox(height: 8),
                        PressScale(
                          scale: 0.96,
                          onTap: () => context.push(AppRoutes.memberCoupons),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF14161B),
                              borderRadius: SureRadius.all(SureRadius.pill),
                            ),
                            child: Text(
                              'Redeem',
                              style: SureTypography.style(
                                size: 13,
                                weight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PressScale(
                    scale: 0.985,
                    semanticLabel: 'Club Scores ${_shortScore(clubScore)}',
                    onTap: () => context.push(AppRoutes.tiers),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 150),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: SureRadius.all(SureRadius.xl),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFE4EEFF), Color(0xFFC8DCFF)],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _shortScore(clubScore),
                                style: SureTypography.style(
                                  size: 26,
                                  height: 30 / 26,
                                  weight: SureTypography.bold,
                                  color: const Color(0xFF0A2882),
                                ),
                              ),
                              Text(
                                'Club Scores',
                                style: SureTypography.style(
                                  size: 12,
                                  color: const Color(0xFF0A2882)
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: _ScoreRing(
                              percent: progressPct,
                              nextLabel: 'to $nextTier',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // 4-action quick bar
          Container(
            padding: const EdgeInsets.fromLTRB(6, 16, 6, 14),
            decoration: BoxDecoration(
              color: dark ? c.raised : Colors.white,
              borderRadius: SureRadius.all(SureRadius.larger),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F14372D),
                  offset: Offset(0, 4),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Row(
              children: [
                for (final (icon, label, onTap) in [
                  (
                    LucideIcons.circlePlus,
                    'Top-up',
                    () => context.push(AppRoutes.topUp),
                  ),
                  (
                    LucideIcons.scanQrCode,
                    'QR',
                    () => showPayInStore(context),
                  ),
                  (
                    LucideIcons.arrowLeftRight,
                    'Transfer',
                    () => context.push(AppRoutes.transfer),
                  ),
                  (
                    LucideIcons.receiptText,
                    'Invoices',
                    () => context.go(AppRoutes.orders),
                  ),
                ])
                  Expanded(
                    child: PressScale(
                      scale: 0.94,
                      semanticLabel: label,
                      onTap: onTap,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: dark
                                  ? c.primaryFaded
                                  : const Color(0xFFEBF9EF),
                              borderRadius: SureRadius.all(14),
                            ),
                            child: Icon(
                              icon,
                              size: 20,
                              color: dark
                                  ? SureBrand.neon
                                  : const Color(0xFF00783E),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SureTypography.style(
                              size: 12.5,
                              weight: FontWeight.w600,
                              color: c.ink,
                            ),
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

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.percent, required this.nextLabel});

  final num percent;
  final String nextLabel;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 76,
    child: CustomPaint(
      painter: _RingPainter(percent / 100),
      child: Center(
        child: Container(
          width: 58,
          height: 58,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${percent.round()}%',
                style: SureTypography.style(
                  size: 15,
                  height: 1,
                  weight: SureTypography.black,
                  color: SureBrand.electric,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                nextLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SureTypography.style(
                  size: 9,
                  height: 1,
                  weight: FontWeight.w600,
                  color: SureBrand.electric,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 4.5;
    final bg = Paint()
      ..color = SureBrand.electric.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;
    final fg = Paint()
      ..color = SureBrand.electric
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bg);
    if (fraction > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * fraction.clamp(0.0, 1.0),
        false,
        fg,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}

class _BirthdayBanner extends StatelessWidget {
  const _BirthdayBanner({
    required this.reward,
    required this.unlocked,
    required this.onTap,
  });

  final RewardCardDto reward;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PressScale(
      scale: 0.985,
      semanticLabel: 'Birthday treat, ${reward.title}',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.pointsFaded,
          borderRadius: SureRadius.all(SureRadius.large),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.cake, size: 22, color: c.points),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Birthday treat',
                    style: SureTypography.style(
                      size: 13,
                      weight: SureTypography.bold,
                      color: c.pointsInk,
                    ),
                  ),
                  Text(
                    '${reward.title} — free claim in your birthday month',
                    style: SureTypography.style(
                      size: 12,
                      color: c.pointsInk.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: unlocked ? c.mintFaded : c.raised,
                borderRadius: SureRadius.all(SureRadius.pill),
              ),
              child: Text(
                (unlocked ? 'Unlocked' : 'Birthday month').toUpperCase(),
                style: SureTypography.style(
                  size: 10,
                  weight: SureTypography.bold,
                  letterSpacing: 0.4,
                  color: unlocked ? c.mintInk : c.pointsInk,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberCouponsRow extends StatelessWidget {
  const _MemberCouponsRow();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PressScale(
      scale: 0.985,
      semanticLabel: 'Member coupon codes',
      onTap: () => context.push(AppRoutes.memberCoupons),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: SureRadius.all(SureRadius.large),
          border: Border.all(color: c.boxBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.primaryFaded,
                borderRadius: SureRadius.all(SureRadius.medium),
              ),
              child: Icon(LucideIcons.ticket, size: 20, color: c.primaryInk),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Member coupon codes',
                    style: SureTypography.style(
                      size: 14,
                      weight: SureTypography.bold,
                      color: c.ink,
                    ),
                  ),
                  Text(
                    'Tier coupons like SURE10 for your orders',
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
