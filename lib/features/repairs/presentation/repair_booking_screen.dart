import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/router/routes.dart';
import '../../../design_system/components/page_header.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/service_components.dart'
    show SureTextArea;
import '../../../design_system/components/sure_toast.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../cart/presentation/location_sheet.dart'
    show deliveryAddressProvider;
import '../../warranty/presentation/warranty_providers.dart';

class _RepairDevice {
  const _RepairDevice({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.underWarranty,
    required this.icon,
  });

  final String id;
  final String label;
  final String subtitle;
  final bool underWarranty;
  final IconData icon;
}

/// Book a Repair screen from `Sure App Final.html` (`repairBook`).
class RepairBookingScreen extends ConsumerStatefulWidget {
  const RepairBookingScreen({super.key, this.initialDevice});

  final String? initialDevice;

  @override
  ConsumerState<RepairBookingScreen> createState() =>
      _RepairBookingScreenState();
}

class _RepairBookingScreenState extends ConsumerState<RepairBookingScreen> {
  String? _deviceId;
  final Set<String> _issues = {};
  final _note = TextEditingController();
  String? _method; // 'store' | 'pickup'
  String? _store;
  String? _day;
  String? _slot;
  bool _done = false;
  String _bookingId = '';

  static const _fallbackDevices = [
    _RepairDevice(
      id: 'iphone',
      label: 'iPhone 17 Pro',
      subtitle: 'Under warranty · 150 days left',
      underWarranty: true,
      icon: LucideIcons.smartphone,
    ),
    _RepairDevice(
      id: 'sony',
      label: 'Sony WH-1000XM5',
      subtitle: 'Warranty expired',
      underWarranty: false,
      icon: LucideIcons.headphones,
    ),
    _RepairDevice(
      id: 'watch',
      label: 'Watch 3',
      subtitle: 'Bought 02 Feb 2026',
      underWarranty: false,
      icon: LucideIcons.watch,
    ),
  ];

  static const _issueLabels = [
    'Cracked screen',
    'Battery drains fast',
    "Won't charge",
    'Camera issue',
    'Sound problem',
    'Water damage',
    'Other',
  ];

  static const _stores = ['Hleden', 'Kamayut', 'Junction City'];
  static const _days = [
    'Thu 4 Dec',
    'Fri 5 Dec',
    'Sat 6 Dec',
    'Mon 8 Dec',
    'Tue 9 Dec',
  ];
  static const _slots = ['10:00 AM', '1:00 PM', '4:00 PM'];

  @override
  void initState() {
    super.initState();
    _deviceId = widget.initialDevice;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  List<_RepairDevice> _devicesFromPlans() {
    final plans = ref.watch(warrantyPlansProvider).value;
    if (plans != null && plans.isNotEmpty) {
      return [
        for (final p in plans)
          _RepairDevice(
            id: p.id,
            label: p.device,
            subtitle: p.active
                ? 'Under warranty · ${p.expiryText}'
                : p.expiryText,
            underWarranty: p.active,
            icon: LucideIcons.smartphone,
          ),
      ];
    }
    return _fallbackDevices;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final devices = _devicesFromPlans();
    final selectedDev = devices.where((d) => d.id == _deviceId).firstOrNull;
    final warr = selectedDev?.underWarranty ?? false;
    final ready =
        selectedDev != null &&
        _issues.isNotEmpty &&
        _method != null &&
        (_method == 'pickup' || _store != null) &&
        _day != null &&
        _slot != null;
    final addr =
        ref.watch(deliveryAddressProvider)?.shortLabel ?? 'your saved address';

    return Scaffold(
      backgroundColor: c.page,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 24),
              children: [
                PageHeader(
                  title: _done ? 'Repair booked' : 'Book a Repair',
                  subtitle: _done
                      ? 'Booking $_bookingId'
                      : 'Takes about a minute',
                  onBack: () => context.pop(),
                ),
                const SizedBox(height: 20),
                if (!_done) ...[
                  _StepTitle(number: 1, title: 'Which device?'),
                  const SizedBox(height: 10),
                  for (var i = 0; i < devices.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    _DeviceOption(
                      device: devices[i],
                      selected: _deviceId == devices[i].id,
                      onTap: () => setState(() => _deviceId = devices[i].id),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _StepTitle(number: 2, title: "What's wrong?"),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final label in _issueLabels)
                        _SelectPill(
                          label: label,
                          selected: _issues.contains(label),
                          onTap: () => setState(() {
                            if (_issues.contains(label)) {
                              _issues.remove(label);
                            } else {
                              _issues.add(label);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SureTextArea(
                    controller: _note,
                    placeholder: 'Tell us more (optional)',
                    minLines: 3,
                  ),
                  const SizedBox(height: 20),
                  _StepTitle(number: 3, title: 'How would you like it fixed?'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MethodCard(
                          icon: LucideIcons.store,
                          title: 'Drop off at store',
                          subtitle: 'Walk in to any SureStore service centre',
                          selected: _method == 'store',
                          onTap: () => setState(() => _method = 'store'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MethodCard(
                          icon: LucideIcons.truck,
                          title: 'Free pickup',
                          subtitle: 'We collect and return it to your door',
                          selected: _method == 'pickup',
                          onTap: () => setState(() => _method = 'pickup'),
                        ),
                      ),
                    ],
                  ),
                  if (_method == 'store') ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in _stores)
                          _SelectPill(
                            label: s,
                            selected: _store == s,
                            onTap: () => setState(() => _store = s),
                          ),
                      ],
                    ),
                  ],
                  if (_method == 'pickup') ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: c.neutralFaded,
                        borderRadius: SureRadius.all(SureRadius.medium),
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.mapPin, size: 14, color: c.inkFaded),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pickup from $addr',
                              style: SureTypography.style(
                                size: 12.5,
                                color: c.inkFaded,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _StepTitle(number: 4, title: 'Pick a time'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final d in _days)
                        _SelectPill(
                          label: d,
                          selected: _day == d,
                          onTap: () => setState(() => _day = d),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final sl in _slots)
                        _SelectPill(
                          label: sl,
                          selected: _slot == sl,
                          onTap: () => setState(() => _slot = sl),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: warr
                          ? (dark ? c.primaryFaded : const Color(0xFFEAFAD6))
                          : c.neutralFaded,
                      borderRadius: SureRadius.all(SureRadius.large),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: c.raised,
                            borderRadius: SureRadius.all(SureRadius.medium),
                          ),
                          child: Icon(
                            LucideIcons.receiptText,
                            size: 18,
                            color: c.primaryInk,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Estimated cost',
                                style: SureText.caption1()
                                    .copyWith(color: c.inkFaded),
                              ),
                              Text(
                                selectedDev == null
                                    ? 'Select a device'
                                    : warr
                                    ? 'Free'
                                    : 'From 35,000 MMK',
                                style: SureTypography.style(
                                  size: 16,
                                  weight: SureTypography.black,
                                  color: c.primaryInk,
                                ),
                              ),
                              Text(
                                selectedDev == null
                                    ? "We'll show a price estimate here"
                                    : warr
                                    ? 'Covered by your TechVault warranty'
                                    : 'Final price confirmed after diagnosis',
                                style: SureTypography.style(
                                  size: 11.5,
                                  color: c.inkFaded,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Column(
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: SureBrand.neon.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            color: SureBrand.neon,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            LucideIcons.check,
                            size: 30,
                            color: SureBrand.darkGreen,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Repair booked!',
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
                          "We'll send a reminder before your appointment. You "
                          'can follow every step in Repair Tracker.',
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
                    decoration: BoxDecoration(
                      borderRadius: SureRadius.all(SureRadius.large),
                      border: Border.all(color: c.boxBorderFaded),
                    ),
                    child: Column(
                      children: [
                        for (final (i, row) in [
                          ('Booking ID', _bookingId),
                          ('Device', selectedDev?.label ?? ''),
                          ('Issue', _issues.join(', ')),
                          (
                            'Service',
                            _method == 'pickup'
                                ? 'Free pickup'
                                : '${_store ?? ''} store',
                          ),
                          ('When', '${_day ?? ''} · ${_slot ?? ''}'),
                          (
                            'Estimated cost',
                            warr ? 'Free (warranty)' : 'From 35,000 MMK',
                          ),
                        ].indexed) ...[
                          if (i > 0) Divider(height: 1, color: c.boxBorderFaded),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  row.$1,
                                  style: SureTypography.style(
                                    size: 13,
                                    color: c.inkFaded,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    row.$2,
                                    textAlign: TextAlign.right,
                                    style: SureTypography.style(
                                      size: 13,
                                      weight: FontWeight.w700,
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
            child: PressScale(
              scale: 0.98,
              onTap: () {
                if (_done) {
                  context.go(AppRoutes.support);
                  return;
                }
                if (!ready) {
                  SureToast.show(
                    context,
                    'Please choose a device, issue, service and time',
                    icon: LucideIcons.info,
                  );
                  return;
                }
                final id = 'RPR-${2040 + math.Random().nextInt(50)}';
                setState(() {
                  _done = true;
                  _bookingId = id;
                });
              },
              child: Container(
                width: double.infinity,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: (_done || ready) ? SureBrand.darkGreen : c.disabled,
                  borderRadius: SureRadius.all(SureRadius.pill),
                ),
                child: Text(
                  _done ? 'Back to Support' : 'Book repair',
                  style: SureTypography.style(
                    size: 16,
                    weight: SureTypography.bold,
                    color: (_done || ready) ? Colors.white : c.disabledInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.number, required this.title});

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: SureBrand.darkGreen,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          '$number',
          style: SureTypography.style(
            size: 11,
            weight: SureTypography.black,
            color: SureBrand.neon,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        title,
        style: SureTypography.style(
          size: 15,
          weight: SureTypography.bold,
          color: context.colors.ink,
        ),
      ),
    ],
  );
}

class _DeviceOption extends StatelessWidget {
  const _DeviceOption({
    required this.device,
    required this.selected,
    required this.onTap,
  });

  final _RepairDevice device;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PressScale(
      scale: 0.985,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: c.raised,
          borderRadius: SureRadius.all(SureRadius.large),
          border: Border.all(
            color: selected ? SureBrand.darkGreen : c.boxBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.neutralFaded,
                borderRadius: SureRadius.all(SureRadius.medium),
              ),
              child: Icon(device.icon, size: 20, color: c.primaryInk),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.label,
                    style: SureTypography.style(
                      size: 14,
                      weight: FontWeight.w700,
                      color: c.ink,
                    ),
                  ),
                  Text(
                    device.subtitle,
                    style: SureTypography.style(
                      size: 12,
                      color: device.underWarranty
                          ? const Color(0xFF34A03C)
                          : c.inkFaded,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? SureBrand.darkGreen : c.raised,
                border: Border.all(
                  color: selected
                      ? SureBrand.neon
                      : c.ink.withValues(alpha: 0.3),
                  width: selected ? 5 : 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PressScale(
      scale: 0.98,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? (dark ? c.primaryFaded : const Color(0xFFF0FBE4))
              : c.raised,
          borderRadius: SureRadius.all(SureRadius.large),
          border: Border.all(
            color: selected ? SureBrand.darkGreen : c.boxBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: c.raised,
                borderRadius: SureRadius.all(10),
              ),
              child: Icon(icon, size: 18, color: c.primaryInk),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: SureTypography.style(
                size: 13.5,
                weight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: SureTypography.style(
                size: 11.5,
                height: 15 / 11.5,
                color: c.inkFaded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectPill extends StatelessWidget {
  const _SelectPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
