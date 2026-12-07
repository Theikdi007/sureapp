import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../design_system/components/page_header.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/sure_toast.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../loyalty/data/loyalty_repository.dart';

const _deleteTrashSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 180 150">'
    '<circle cx="90" cy="78" r="66" fill="#F2FCE6"/>'
    '<path d="M30 40 l3 7 7 3 -7 3 -3 7 -3 -7 -7 -3 7 -3z" fill="#A0F04B"/>'
    '<circle cx="152" cy="36" r="4" fill="#73D755"/>'
    '<circle cx="26" cy="112" r="3" fill="#73D755"/>'
    '<rect x="46" y="34" width="88" height="96" rx="14" fill="#fff" stroke="#14372D" stroke-width="3"/>'
    '<circle cx="90" cy="64" r="14" fill="#A0F04B" stroke="#14372D" stroke-width="3"/>'
    '<path d="M68 104 c4 -12 14 -18 22 -18 s18 6 22 18" fill="none" stroke="#14372D" stroke-width="3" stroke-linecap="round"/>'
    '<rect x="62" y="114" width="56" height="5" rx="2.5" fill="#E3E7EA"/>'
    '<circle cx="132" cy="112" r="22" fill="#E22C2C" stroke="#fff" stroke-width="4"/>'
    '<path d="M123 105 h18 M127 105 v-3 h10 v3 M125 105 l1.5 15 h11 l1.5 -15" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>';

const _deleteDoneSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 180 150">'
    '<circle cx="90" cy="78" r="66" fill="#F2FCE6"/>'
    '<path d="M30 40 l3 7 7 3 -7 3 -3 7 -3 -7 -7 -3 7 -3z" fill="#A0F04B"/>'
    '<circle cx="152" cy="36" r="4" fill="#73D755"/>'
    '<circle cx="26" cy="112" r="3" fill="#73D755"/>'
    '<rect x="46" y="34" width="88" height="96" rx="14" fill="#fff" stroke="#14372D" stroke-width="3"/>'
    '<circle cx="90" cy="64" r="14" fill="#A0F04B" stroke="#14372D" stroke-width="3"/>'
    '<path d="M68 104 c4 -12 14 -18 22 -18 s18 6 22 18" fill="none" stroke="#14372D" stroke-width="3" stroke-linecap="round"/>'
    '<rect x="62" y="114" width="56" height="5" rx="2.5" fill="#E3E7EA"/>'
    '<circle cx="132" cy="112" r="22" fill="#14372D" stroke="#fff" stroke-width="4"/>'
    '<path d="M122 112 l7 7 13 -14" fill="none" stroke="#A0F04B" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>';

/// Delete Account screen from `Sure App Final.html` (`deleteAcc`).
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final Set<String> _reasons = {};
  bool _agreed = false;
  bool _done = false;

  static const _reasonLabels = [
    "I don't use it anymore",
    'Too many notifications',
    'Privacy concerns',
    'I have another account',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final summary = ref.watch(loyaltySummaryProvider).value;
    final points = NumberFormat('#,##0').format(summary?.points ?? 0);
    final tier = summary?.tierLabel ?? 'Member';

    final loseItems = [
      (LucideIcons.coins, '$points Shopping Points and your $tier level'),
      (LucideIcons.receiptText, 'Order history and invoices'),
      (LucideIcons.shieldCheck, 'TechVault warranty records'),
      (LucideIcons.mapPin, 'Saved addresses and payment methods'),
    ];

    return Scaffold(
      backgroundColor: c.page,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 20),
              children: [
                if (!_done)
                  PageHeader(
                    title: 'Delete account',
                    subtitle: "We're sorry to see you go",
                    onBack: () => context.pop(),
                  ),
                SizedBox(height: _done ? 60 : 12),
                Column(
                  children: [
                    SvgPicture.string(
                      _done ? _deleteDoneSvg : _deleteTrashSvg,
                      width: 180,
                      height: 150,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _done
                          ? 'Deletion requested'
                          : 'Delete your Sure account?',
                      textAlign: TextAlign.center,
                      style: SureTypography.style(
                        size: 22,
                        height: 28 / 22,
                        weight: SureTypography.bold,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 310),
                      child: Text(
                        _done
                            ? 'Your account is now deactivated and will be '
                                  'permanently deleted in 30 days. Changed your '
                                  'mind? Just log back in before then.'
                            : 'This removes your profile and personal data from '
                                  'Sure. Please read what happens before you '
                                  'continue.',
                        textAlign: TextAlign.center,
                        style: SureTypography.style(
                          size: 13,
                          height: 19 / 13,
                          color: c.inkFaded,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!_done) ...[
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xFF2B181A)
                          : const Color(0xFFFEF6F6),
                      borderRadius: SureRadius.all(SureRadius.large),
                      border: Border.all(
                        color: const Color(0xFFE22C2C).withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "What you'll lose",
                          style: SureTypography.style(
                            size: 13,
                            weight: SureTypography.bold,
                            color: const Color(0xFFC82828),
                          ),
                        ),
                        for (final (ic, txt) in loseItems) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                ic,
                                size: 15,
                                color: const Color(0xFFC82828),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  txt,
                                  style: SureTypography.style(
                                    size: 12.5,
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
                  const SizedBox(height: 16),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Why are you leaving? ',
                          style: SureTypography.style(
                            size: 14,
                            weight: SureTypography.bold,
                            color: c.ink,
                          ),
                        ),
                        TextSpan(
                          text: '(optional)',
                          style: SureTypography.style(
                            size: 14,
                            color: c.inkFaded,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in _reasonLabels)
                        PressScale(
                          scale: 0.96,
                          onTap: () => setState(() {
                            if (_reasons.contains(r)) {
                              _reasons.remove(r);
                            } else {
                              _reasons.add(r);
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _reasons.contains(r)
                                  ? SureBrand.darkGreen
                                  : c.raised,
                              borderRadius: SureRadius.all(SureRadius.pill),
                              border: _reasons.contains(r)
                                  ? null
                                  : Border.all(color: c.boxBorder),
                            ),
                            child: Text(
                              r,
                              style: SureTypography.style(
                                size: 13,
                                weight: SureTypography.medium,
                                color: _reasons.contains(r)
                                    ? Colors.white
                                    : c.ink,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: c.neutralFaded,
                      borderRadius: SureRadius.all(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            LucideIcons.info,
                            size: 16,
                            color: c.inkFaded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your account is deactivated right away and '
                            'permanently deleted after 30 days. Log back in '
                            'within 30 days to cancel.',
                            style: SureTypography.style(
                              size: 12.5,
                              height: 18 / 12.5,
                              color: c.inkFaded,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _agreed = !_agreed),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: _agreed
                                ? const Color(0xFFC82828)
                                : c.raised,
                            borderRadius: SureRadius.all(7),
                            border: _agreed
                                ? null
                                : Border.all(
                                    color: c.ink.withValues(alpha: 0.35),
                                    width: 1.5,
                                  ),
                          ),
                          child: _agreed
                              ? const Icon(
                                  LucideIcons.check,
                                  size: 14,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'I understand that deleting my account is permanent '
                            "and my points and history can't be recovered.",
                            style: SureTypography.style(
                              size: 13,
                              height: 19 / 13,
                              color: c.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 16),
            decoration: BoxDecoration(
              color: c.page,
              border: Border(top: BorderSide(color: c.boxBorderFaded)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PressScale(
                  scale: 0.98,
                  onTap: () async {
                    if (_done) {
                      await ref.read(sessionProvider.notifier).signOut();
                      return;
                    }
                    if (!_agreed) {
                      SureToast.show(
                        context,
                        'Please confirm you understand first',
                        icon: LucideIcons.info,
                      );
                      return;
                    }
                    setState(() => _done = true);
                  },
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _done
                          ? SureBrand.darkGreen
                          : (_agreed ? const Color(0xFFDC2626) : c.disabled),
                      borderRadius: SureRadius.all(SureRadius.pill),
                    ),
                    child: Text(
                      _done ? 'Done' : 'Delete my account',
                      style: SureTypography.style(
                        size: 16,
                        weight: SureTypography.bold,
                        color: (_done || _agreed)
                            ? Colors.white
                            : c.disabledInk,
                      ),
                    ),
                  ),
                ),
                if (!_done) ...[
                  const SizedBox(height: 8),
                  PressScale(
                    scale: 0.98,
                    onTap: () => context.pop(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Keep my account',
                        style: SureTypography.style(
                          size: 15,
                          weight: FontWeight.w700,
                          color: c.primaryInk,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
