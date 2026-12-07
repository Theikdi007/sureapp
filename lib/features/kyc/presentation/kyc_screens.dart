import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/router/routes.dart';
import '../../../design_system/components/page_header.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/sure_text_field.dart';
import '../../../design_system/components/sure_toast.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../profile/presentation/profile_providers.dart';
import 'kyc_state.dart';

const _kycFrontSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 168">'
    '<rect width="340" height="168" fill="#E9EDF1"/>'
    '<g transform="translate(60 22)">'
    '<rect width="220" height="124" rx="12" fill="#F7E3EC" stroke="#D9B3C6"/>'
    '<rect x="14" y="14" width="192" height="12" rx="3" fill="#C98AA8"/>'
    '<rect x="14" y="38" width="56" height="70" rx="6" fill="#fff"/>'
    '<circle cx="42" cy="62" r="13" fill="#6B7280"/>'
    '<path d="M22 104c3-14 12-20 20-20s17 6 20 20z" fill="#6B7280"/>'
    '<rect x="82" y="42" width="110" height="7" rx="3" fill="#B98AA0"/>'
    '<rect x="82" y="58" width="90" height="7" rx="3" fill="#B98AA0"/>'
    '<rect x="82" y="74" width="104" height="7" rx="3" fill="#B98AA0"/>'
    '<rect x="82" y="90" width="70" height="7" rx="3" fill="#B98AA0"/>'
    '</g></svg>';

const _kycBackSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 168">'
    '<rect width="340" height="168" fill="#E9EDF1"/>'
    '<g transform="translate(60 22)">'
    '<rect width="220" height="124" rx="12" fill="#F7E3EC" stroke="#D9B3C6"/>'
    '<rect x="16" y="18" width="130" height="7" rx="3" fill="#B98AA0"/>'
    '<rect x="16" y="34" width="150" height="7" rx="3" fill="#B98AA0"/>'
    '<rect x="16" y="50" width="110" height="7" rx="3" fill="#B98AA0"/>'
    '<circle cx="182" cy="44" r="20" fill="none" stroke="#C98AA8" stroke-width="3"/>'
    '<g fill="#4B5563">'
    '<rect x="16" y="82" width="3" height="26"/><rect x="22" y="82" width="2" height="26"/>'
    '<rect x="27" y="82" width="4" height="26"/><rect x="34" y="82" width="2" height="26"/>'
    '<rect x="39" y="82" width="3" height="26"/><rect x="45" y="82" width="5" height="26"/>'
    '<rect x="53" y="82" width="2" height="26"/><rect x="58" y="82" width="3" height="26"/>'
    '<rect x="64" y="82" width="2" height="26"/><rect x="69" y="82" width="4" height="26"/>'
    '<rect x="76" y="82" width="2" height="26"/><rect x="81" y="82" width="3" height="26"/>'
    '</g></g></svg>';

const _kycSelfieSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 168">'
    '<rect width="340" height="168" fill="#DDE7EF"/>'
    '<circle cx="170" cy="62" r="30" fill="#C9A27E"/>'
    '<path d="M140 52c2-22 18-30 30-30s28 8 30 30c-8-6-18-10-30-10s-22 4-30 10z" fill="#2F2A26"/>'
    '<path d="M110 168c6-40 30-58 60-58s54 18 60 58z" fill="#2E5E4E"/>'
    '<g transform="translate(150 108) rotate(-6)">'
    '<rect width="70" height="44" rx="5" fill="#F7E3EC" stroke="#D9B3C6"/>'
    '<rect x="6" y="8" width="18" height="24" rx="2" fill="#fff"/>'
    '<rect x="30" y="10" width="32" height="4" rx="2" fill="#B98AA0"/>'
    '<rect x="30" y="19" width="26" height="4" rx="2" fill="#B98AA0"/>'
    '<rect x="30" y="28" width="30" height="4" rx="2" fill="#B98AA0"/>'
    '</g></svg>';

// ─── 1. KYC INTRO ────────────────────────────────────────────────────────────

class KycIntroScreen extends ConsumerWidget {
  const KycIntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final profile = ref.watch(profileProvider).value;

    const perks = [
      (
        LucideIcons.shieldCheck,
        'Keep your account safe',
        'Protects your points and orders from unauthorised access.',
      ),
      (
        LucideIcons.gift,
        'Unlock loyalty & services',
        'Full point earning, transfers, warranty claims and installment plans.',
      ),
      (
        LucideIcons.zap,
        'Takes about 2 minutes',
        'Just your ID and a quick selfie. Most checks finish within 24 hours.',
      ),
    ];

    return Scaffold(
      backgroundColor: c.page,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 20),
              children: [
                PageHeader(
                  title: 'Account Verification',
                  subtitle: 'Verify once, enjoy everything',
                  onBack: () => context.pop(),
                ),
                const SizedBox(height: 16),
                Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        borderRadius: SureRadius.all(SureRadius.xl),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFC8F882), Color(0xFF73D755)],
                        ),
                      ),
                      child: const Icon(
                        LucideIcons.shieldCheck,
                        size: 36,
                        color: SureBrand.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Verify your identity',
                      style: SureTypography.style(
                        size: 22,
                        weight: SureTypography.bold,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Text(
                        'A quick one-time check keeps your account safe and '
                        'unlocks the full Sure experience.',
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
                const SizedBox(height: 20),
                for (var i = 0; i < perks.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: SureRadius.all(SureRadius.large),
                      border: Border.all(color: c.boxBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.primaryFaded,
                            borderRadius: SureRadius.all(SureRadius.medium),
                          ),
                          child: Icon(
                            perks[i].$1,
                            size: 20,
                            color: c.primaryInk,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                perks[i].$2,
                                style: SureTypography.style(
                                  size: 14,
                                  weight: SureTypography.bold,
                                  color: c.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                perks[i].$3,
                                style: SureTypography.style(
                                  size: 12,
                                  height: 17 / 12,
                                  color: c.inkFaded,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          _KycFooter(
            bottom: bottom,
            showLockNote: true,
            label: 'Get started',
            enabled: true,
            onPressed: () {
              ref.read(kycProvider.notifier).prefill(
                name: profile?.name,
                phone: profile?.phone,
              );
              context.push(AppRoutes.kycForm);
            },
          ),
        ],
      ),
    );
  }
}

// ─── 2. KYC FORM (Step 1 of 2) ───────────────────────────────────────────────

class KycFormScreen extends ConsumerStatefulWidget {
  const KycFormScreen({super.key});

  @override
  ConsumerState<KycFormScreen> createState() => _KycFormScreenState();
}

class _KycFormScreenState extends ConsumerState<KycFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _dob;
  late final TextEditingController _addr;
  late final TextEditingController _docNo;

  @override
  void initState() {
    super.initState();
    final f = ref.read(kycProvider).form;
    _name = TextEditingController(text: f.fullName);
    _phone = TextEditingController(text: f.phone);
    _dob = TextEditingController(text: f.dob);
    _addr = TextEditingController(text: f.address);
    _docNo = TextEditingController(text: f.docNumber);

    void sync() {
      ref.read(kycProvider.notifier).updateForm(
        (cur) => cur.copyWith(
          fullName: _name.text,
          phone: _phone.text,
          dob: _dob.text,
          address: _addr.text,
          docNumber: _docNo.text,
        ),
      );
    }

    _name.addListener(sync);
    _phone.addListener(sync);
    _dob.addListener(sync);
    _addr.addListener(sync);
    _docNo.addListener(sync);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _dob.dispose();
    _addr.dispose();
    _docNo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final f = ref.watch(kycProvider).form;

    const tips = [
      'Use your original ID, not a photocopy',
      'Good lighting, no glare',
      'All four corners visible',
      'Face clearly visible in the selfie',
    ];

    return Scaffold(
      backgroundColor: c.page,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 20),
              children: [
                PageHeader(
                  title: 'Account Verification',
                  subtitle: 'Personal information',
                  onBack: () => context.pop(),
                ),
                const SizedBox(height: 16),
                _StepBar(step: 1, label: 'Personal info', fraction: 0.5),
                const SizedBox(height: 16),
                Text(
                  'Tell us about you',
                  style: SureTypography.style(
                    size: 20,
                    weight: SureTypography.bold,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Match the details on your official ID exactly.',
                  style: SureTypography.style(size: 13, color: c.inkFaded),
                ),
                const SizedBox(height: 16),
                _FieldLabel('Full name'),
                SureTextField(
                  controller: _name,
                  placeholder: 'As shown on your ID',
                ),
                const SizedBox(height: 14),
                _FieldLabel('Phone number'),
                SureTextField(
                  controller: _phone,
                  placeholder: '09 xxx xxx xxx',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                _FieldLabel('Date of birth'),
                SureTextField(controller: _dob, placeholder: 'DD/MM/YYYY'),
                const SizedBox(height: 14),
                _FieldLabel('Gender'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final g in const ['Male', 'Female', 'Other'])
                      _PillChip(
                        label: g,
                        selected: f.gender == g,
                        onTap: () => ref.read(kycProvider.notifier).updateForm(
                          (cur) => cur.copyWith(gender: g),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                _FieldLabel('Address'),
                SureTextField(
                  controller: _addr,
                  placeholder: 'House no., street, township, city',
                ),
                const SizedBox(height: 14),
                _FieldLabel('ID type'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final dt in KycDocType.values)
                      _PillChip(
                        label: dt.label,
                        selected: f.docType == dt,
                        onTap: () => ref.read(kycProvider.notifier).updateForm(
                          (cur) => cur.copyWith(docType: dt),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                _FieldLabel(f.docType.numberLabel),
                SureTextField(
                  controller: _docNo,
                  placeholder: f.docType.numberPlaceholder,
                ),
                const SizedBox(height: 16),
                _FieldLabel('Upload photos'),
                _UploadSlot(
                  label: 'ID front side',
                  hint: 'Tap to take a photo or upload',
                  icon: LucideIcons.camera,
                  uploaded: f.frontUploaded,
                  previewSvg: _kycFrontSvg,
                  onTap: () => ref.read(kycProvider.notifier).updateForm(
                    (cur) => cur.copyWith(frontUploaded: !cur.frontUploaded),
                  ),
                ),
                const SizedBox(height: 12),
                _UploadSlot(
                  label: 'ID back side',
                  hint: 'Tap to take a photo or upload',
                  icon: LucideIcons.camera,
                  uploaded: f.backUploaded,
                  previewSvg: _kycBackSvg,
                  onTap: () => ref.read(kycProvider.notifier).updateForm(
                    (cur) => cur.copyWith(backUploaded: !cur.backUploaded),
                  ),
                ),
                const SizedBox(height: 12),
                _UploadSlot(
                  label: 'Selfie holding your ID',
                  hint: 'Face and ID both clearly visible',
                  icon: LucideIcons.scanFace,
                  uploaded: f.selfieUploaded,
                  previewSvg: _kycSelfieSvg,
                  onTap: () => ref.read(kycProvider.notifier).updateForm(
                    (cur) => cur.copyWith(selfieUploaded: !cur.selfieUploaded),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: dark ? c.primaryFaded : const Color(0xFFF7FDEF),
                    borderRadius: SureRadius.all(SureRadius.large),
                    border: Border.all(
                      color: const Color(0xFF73D755).withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.lightbulb,
                            size: 15,
                            color: c.primaryInk,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Tips for a quick approval',
                            style: SureTypography.style(
                              size: 13,
                              weight: SureTypography.bold,
                              color: c.primaryInk,
                            ),
                          ),
                        ],
                      ),
                      for (final tp in tips) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              LucideIcons.circleCheck,
                              size: 13,
                              color: c.primaryInk,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                tp,
                                style: SureTypography.style(
                                  size: 12,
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
              ],
            ),
          ),
          _KycFooter(
            bottom: bottom,
            label: 'Continue',
            enabled: f.isFormReady,
            onPressed: () {
              if (!f.isFormReady) {
                SureToast.show(
                  context,
                  'Please fill in your details and add all 3 photos',
                  icon: LucideIcons.info,
                );
                return;
              }
              context.push(AppRoutes.kycReview);
            },
          ),
        ],
      ),
    );
  }
}

// ─── 3. KYC REVIEW (Step 2 of 2) ─────────────────────────────────────────────

class KycReviewScreen extends ConsumerWidget {
  const KycReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final f = ref.watch(kycProvider).form;

    final rows = [
      (LucideIcons.user, 'Full name', f.fullName.isEmpty ? '-' : f.fullName),
      (LucideIcons.phone, 'Phone', f.phone.isEmpty ? '-' : f.phone),
      (LucideIcons.cake, 'Date of birth', f.dob.isEmpty ? '-' : f.dob),
      (LucideIcons.users, 'Gender', f.gender.isEmpty ? '-' : f.gender),
      (LucideIcons.mapPin, 'Address', f.address.isEmpty ? '-' : f.address),
      (
        LucideIcons.idCard,
        f.docType.label,
        f.docNumber.isEmpty ? '-' : f.docNumber,
      ),
    ];

    return Scaffold(
      backgroundColor: c.page,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 20),
              children: [
                PageHeader(
                  title: 'Account Verification',
                  subtitle: 'Review & submit',
                  onBack: () => context.pop(),
                ),
                const SizedBox(height: 16),
                _StepBar(step: 2, label: 'Review', fraction: 1.0),
                const SizedBox(height: 16),
                Text(
                  'Check your details',
                  style: SureTypography.style(
                    size: 20,
                    weight: SureTypography.bold,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Make sure everything matches your ID.',
                  style: SureTypography.style(size: 13, color: c.inkFaded),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: SureRadius.all(SureRadius.large),
                    border: Border.all(color: c.boxBorder),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < rows.length; i++) ...[
                        if (i > 0) Divider(height: 1, color: c.boxBorderFaded),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(rows[i].$1, size: 16, color: c.inkFaded),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rows[i].$2.toUpperCase(),
                                      style: SureTypography.style(
                                        size: 11,
                                        weight: FontWeight.w600,
                                        letterSpacing: 0.44,
                                        color: c.inkFaded,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      rows[i].$3,
                                      style: SureTypography.style(
                                        size: 14,
                                        weight: FontWeight.w600,
                                        color: c.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: PressScale(
                    scale: 0.96,
                    onTap: () => context.pop(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.pencil, size: 14, color: c.primaryInk),
                        const SizedBox(width: 4),
                        Text(
                          'Edit details',
                          style: SureTypography.style(
                            size: 13,
                            weight: FontWeight.w700,
                            color: c.primaryInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final svg in const [
                      _kycFrontSvg,
                      _kycBackSvg,
                      _kycSelfieSvg,
                    ]) ...[
                      if (svg != _kycFrontSvg) const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: SureRadius.all(14),
                          child: SizedBox(
                            height: 84,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                SvgPicture.string(svg, fit: BoxFit.cover),
                                Positioned(
                                  left: 6,
                                  top: 6,
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: const BoxDecoration(
                                      color: SureBrand.darkGreen,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      LucideIcons.circleCheck,
                                      size: 13,
                                      color: SureBrand.neon,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: dark ? c.primaryFaded : const Color(0xFFF7FDEF),
                    borderRadius: SureRadius.all(SureRadius.large),
                    border: Border.all(
                      color: const Color(0xFF73D755).withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Consent & declaration',
                        style: SureTypography.style(
                          size: 14,
                          weight: SureTypography.bold,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ConsentRow(
                        checked: f.consentAccurate,
                        text:
                            'I confirm these details are accurate and match my ID.',
                        onTap: () => ref.read(kycProvider.notifier).updateForm(
                          (cur) => cur.copyWith(
                            consentAccurate: !cur.consentAccurate,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ConsentRow(
                        checked: f.consentTerms,
                        text:
                            'I agree to the Terms of Service and Privacy Policy '
                            'for processing my identity data.',
                        onTap: () => ref.read(kycProvider.notifier).updateForm(
                          (cur) =>
                              cur.copyWith(consentTerms: !cur.consentTerms),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _KycFooter(
            bottom: bottom,
            showLockNote: true,
            label: 'Submit verification',
            enabled: f.isConsentReady,
            onPressed: () {
              if (!f.isConsentReady) {
                SureToast.show(
                  context,
                  'Please tick both boxes to continue',
                  icon: LucideIcons.info,
                );
                return;
              }
              ref.read(kycProvider.notifier).submit();
              context.go(AppRoutes.profile);
              context.push(AppRoutes.kycStatus);
            },
          ),
        ],
      ),
    );
  }
}

// ─── 4. KYC STATUS ───────────────────────────────────────────────────────────

class KycStatusScreen extends ConsumerWidget {
  const KycStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final status = ref.watch(kycProvider).status;

    final (
      String sub,
      IconData icon,
      Color bg,
      Color fg,
      Color ring,
      Color titleColor,
      String title,
      String text,
      Color listBg,
      Color listBorder,
      Color listTitleColor,
      String listTitle,
      List<(IconData, String)> list,
      String primaryLabel,
      String? secondaryLabel,
    ) = switch (status) {
      KycStatus.verified => (
        'Verified',
        LucideIcons.badgeCheck,
        SureBrand.neon,
        SureBrand.darkGreen,
        SureBrand.neon.withValues(alpha: 0.25),
        dark ? SureBrand.neon : SureBrand.darkGreen,
        "You're verified!",
        'Your identity is confirmed. Everything on Sure is now unlocked for you.',
        dark ? c.primaryFaded : const Color(0xFFF7FDEF),
        const Color(0xFF73D755).withValues(alpha: 0.3),
        dark ? SureBrand.neon : SureBrand.darkGreen,
        'Now unlocked',
        const [
          (LucideIcons.coins, 'Earn and redeem points without limits'),
          (LucideIcons.arrowLeftRight, 'Transfer points to friends & family'),
          (
            LucideIcons.shieldCheck,
            'TechVault warranty claims & installments',
          ),
        ],
        'Back to profile',
        null,
      ),
      KycStatus.rejected => (
        'Action needed',
        LucideIcons.x,
        const Color(0xFFFEE2E2),
        const Color(0xFFC82828),
        const Color(0x1FE22C2C),
        const Color(0xFFC82828),
        "We couldn't verify you",
        "Something didn't match or wasn't clear enough. Please check your "
            'documents and try again.',
        dark ? const Color(0xFF2B181A) : const Color(0xFFFEF2F2),
        const Color(0x40E22C2C),
        const Color(0xFFC82828),
        'Common reasons',
        const [
          (LucideIcons.sun, 'Glare covering important details'),
          (LucideIcons.calendarX, 'ID expired or not supported'),
          (LucideIcons.focus, 'Blurry or cropped photo'),
        ],
        'Try again',
        'Contact support',
      ),
      _ => (
        'Under review',
        LucideIcons.hourglass,
        const Color(0xFFFFF3D8),
        const Color(0xFFBA7800),
        const Color(0x26EE9A00),
        c.ink,
        'Your verification is under review',
        "Thanks! We're checking your details. This usually takes less than "
            "24 hours and we'll notify you as soon as it's done.",
        dark ? const Color(0xFF282214) : const Color(0xFFFFFAEE),
        const Color(0x40EE9A00),
        const Color(0xFFBA7800),
        'What happens next',
        const [
          (LucideIcons.bell, "You'll get a notification with the result"),
          (LucideIcons.shoppingBag, 'You can keep shopping as usual'),
          (LucideIcons.gift, 'Benefits unlock right after approval'),
        ],
        'Back to profile',
        null,
      ),
    };

    return Scaffold(
      backgroundColor: c.page,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 20),
              children: [
                PageHeader(
                  title: 'Account Verification',
                  subtitle: sub,
                  onBack: () => context.pop(),
                ),
                const SizedBox(height: 24),
                Column(
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: ring,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: bg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 30, color: fg),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: SureTypography.style(
                        size: 22,
                        height: 28 / 22,
                        weight: SureTypography.bold,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Text(
                        text,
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
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: listBg,
                    borderRadius: SureRadius.all(SureRadius.large),
                    border: Border.all(color: listBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listTitle,
                        style: SureTypography.style(
                          size: 13,
                          weight: SureTypography.bold,
                          color: listTitleColor,
                        ),
                      ),
                      for (final (liIcon, liText) in list) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(liIcon, size: 15, color: listTitleColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                liText,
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
                if (status == KycStatus.pending) ...[
                  const SizedBox(height: 20),
                  Column(
                    children: [
                      Text(
                        'PROTOTYPE · SIMULATE RESULT',
                        style: SureTypography.style(
                          size: 11,
                          weight: FontWeight.w600,
                          letterSpacing: 0.66,
                          color: c.inkFaded,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PressScale(
                            scale: 0.96,
                            onTap: () {
                              ref
                                  .read(kycProvider.notifier)
                                  .setStatus(KycStatus.verified);
                              SureToast.show(
                                context,
                                'Verification approved',
                                icon: LucideIcons.badgeCheck,
                                color: SureToastColor.positive,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: c.primaryFaded,
                                borderRadius: SureRadius.all(SureRadius.pill),
                              ),
                              child: Text(
                                'Approve',
                                style: SureTypography.style(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: c.primaryInk,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          PressScale(
                            scale: 0.96,
                            onTap: () => ref
                                .read(kycProvider.notifier)
                                .setStatus(KycStatus.rejected),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEECEC),
                                borderRadius: SureRadius.all(SureRadius.pill),
                              ),
                              child: Text(
                                'Reject',
                                style: SureTypography.style(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: const Color(0xFFC82828),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          _KycFooter(
            bottom: bottom,
            label: primaryLabel,
            enabled: true,
            secondaryLabel: secondaryLabel,
            onSecondary: secondaryLabel == null
                ? null
                : () => context.push(AppRoutes.assistant),
            onPressed: () {
              if (status == KycStatus.rejected) {
                ref.read(kycProvider.notifier).resetUploadsForRetry();
                context.pushReplacement(AppRoutes.kycForm);
              } else {
                context.go(AppRoutes.profile);
              }
            },
          ),
        ],
      ),
    );
  }
}

// ─── Shared KYC Widgets ──────────────────────────────────────────────────────

class _StepBar extends StatelessWidget {
  const _StepBar({
    required this.step,
    required this.label,
    required this.fraction,
  });

  final int step;
  final String label;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Step $step of 2',
              style: SureText.caption1().copyWith(color: c.inkFaded),
            ),
            Text(
              label,
              style: SureTypography.style(
                size: 12,
                weight: FontWeight.w600,
                color: c.primaryInk,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: SureRadius.all(SureRadius.pill),
          child: Container(
            height: 6,
            color: c.neutralFaded,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [SureBrand.neon, SureBrand.fresh],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: SureTypography.style(
        size: 13,
        weight: FontWeight.w600,
        color: context.colors.ink,
      ),
    ),
  );
}

class _PillChip extends StatelessWidget {
  const _PillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PressScale(
      scale: 0.96,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? SureBrand.darkGreen : c.raised,
          borderRadius: SureRadius.all(SureRadius.pill),
          border: selected ? null : Border.all(color: c.boxBorder),
        ),
        child: Text(
          label,
          style: SureTypography.style(
            size: 13,
            weight: FontWeight.w600,
            color: selected ? Colors.white : c.ink,
          ),
        ),
      ),
    );
  }
}

class _UploadSlot extends StatelessWidget {
  const _UploadSlot({
    required this.label,
    required this.hint,
    required this.icon,
    required this.uploaded,
    required this.previewSvg,
    required this.onTap,
  });

  final String label;
  final String hint;
  final IconData icon;
  final bool uploaded;
  final String previewSvg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PressScale(
      scale: 0.985,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: SureRadius.all(SureRadius.large),
        child: Container(
          height: 168,
          width: double.infinity,
          decoration: BoxDecoration(
            color: uploaded
                ? c.neutralFaded
                : (dark ? c.primaryFaded : const Color(0xFFFAFDF7)),
            borderRadius: SureRadius.all(SureRadius.large),
            border: uploaded
                ? null
                : Border.all(
                    color: SureBrand.darkGreen.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
          ),
          child: uploaded
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    SvgPicture.string(previewSvg, fit: BoxFit.cover),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: SureBrand.darkGreen,
                          borderRadius: SureRadius.all(SureRadius.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.circleCheck,
                              size: 13,
                              color: SureBrand.neon,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              label,
                              style: SureTypography.style(
                                size: 11.5,
                                weight: FontWeight.w700,
                                color: SureBrand.neon,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: SureRadius.all(SureRadius.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.refreshCw,
                              size: 13,
                              color: Color(0xFF14161B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Retake',
                              style: SureTypography.style(
                                size: 12,
                                weight: FontWeight.w700,
                                color: const Color(0xFF14161B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: c.primaryFaded,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 22, color: c.primaryInk),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: SureTypography.style(
                        size: 14,
                        weight: FontWeight.w700,
                        color: c.primaryInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hint,
                      style: SureTypography.style(
                        size: 12,
                        weight: SureTypography.medium,
                        color: c.inkFaded,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ConsentRow extends StatelessWidget {
  const _ConsentRow({
    required this.checked,
    required this.text,
    required this.onTap,
  });

  final bool checked;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: checked ? SureBrand.darkGreen : c.raised,
              borderRadius: SureRadius.all(7),
              border: checked
                  ? null
                  : Border.all(
                      color: SureBrand.darkGreen.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
            ),
            child: checked
                ? const Icon(LucideIcons.check, size: 14, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: SureTypography.style(
                size: 12.5,
                height: 18 / 12.5,
                color: c.inkFaded,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KycFooter extends StatelessWidget {
  const _KycFooter({
    required this.bottom,
    required this.label,
    required this.enabled,
    required this.onPressed,
    this.showLockNote = false,
    this.secondaryLabel,
    this.onSecondary,
  });

  final double bottom;
  final String label;
  final bool enabled;
  final VoidCallback onPressed;
  final bool showLockNote;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 16),
      decoration: BoxDecoration(
        color: c.page,
        border: Border(top: BorderSide(color: c.boxBorderFaded)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLockNote) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.lock, size: 13, color: c.inkFaded),
                const SizedBox(width: 6),
                Text(
                  'Your data is encrypted and stored securely',
                  style: SureText.caption1().copyWith(color: c.inkFaded),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          PressScale(
            scale: 0.98,
            onTap: onPressed,
            child: Container(
              width: double.infinity,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: enabled ? SureBrand.darkGreen : c.disabled,
                borderRadius: SureRadius.all(SureRadius.pill),
              ),
              child: Text(
                label,
                style: SureTypography.style(
                  size: 16,
                  weight: SureTypography.bold,
                  color: enabled ? Colors.white : c.disabledInk,
                ),
              ),
            ),
          ),
          if (secondaryLabel != null && onSecondary != null) ...[
            const SizedBox(height: 8),
            PressScale(
              scale: 0.98,
              onTap: onSecondary,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  secondaryLabel!,
                  style: SureTypography.style(
                    size: 14,
                    weight: FontWeight.w700,
                    color: c.primaryInk,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
