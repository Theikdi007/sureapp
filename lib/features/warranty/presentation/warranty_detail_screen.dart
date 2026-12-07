import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/interceptors.dart';
import '../../../core/router/routes.dart';
import '../../../design_system/components/page_scaffold.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/sure_button.dart';
import '../../../design_system/components/service_components.dart'
    show SureTextArea;
import '../../../design_system/components/sure_toast.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../../shared/widgets/photo_picker.dart';
import '../data/warranty_repository.dart';
import 'warranty_providers.dart';

/// Warranty Detail screen from `Sure App Final.html` (`warrantyDetail`):
/// coverage hero card with progress bar, "What's covered" list, and either
/// "Report Fault" claim form (when active) or "Coverage has ended" repair CTA.
class WarrantyDetailScreen extends ConsumerStatefulWidget {
  const WarrantyDetailScreen({super.key, required this.plan});

  final WarrantyPlanDto plan;

  @override
  ConsumerState<WarrantyDetailScreen> createState() =>
      _WarrantyDetailScreenState();
}

class _WarrantyDetailScreenState extends ConsumerState<WarrantyDetailScreen> {
  final _desc = TextEditingController();
  UploadPhoto? _photo;
  bool _submitting = false;
  IdempotencyKey? _key;

  @override
  void initState() {
    super.initState();
    _desc.addListener(() => setState(() => _key = null));
  }

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final pick = await pickUploadPhoto(context);
    if (pick == null || !mounted) return;
    if (pick case PhotoPicked(:final photo)) {
      setState(() => _photo = photo);
    }
  }

  Future<void> _submit() async {
    if (_desc.text.trim().length < 10) {
      SureToast.show(
        context,
        'Please describe the issue (at least 10 characters)',
        icon: LucideIcons.info,
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final claim = await ref.read(warrantyRepositoryProvider).fileClaim(
        planId: widget.plan.id,
        description: _desc.text.trim(),
        photo: _photo,
        key: _key ??= IdempotencyKey.generate(),
      );
      ref.invalidate(warrantyClaimsProvider);
      if (!mounted) return;
      _desc.clear();
      setState(() {
        _submitting = false;
        _photo = null;
        _key = null;
      });
      SureToast.show(
        context,
        'Claim ${claim.number} submitted. We review within 24 hours.',
        icon: LucideIcons.shieldCheck,
        color: SureToastColor.positive,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      SureToast.show(
        context,
        e.userMessage,
        icon: LucideIcons.circleAlert,
        color: SureToastColor.critical,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final detail = ref.watch(warrantyPlanDetailProvider(widget.plan.id)).value;
    final p = detail?.plan ?? widget.plan;
    final active = p.active;

    final covers = detail != null && detail.covers.isNotEmpty
        ? [for (final cv in detail.covers) cv.name]
        : const [
            'Manufacturing defects',
            'Battery health below 80%',
            'Screen and camera faults',
            'Free pickup and return',
          ];

    final endsLabel = p.endsOn != null
        ? DateFormat('d MMM y').format(DateTime.parse(p.endsOn!))
        : '—';

    return PageScaffold(
      title: p.device,
      subtitle: p.planName,
      headerGap: 18,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: PageScaffold.sidePadding,
          ),
          sliver: SliverList.list(
            children: [
              // Coverage hero card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: active
                      ? (dark ? c.primaryFaded : const Color(0xFFEAFAD6))
                      : c.raised,
                  borderRadius: SureRadius.all(SureRadius.larger),
                  border: active ? null : Border.all(color: c.boxBorderFaded),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: c.raised,
                            borderRadius: SureRadius.all(SureRadius.large),
                          ),
                          child: Icon(
                            LucideIcons.smartphone,
                            size: 32,
                            color: active ? c.primaryInk : c.inkFaded,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? SureBrand.darkGreen
                                      : c.neutralFaded,
                                  borderRadius: SureRadius.all(SureRadius.pill),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      active
                                          ? LucideIcons.shieldCheck
                                          : LucideIcons.shieldOff,
                                      size: 12,
                                      color: active
                                          ? SureBrand.neon
                                          : c.inkFaded,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      active ? 'Active' : 'Expired',
                                      style: SureTypography.style(
                                        size: 11,
                                        weight: SureTypography.bold,
                                        color: active
                                            ? SureBrand.neon
                                            : c.inkFaded,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                p.expiryText,
                                style: SureTypography.style(
                                  size: 22,
                                  weight: SureTypography.black,
                                  color: active ? c.primaryInk : c.inkFaded,
                                ),
                              ),
                              if (p.serial != null)
                                Text(
                                  '${p.planName} · ${p.serial}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SureText.caption1()
                                      .copyWith(color: c.inkFaded),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: SureRadius.all(SureRadius.pill),
                      child: Container(
                        height: 8,
                        color: SureBrand.darkGreen.withValues(alpha: 0.1),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: active ? 0.59 : 1.0,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: active
                                  ? const LinearGradient(
                                      colors: [SureBrand.neon, SureBrand.fresh],
                                    )
                                  : null,
                              color: active ? null : c.disabledInk,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          p.source == 'xtraguard'
                              ? 'XtraGuard Protection'
                              : 'SureStore Warranty',
                          style: SureTypography.style(
                            size: 11.5,
                            color: c.inkFaded,
                          ),
                        ),
                        Text(
                          'Ends $endsLabel',
                          style: SureTypography.style(
                            size: 11.5,
                            color: c.inkFaded,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // What's covered
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: SureRadius.all(SureRadius.large),
                  border: Border.all(color: c.boxBorderFaded),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "What's covered",
                      style: SureTypography.style(
                        size: 14,
                        weight: SureTypography.bold,
                        color: c.ink,
                      ),
                    ),
                    for (final item in covers) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            LucideIcons.circleCheck,
                            size: 15,
                            color: active
                                ? const Color(0xFF34A03C)
                                : c.inkFaded,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: SureTypography.style(
                                size: 13,
                                color: c.inkFaded,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (active) ...[
                const SectionHeader(
                  title: 'Report Fault',
                  description: 'File a warranty claim',
                ),
                const SizedBox(height: 14),
                SureTextArea(
                  controller: _desc,
                  placeholder: 'Describe what happened',
                  minLines: 4,
                  enabled: !_submitting,
                ),
                const SizedBox(height: 12),
                if (_photo case final ph?)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: SureRadius.all(SureRadius.large),
                        child: Image.file(
                          File(ph.path),
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          style: IconButton.styleFrom(
                            backgroundColor: c.page.withValues(alpha: 0.9),
                          ),
                          onPressed: () => setState(() => _photo = null),
                          icon: Icon(LucideIcons.x, size: 16, color: c.ink),
                        ),
                      ),
                    ],
                  )
                else
                  PressScale(
                    scale: 0.985,
                    onTap: _pickPhoto,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: c.pageFaded,
                        borderRadius: SureRadius.all(SureRadius.large),
                        border: Border.all(color: c.boxBorder),
                      ),
                      child: Column(
                        children: [
                          Icon(LucideIcons.camera, size: 22, color: c.inkFaded),
                          const SizedBox(height: 6),
                          Text(
                            'Add photo evidence (optional)',
                            style: SureText.caption1()
                                .copyWith(color: c.inkFaded),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                SureButton(
                  label: 'Submit Claim',
                  loading: _submitting,
                  onPressed: _submitting ? null : _submit,
                ),
              ] else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.neutralFaded,
                    borderRadius: SureRadius.all(SureRadius.large),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Coverage has ended',
                        style: SureTypography.style(
                          size: 14,
                          weight: SureTypography.bold,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'You can still book a paid repair at any SureStore '
                        'service centre, or extend protection on your next '
                        'purchase.',
                        style: SureTypography.style(
                          size: 12.5,
                          height: 18 / 12.5,
                          color: c.inkFaded,
                        ),
                      ),
                      const SizedBox(height: 12),
                      PressScale(
                        scale: 0.97,
                        onTap: () => context.push(AppRoutes.repairBook),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: SureBrand.darkGreen,
                            borderRadius: SureRadius.all(SureRadius.pill),
                          ),
                          child: Text(
                            'Book a repair',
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
            ],
          ),
        ),
      ],
    );
  }
}
