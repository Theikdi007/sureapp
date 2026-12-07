import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/router/routes.dart';
import '../../../design_system/components/page_scaffold.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/sure_text_field.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';

class _FaqItem {
  const _FaqItem({
    required this.category,
    required this.icon,
    required this.question,
    required this.answer,
    this.actionLabel,
    this.route,
    this.useGo = false,
  });

  final String category;
  final IconData icon;
  final String question;
  final String answer;
  final String? actionLabel;
  final String? route;
  final bool useGo;
}

/// FAQ / Q&A screen from `Sure App Final.html` (`qa`).
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _search = TextEditingController();
  String _cat = 'all';
  int? _openIdx;

  static const _cats = [
    ('all', 'All'),
    ('orders', 'Orders & Delivery'),
    ('warranty', 'Warranty & Repair'),
    ('points', 'Points & Benefits'),
    ('payment', 'Payment'),
  ];

  static const _items = [
    _FaqItem(
      category: 'orders',
      icon: LucideIcons.package,
      question: 'When will my order arrive?',
      answer:
          '3-Hr Express orders in Yangon arrive the same day. Standard '
          'delivery takes 1–3 days in Yangon and 3–5 days to other cities. '
          'You can track every step in Orders.',
      actionLabel: 'Track my orders',
      route: AppRoutes.orders,
      useGo: true,
    ),
    _FaqItem(
      category: 'orders',
      icon: LucideIcons.undo2,
      question: 'How do I return or cancel an order?',
      answer:
          'You can cancel before the order ships. Unopened items can be '
          'returned within 7 days at any SureStore with the receipt.',
      actionLabel: 'View my orders',
      route: AppRoutes.orders,
      useGo: true,
    ),
    _FaqItem(
      category: 'warranty',
      icon: LucideIcons.shieldCheck,
      question: 'How do I check my warranty?',
      answer:
          'Every device bought from us is registered in TechVault. Open it to '
          'see coverage dates, protection plans and claims.',
      actionLabel: 'Open TechVault',
      route: AppRoutes.warranty,
    ),
    _FaqItem(
      category: 'warranty',
      icon: LucideIcons.wrench,
      question: 'How long does a repair take?',
      answer:
          "Most screen and battery repairs are done in 1–2 days. We'll update "
          'you in Repair Tracker and message you when it is ready.',
      actionLabel: 'Book a repair',
      route: AppRoutes.repairBook,
    ),
    _FaqItem(
      category: 'points',
      icon: LucideIcons.coins,
      question: 'How do I earn and use Shopping Points?',
      answer:
          'You earn points on every purchase (more at higher club levels) and '
          'for reviews. Use them at checkout or redeem them for coupons in '
          'Benefits.',
      actionLabel: 'Go to Benefits',
      route: AppRoutes.rewards,
      useGo: true,
    ),
    _FaqItem(
      category: 'points',
      icon: LucideIcons.gift,
      question: 'How do I move up a club level?',
      answer:
          'Your Club Scores grow with every purchase. Reach the next level '
          'score and your new benefits unlock automatically.',
      actionLabel: 'See my level',
      route: AppRoutes.tiers,
    ),
    _FaqItem(
      category: 'payment',
      icon: LucideIcons.creditCard,
      question: 'Which payment methods can I use?',
      answer:
          'KBZPay, Wave Pay and AYA Pay by QR, bank transfer, Visa/Mastercard, '
          'or Shopping Points. You can also pay in store.',
    ),
    _FaqItem(
      category: 'payment',
      icon: LucideIcons.house,
      question: 'Is Home Setup really free?',
      answer:
          'Home Setup is included with eligible iPhone, iPad and Mac purchases '
          'for members. Just tick Home Setup at checkout and pick a time.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() => _openIdx = null));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final q = _search.text.trim().toLowerCase();
    final filtered = <(int, _FaqItem)>[
      for (var i = 0; i < _items.length; i++)
        if ((_cat == 'all' || _items[i].category == _cat) &&
            (q.isEmpty ||
                _items[i].question.toLowerCase().contains(q) ||
                _items[i].answer.toLowerCase().contains(q)))
          (i, _items[i]),
    ];

    return PageScaffold(
      title: 'FAQ',
      subtitle: 'Quick answers to common questions',
      headerGap: 16,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: PageScaffold.sidePadding,
          ),
          sliver: SliverList.list(
            children: [
              SureTextField(
                controller: _search,
                placeholder: 'Search help topics',
                startIcon: LucideIcons.search,
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < _cats.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      PressScale(
                        scale: 0.96,
                        onTap: () => setState(() {
                          _cat = _cats[i].$1;
                          _openIdx = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _cat == _cats[i].$1
                                ? SureBrand.darkGreen
                                : c.raised,
                            borderRadius: SureRadius.all(SureRadius.pill),
                            border: _cat == _cats[i].$1
                                ? null
                                : Border.all(color: c.boxBorder),
                          ),
                          child: Text(
                            _cats[i].$2,
                            style: SureTypography.style(
                              size: 13,
                              weight: _cat == _cats[i].$1
                                  ? FontWeight.w700
                                  : SureTypography.medium,
                              color: _cat == _cats[i].$1
                                  ? Colors.white
                                  : c.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: SureRadius.all(SureRadius.large),
                    border: Border.all(color: c.boxBorder),
                  ),
                  child: Text(
                    'No answers match “${_search.text.trim()}”. Try another word or ask us below.',
                    textAlign: TextAlign.center,
                    style: SureTypography.style(size: 13, color: c.inkFaded),
                  ),
                )
              else
                for (var k = 0; k < filtered.length; k++) ...[
                  if (k > 0) const SizedBox(height: 8),
                  _FaqTile(
                    item: filtered[k].$2,
                    open: _openIdx == filtered[k].$1,
                    onToggle: () => setState(() {
                      _openIdx = _openIdx == filtered[k].$1
                          ? null
                          : filtered[k].$1;
                    }),
                  ),
                ],
              const SizedBox(height: 16),
              // "Still need help?" banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: SureRadius.all(SureRadius.large),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: dark
                        ? const [Color(0xFF1A2C23), Color(0xFF14241C)]
                        : const [Color(0xFFF2FCE6), Color(0xFFD6F5B2)],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: SureBrand.darkGreen,
                        borderRadius: SureRadius.all(SureRadius.medium),
                      ),
                      child: const Icon(
                        LucideIcons.messageCircleMore,
                        size: 20,
                        color: SureBrand.neon,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Still need help?',
                            style: SureTypography.style(
                              size: 14,
                              weight: SureTypography.bold,
                              color: dark ? Colors.white : SureBrand.darkGreen,
                            ),
                          ),
                          Text(
                            'Ask Sure AI or chat with our team',
                            style: SureTypography.style(
                              size: 12,
                              color: dark
                                  ? Colors.white.withValues(alpha: 0.75)
                                  : SureBrand.darkGreen.withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    PressScale(
                      scale: 0.96,
                      onTap: () => context.push(AppRoutes.assistant),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: SureBrand.darkGreen,
                          borderRadius: SureRadius.all(SureRadius.pill),
                        ),
                        child: Text(
                          'Ask now',
                          style: SureTypography.style(
                            size: 13,
                            weight: SureTypography.bold,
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

class _FaqTile extends StatelessWidget {
  const _FaqTile({
    required this.item,
    required this.open,
    required this.onToggle,
  });

  final _FaqItem item;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedContainer(
      duration: SureMotion.fast,
      decoration: BoxDecoration(
        color: open
            ? (dark ? c.primaryFaded : const Color(0xFFFAFEF5))
            : c.raised,
        borderRadius: SureRadius.all(SureRadius.large),
        border: Border.all(
          color: open
              ? const Color(0xFF73D755).withValues(alpha: 0.45)
              : c.boxBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: SureRadius.all(SureRadius.large),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: c.primaryFaded,
                      borderRadius: SureRadius.all(9),
                    ),
                    child: Icon(item.icon, size: 16, color: c.primaryInk),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.question,
                      style: SureTypography.style(
                        size: 14,
                        weight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      LucideIcons.chevronDown,
                      size: 18,
                      color: c.inkFaded,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(52, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.answer,
                    style: SureTypography.style(
                      size: 13,
                      height: 19 / 13,
                      color: c.inkFaded,
                    ),
                  ),
                  if (item.actionLabel != null && item.route != null) ...[
                    const SizedBox(height: 10),
                    PressScale(
                      scale: 0.97,
                      onTap: () => item.useGo
                          ? context.go(item.route!)
                          : context.push(item.route!),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.actionLabel!,
                            style: SureTypography.style(
                              size: 13,
                              weight: FontWeight.w700,
                              color: c.primaryInk,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            LucideIcons.chevronRight,
                            size: 16,
                            color: c.primaryInk,
                          ),
                        ],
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
