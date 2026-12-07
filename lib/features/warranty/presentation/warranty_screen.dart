import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/myanmar_time.dart';
import '../../../design_system/components/order_components.dart';
import '../../../design_system/components/page_scaffold.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/service_components.dart';
import '../../../design_system/components/sheet_components.dart';
import '../../../design_system/components/sure_button.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../repairs/presentation/repairs_screen.dart' show LoadingBlock;
import '../../support/presentation/split_page.dart' show spaced;
import '../data/warranty_repository.dart';
import 'warranty_providers.dart';

/// `endsOn` is a plain date (no time zone).
String _date(String ymd) => DateFormat('d MMM y').format(DateTime.parse(ymd));

/// My Warranty (prototype `warranty`): How your warranty works, plan cards
/// (tap to open WarrantyDetailScreen with Report Fault), and My Claims.
class WarrantyScreen extends ConsumerWidget {
  const WarrantyScreen({super.key});

  static const double _gap = 18;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(warrantyPlansProvider);
    final claims = ref.watch(warrantyClaimsProvider);

    final listPart = [
      const _HowWarrantyWorksCard(),
      ..._plans(context, ref, plans),
      ..._claims(claims),
    ];

    return PageScaffold(
      title: 'My Warranty',
      headerGap: 18,
      subtitle: 'TechVault coverage & protection plans',
      onRefresh: () async {
        ref
          ..invalidate(warrantyPlansProvider)
          ..invalidate(warrantyClaimsProvider);
        await Future.wait([
          ref.read(warrantyPlansProvider.future),
          ref.read(warrantyClaimsProvider.future),
        ]);
      },
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: PageScaffold.sidePadding,
          ),
          sliver: SliverList.list(
            children: spaced(listPart, gap: _gap),
          ),
        ),
      ],
    );
  }

  List<Widget> _plans(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<WarrantyPlanDto>> plans,
  ) =>
      switch (plans) {
        AsyncData(:final value) when value.isEmpty => [
          const EmptyState(
            icon: LucideIcons.shieldCheck,
            title: 'No plans yet',
            description:
                'Devices bought at SureStore and your XtraGuard plans show '
                'up here',
          ),
        ],
        AsyncData(:final value) => [
          for (final p in value)
            _WarrantyPlanCard(
              plan: p,
              onTap: () => context.push(AppRoutes.warrantyDetail, extra: p),
            ),
        ],
        AsyncError(:final error) when !plans.isLoading => [
          EmptyState(
            icon: LucideIcons.wifiOff,
            title: "Couldn't load your plans",
            description: error is ApiException ? error.userMessage : null,
            action: SureLink(
              'Try again',
              onTap: () => ref.invalidate(warrantyPlansProvider),
            ),
          ),
        ],
        _ => [const LoadingBlock()],
      };

  List<Widget> _claims(AsyncValue<List<WarrantyClaimDto>> claims) {
    final list = claims.value;
    if (list == null || list.isEmpty) {
      return [
        if (claims.hasError && !claims.isLoading)
          InlineAlert(
            icon: LucideIcons.wifiOff,
            critical: true,
            text: "Couldn't load your claims. Pull down to try again.",
          ),
      ];
    }
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'My Claims',
            description: "Claims you've filed and where they are",
          ),
          const SizedBox(height: 14),
          ...spaced([
            for (final c in list) _ClaimCard(claim: c),
          ], gap: SureSpace.x3),
        ],
      ),
    ];
  }
}

class _ClaimCard extends StatelessWidget {
  const _ClaimCard({required this.claim});

  final WarrantyClaimDto claim;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PressScale(
      onTap: () => showClaimSheet(context, claim),
      semanticLabel:
          'Claim ${claim.number}, ${claim.statusLabel}. ${claim.meta}',
      child: ExcludeSemantics(
        child: OutlinedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: c.pointsFaded,
                      borderRadius: SureRadius.all(SureRadius.medium),
                    ),
                    child: Icon(
                      LucideIcons.shieldCheck,
                      size: 18,
                      color: c.points,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          claim.number,
                          style: SureText.body3(SureTypography.bold)
                              .copyWith(color: c.ink),
                        ),
                        Text(
                          claim.meta,
                          style: SureTypography.style(
                            size: 11,
                            height: 16 / 11,
                            color: c.inkFaded,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: SureSpace.x3),
                  StatusDot(
                    label: claim.statusLabel,
                    color: claimStatusColor(claim.status),
                  ),
                ],
              ),
              const SizedBox(height: SureSpace.x2),
              Text(
                '“${claim.description}”',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SureText.caption1().copyWith(
                  color: c.inkFaded,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plan detail (`GET warranty/plans/{id}`): what it covers until when, the
/// policy document, and a shortcut to file a claim on it.
Future<void> showPlanSheet(
  BuildContext context,
  WarrantyPlanDto plan, {
  VoidCallback? onClaim,
}) => showSureSheet<void>(
  context,
  title: plan.planName,
  builder: (context) => Consumer(
    builder: (context, ref, _) {
      final c = context.colors;
      final detail = ref.watch(warrantyPlanDetailProvider(plan.id));
      final d = detail.value;
      final p = d?.plan ?? plan;
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                label: p.expiryText,
                color: p.active ? 'positive' : 'neutral',
              ),
            ),
            const SizedBox(height: SureSpace.x3),
            OutlinedCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  DetailRow(label: 'Device', value: p.device),
                  if (d?.variant case final v?)
                    DetailRow(label: 'Variant', value: v),
                  if (p.serial case final s?)
                    DetailRow(label: 'Serial', value: s),
                  DetailRow(
                    label: 'Plan',
                    value: p.source == 'xtraguard'
                        ? 'XtraGuard'
                        : 'SureStore warranty',
                  ),
                  if (p.endsOn case final e?)
                    DetailRow(
                      label: p.active ? 'Ends' : 'Ended',
                      value: _date(e),
                    ),
                ],
              ),
            ),
            const SizedBox(height: SureSpace.x4),
            switch (detail) {
              AsyncData(:final value) when value.covers.isNotEmpty => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    title: 'What it covers',
                    size: SectionHeaderSize.medium,
                  ),
                  const SizedBox(height: SureSpace.x2),
                  for (final cover in value.covers) _CoverRow(cover: cover),
                ],
              ),
              AsyncData() => const SizedBox.shrink(),
              AsyncError(:final error) when !detail.isLoading => InlineAlert(
                icon: LucideIcons.wifiOff,
                critical: true,
                text: error is ApiException
                    ? error.userMessage
                    : "Couldn't load what this plan covers.",
              ),
              _ => const LoadingBlock(height: 64),
            },
            if (p.policyUrl case final url?) ...[
              const SizedBox(height: SureSpace.x3),
              SureButton(
                label: 'View policy',
                startIcon: LucideIcons.fileText,
                variant: SureButtonVariant.outline,
                onPressed: () => launchUrl(
                  Uri.parse(url),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
            if (onClaim != null) ...[
              const SizedBox(height: SureSpace.x2),
              SureButton(
                label: 'File a claim',
                startIcon: LucideIcons.wrench,
                onPressed: () {
                  Navigator.of(context).pop();
                  onClaim();
                },
              ),
            ],
            if (!p.active) ...[
              const SizedBox(height: SureSpace.x3),
              Text(
                'This plan has ended. Book a paid repair at any SureStore '
                'service desk.',
                style: SureText.caption1().copyWith(color: c.inkFaded),
              ),
            ],
          ],
        ),
      );
    },
  ),
);

class _CoverRow extends StatelessWidget {
  const _CoverRow({required this.cover});

  final WarrantyCoverDto cover;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(LucideIcons.check, size: 16, color: c.positiveInk),
          ),
          const SizedBox(width: SureSpace.x2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cover.name,
                  style: SureText.body3(SureTypography.medium)
                      .copyWith(color: c.ink),
                ),
                for (final line in [
                  ?cover.description,
                  ?cover.policy,
                  if (cover.endsOn case final e?) 'Until ${_date(e)}',
                ])
                  Text(
                    line,
                    style: SureText.caption1().copyWith(color: c.inkFaded),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One claim: status, what was reported, the staff note and the photo.
Future<void> showClaimSheet(BuildContext context, WarrantyClaimDto claim) =>
    showSureSheet<void>(
      context,
      title: 'Claim ${claim.number}',
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final c = context.colors;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: StatusBadge(
                    label: claim.statusLabel,
                    color: claimStatusColor(claim.status),
                  ),
                ),
                const SizedBox(height: SureSpace.x3),
                OutlinedCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      DetailRow(label: 'Device', value: claim.device),
                      DetailRow(label: 'Plan', value: claim.planName),
                      DetailRow(
                        label: 'Filed',
                        value: MyanmarTime.format(claim.filedAt),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SureSpace.x3),
                Text(
                  claim.description,
                  style: SureText.body3().copyWith(color: c.ink),
                ),
                if (claim.staffNote case final note?) ...[
                  const SizedBox(height: SureSpace.x3),
                  InlineAlert(icon: LucideIcons.messageSquare, text: note),
                ],
                if (claim.photoUrl != null) ...[
                  const SizedBox(height: SureSpace.x3),
                  switch (ref.watch(warrantyClaimPhotoProvider(claim.number))) {
                    AsyncData(:final value) => ClipRRect(
                      borderRadius: SureRadius.all(SureRadius.large),
                      child: Image.memory(
                        value,
                        fit: BoxFit.cover,
                        semanticLabel: 'Claim photo',
                      ),
                    ),
                    AsyncError() => Text(
                      "Couldn't load the photo.",
                      style: SureText.caption1().copyWith(color: c.inkFaded),
                    ),
                    _ => const LoadingBlock(height: 120),
                  },
                ],
              ],
            ),
          );
        },
      ),
    );

/// "How your warranty works" 3-step green gradient card from `Sure App Final.html`.
class _HowWarrantyWorksCard extends StatelessWidget {
  const _HowWarrantyWorksCard();

  static const _steps = [
    (
      '1',
      'Auto-registered',
      'Every device you buy from Sure is added here automatically, no paperwork needed.',
    ),
    (
      '2',
      'Report a fault',
      'Tap your product, describe the issue and add a photo if you can.',
    ),
    (
      '3',
      'We fix or replace',
      'We review within 24 hours, then repair or replace it with free pickup or at any store.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: SureRadius.all(SureRadius.larger),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF1A2C23), Color(0xFF14241C)]
              : const [Color(0xFFF2FCE6), Color(0xFFD6F5B2)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -22,
            top: -22,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SureBrand.neon.withValues(alpha: dark ? 0.14 : 0.35),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How your warranty works',
                  style: SureTypography.style(
                    size: 17,
                    weight: SureTypography.bold,
                    color: dark ? Colors.white : SureBrand.darkGreen,
                  ),
                ),
                Text(
                  'Covered from the day you buy',
                  style: SureTypography.style(
                    size: 12,
                    color: dark
                        ? Colors.white.withValues(alpha: 0.7)
                        : SureBrand.darkGreen.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 16),
                Stack(
                  children: [
                    Positioned(
                      left: 12,
                      top: 14,
                      bottom: 30,
                      child: Container(
                        width: 2,
                        decoration: BoxDecoration(
                          color: (dark ? SureBrand.neon : SureBrand.darkGreen)
                              .withValues(alpha: 0.25),
                          borderRadius: SureRadius.all(1),
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        for (var i = 0; i < _steps.length; i++) ...[
                          if (i > 0) const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: SureBrand.darkGreen,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: dark
                                        ? const Color(0xFF20382B)
                                        : const Color(0xFFE8FAD2),
                                    width: 3,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _steps[i].$1,
                                  style: SureTypography.style(
                                    size: 11,
                                    weight: SureTypography.black,
                                    color: SureBrand.neon,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _steps[i].$2,
                                      style: SureTypography.style(
                                        size: 13.5,
                                        weight: SureTypography.bold,
                                        color: dark
                                            ? Colors.white
                                            : SureBrand.darkGreen,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      _steps[i].$3,
                                      style: SureTypography.style(
                                        size: 12,
                                        height: 17 / 12,
                                        color: dark
                                            ? Colors.white
                                                  .withValues(alpha: 0.72)
                                            : SureBrand.darkGreen
                                                  .withValues(alpha: 0.72),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Updated warranty plan card from `Sure App Final.html` with shield badge,
/// bold expiry countdown, and 6px coverage progress bar.
class _WarrantyPlanCard extends StatelessWidget {
  const _WarrantyPlanCard({required this.plan, required this.onTap});

  final WarrantyPlanDto plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final active = plan.active;
    return PressScale(
      scale: 0.985,
      semanticLabel: '${plan.device}, ${plan.planName}, ${plan.expiryText}',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.raised,
          borderRadius: SureRadius.all(SureRadius.larger),
          border: Border.all(color: c.boxBorderFaded),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: active ? SureBrand.neon : c.neutralFaded,
                borderRadius: SureRadius.all(SureRadius.medium),
              ),
              child: Icon(
                LucideIcons.shieldCheck,
                size: 20,
                color: active ? SureBrand.darkGreen : c.inkFaded,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          plan.device,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SureTypography.style(
                            size: 15,
                            weight: SureTypography.bold,
                            color: c.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 16,
                        color: c.inkFaded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          plan.planName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SureTypography.style(
                            size: 12.5,
                            color: c.inkFaded,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        plan.expiryText,
                        style: SureTypography.style(
                          size: active ? 16 : 13,
                          weight: SureTypography.black,
                          color: active ? c.primaryInk : c.inkFaded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: SureRadius.all(SureRadius.pill),
                    child: Container(
                      height: 6,
                      color: active ? c.primaryFaded : c.neutralFaded,
                      alignment: Alignment.centerLeft,
                      child: active
                          ? FractionallySizedBox(
                              widthFactor: 0.41,
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [SureBrand.neon, SureBrand.fresh],
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
