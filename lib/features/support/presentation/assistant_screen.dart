import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/router/routes.dart';
import '../../../design_system/components/page_header.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/sure_button.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../loyalty/data/loyalty_repository.dart';

enum _Sender { ai, agent, me, sys }

class _ChatAction {
  const _ChatAction(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

class _ChatMessage {
  const _ChatMessage({
    required this.sender,
    required this.text,
    this.actions = const [],
  });

  final _Sender sender;
  final String text;
  final List<_ChatAction> actions;
}

/// Sure Assistant (prototype `assistant` screen): unified AI + human support
/// chat with intent routing to products, warranty, repair, orders & points.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _scroll = ScrollController();
  final _input = TextEditingController();
  final List<_ChatMessage> _messages = [];
  bool _typing = false;
  bool _human = false;
  int _agentReplyIdx = 0;

  static const _agentReplies = [
    'Got it! Let me check that for you right away.',
    'Everything looks good on our end — would you like me to book that for you?',
    'Sure thing! I have noted your request and our Yangon team will follow up shortly.',
  ];

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider).value;
    final fullName = (session is SignedIn ? session.member?.name : null) ?? 'there';
    final firstName = fullName.trim().isEmpty
        ? 'there'
        : fullName.trim().split(RegExp(r'\s+')).first;
    _messages.add(
      _ChatMessage(
        sender: _Sender.ai,
        text:
            "Hi $firstName! I'm Sure AI. Ask me anything — find a product, "
            'compare prices, check your warranty, book a repair or track an '
            'order. I can bring in a Sure specialist any time.',
      ),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    _input.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: SureMotion.medium,
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _handoff() {
    if (_human) return;
    final session = ref.read(sessionProvider).value;
    final fullName = (session is SignedIn ? session.member?.name : null) ?? 'there';
    final firstName = fullName.trim().isEmpty
        ? 'there'
        : fullName.trim().split(RegExp(r'\s+')).first;
    setState(() {
      _human = true;
      _typing = true;
      _messages.add(
        const _ChatMessage(
          sender: _Sender.sys,
          text: 'Connecting you to a Sure specialist…',
        ),
      );
    });
    _scrollToBottom();
    Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _typing = false;
        _messages.add(
          _ChatMessage(
            sender: _Sender.agent,
            text:
                "Hi $firstName, I'm Thiri from Sure Support. I can see your "
                'chat with Sure AI — how can I help?',
          ),
        );
      });
      _scrollToBottom();
    });
  }

  _ChatMessage? _think(String raw) {
    final q = raw.toLowerCase();
    if (RegExp(r'(human|person|agent|staff|real|talk to|someone|call me)')
        .hasMatch(q)) {
      return null; // handoff
    }
    if (RegExp(r'(warrant|techvault|imei|cover|guarantee|protection)')
        .hasMatch(q)) {
      return _ChatMessage(
        sender: _Sender.ai,
        text:
            'Every SureStore device is automatically registered in TechVault '
            'Warranty. Want to view your coverage or file a claim?',
        actions: [
          _ChatAction('Open TechVault', () => context.push(AppRoutes.warranty)),
          _ChatAction('Start a claim', () => context.push(AppRoutes.warranty)),
        ],
      );
    }
    if (RegExp(r'(repair|service|broken|crack|screen|battery|fix|setup|install)')
        .hasMatch(q)) {
      return _ChatMessage(
        sender: _Sender.ai,
        text:
            'I can sort that. Repairs run at Hleden, Kamayut and Junction City '
            '— most screen and battery jobs are ready in 1–2 days, or we can '
            'arrange free pickup.',
        actions: [
          _ChatAction(
            'Book a repair',
            () => context.push(AppRoutes.repairBook),
          ),
          _ChatAction('Find a store', () => context.push(AppRoutes.findStore)),
        ],
      );
    }
    if (RegExp(r'(order|deliver|track|parcel|ship|where is|arrive)')
        .hasMatch(q)) {
      return _ChatMessage(
        sender: _Sender.ai,
        text:
            'You can check live delivery updates, pickup status, and order '
            'history in your Orders tab.',
        actions: [
          _ChatAction('All orders', () => context.go(AppRoutes.orders)),
        ],
      );
    }
    if (RegExp(r'(point|reward|coupon|voucher|tier|member|club)').hasMatch(q)) {
      final pts = ref.read(loyaltySummaryProvider).value?.points ?? 0;
      final fmt = NumberFormat('#,##0').format(pts);
      return _ChatMessage(
        sender: _Sender.ai,
        text:
            'You have $fmt Shopping Points (1 pt = 1 MMK). Swap them for '
            'coupons, gear and services in Benefits.',
        actions: [
          _ChatAction('See benefits', () => context.go(AppRoutes.rewards)),
          _ChatAction('Point history', () => context.push(AppRoutes.points)),
        ],
      );
    }
    if (RegExp(r'(store|hour|location|branch|address|open)').hasMatch(q)) {
      return _ChatMessage(
        sender: _Sender.ai,
        text:
            'Our stores in Hleden, Kamayut and Junction City are open 9 AM – '
            '9 PM daily. Pickup orders are usually ready in 2 hours.',
        actions: [
          _ChatAction('Find a store', () => context.push(AppRoutes.findStore)),
        ],
      );
    }
    if (RegExp(r'(pay |payment|kbz|wave|installment|bank transfer|cod)')
            .hasMatch(q) &&
        !RegExp(r'power ?bank').hasMatch(q)) {
      return _ChatMessage(
        sender: _Sender.ai,
        text:
            'You can pay with KBZPay, Wave Pay, bank transfer, card or pay at '
            'pickup. View your payment preferences anytime.',
        actions: [
          _ChatAction(
            'Payment methods',
            () => context.push(AppRoutes.paymentMethods),
          ),
        ],
      );
    }
    if (RegExp(r'(iphone|watch|mac|ipad|airpods|sony|anker|bose|jbl|case|find|search|buy|deal|sale)')
        .hasMatch(q)) {
      final cleaned = raw.trim();
      return _ChatMessage(
        sender: _Sender.ai,
        text:
            'Let me pull up the latest SureStore catalogue matching “$cleaned”.',
        actions: [
          _ChatAction(
            'See results',
            () => context.push(AppRoutes.browse(q: cleaned)),
          ),
          _ChatAction(
            'Browse all products',
            () => context.push(AppRoutes.products),
          ),
        ],
      );
    }
    return _ChatMessage(
      sender: _Sender.ai,
      text:
          'I can help you find and compare products, check warranty, book a '
          'repair, track orders or check your points. Prefer a person? I will '
          'bring in a Sure specialist.',
      actions: [_ChatAction('Talk to a person', _handoff)],
    );
  }

  void _send([String? preset]) {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty) return;
    if (preset == null) _input.clear();
    setState(() {
      _messages.add(_ChatMessage(sender: _Sender.me, text: text));
      _typing = true;
    });
    _scrollToBottom();

    if (_human) {
      final reply = _agentReplies[_agentReplyIdx % _agentReplies.length];
      _agentReplyIdx++;
      Timer(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        setState(() {
          _typing = false;
          _messages.add(_ChatMessage(sender: _Sender.agent, text: reply));
        });
        _scrollToBottom();
      });
      return;
    }

    final reply = _think(text);
    if (reply == null) {
      setState(() => _typing = false);
      _handoff();
      return;
    }
    Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _typing = false;
        _messages.add(reply);
      });
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;

    final chips = [
      ('Find a product', LucideIcons.search, 'Show me the latest iPhone'),
      ('Check warranty', LucideIcons.shieldCheck, 'Check my warranty'),
      ('Book a repair', LucideIcons.wrench, 'I need a screen repair'),
      ('Track my order', LucideIcons.truck, 'Where is my order?'),
      ('My points', LucideIcons.gift, 'How many points do I have?'),
      ('Talk to a person', LucideIcons.headset, null),
    ];

    return Scaffold(
      backgroundColor: c.page,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, top + 8, 20, 10),
            decoration: BoxDecoration(
              color: c.page,
              border: Border(bottom: BorderSide(color: c.boxBorderFaded)),
            ),
            child: PageHeader(
              title: 'Sure Assistant',
              subtitle: _human ? 'With Thiri · Support' : 'AI + human help',
              onBack: () => context.pop(),
              actions: [
                if (_human)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.primaryFaded,
                      borderRadius: SureRadius.all(SureRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Thiri',
                          style: SureTypography.style(
                            size: 12,
                            weight: SureTypography.bold,
                            color: c.primaryInk,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SureButton(
                    label: 'Person',
                    size: SureButtonSize.small,
                    variant: SureButtonVariant.outline,
                    startIcon: LucideIcons.headset,
                    fullWidth: false,
                    onPressed: _handoff,
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              itemCount: _messages.length + (_typing ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                if (i == _messages.length) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 36),
                    child: Text(
                      _human ? 'Thiri is typing…' : 'Sure AI is thinking…',
                      style: SureText.caption1().copyWith(color: c.inkFaded),
                    ),
                  );
                }
                return _MessageBubble(message: _messages[i]);
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
              itemCount: chips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final (label, icon, say) = chips[i];
                return PressScale(
                  scale: 0.96,
                  onTap: () => say == null ? _handoff() : _send(say),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: c.primaryFaded,
                      borderRadius: SureRadius.all(SureRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 14, color: c.primaryInk),
                        const SizedBox(width: 6),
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
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, bottom + 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: SureText.body3().copyWith(color: c.ink),
                    decoration: InputDecoration(
                      hintText: _human
                          ? 'Message Thiri'
                          : 'Ask about products, warranty, service…',
                      hintStyle: SureText.body3().copyWith(color: c.inkFaded),
                      filled: true,
                      fillColor: c.neutralFaded,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: SureRadius.all(SureRadius.pill),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                PressScale(
                  scale: 0.94,
                  semanticLabel: 'Send',
                  onTap: _send,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: SureBrand.neon,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.send,
                      size: 18,
                      color: SureBrand.darkGreen,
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

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (message.sender == _Sender.sys) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: c.neutralFaded,
            borderRadius: SureRadius.all(SureRadius.pill),
          ),
          child: Text(
            message.text,
            style: SureText.caption1().copyWith(color: c.inkFaded),
          ),
        ),
      );
    }

    final mine = message.sender == _Sender.me;
    final avatar = mine
        ? null
        : message.sender == _Sender.agent
        ? Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Color(0xFFCDF3A0),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              'T',
              style: SureTypography.style(
                size: 12,
                weight: SureTypography.bold,
                color: SureBrand.darkGreen,
              ),
            ),
          )
        : ClipRRect(
            borderRadius: SureRadius.all(9),
            child: SvgPicture.asset(
              'assets/images/sure_mark.svg',
              width: 28,
              height: 28,
            ),
          );

    return Row(
      mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (avatar != null) ...[avatar, const SizedBox(width: 8)],
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            child: Column(
              crossAxisAlignment:
                  mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!mine)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      message.sender == _Sender.agent
                          ? 'Thiri · Sure Support'
                          : 'Sure AI',
                      style: SureTypography.style(
                        size: 11,
                        weight: FontWeight.w600,
                        color: c.inkFaded,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: mine ? SureBrand.neon : c.neutralFaded,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(mine ? 18 : 4),
                      bottomRight: Radius.circular(mine ? 4 : 18),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: SureTypography.style(
                      size: 14,
                      height: 1.45,
                      color: mine ? SureBrand.darkGreen : c.ink,
                    ),
                  ),
                ),
                if (message.actions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < message.actions.length; i++)
                        PressScale(
                          scale: 0.96,
                          onTap: message.actions[i].onTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: i == 0 ? SureBrand.neon : c.page,
                              borderRadius: SureRadius.all(SureRadius.pill),
                              border: i == 0
                                  ? null
                                  : Border.all(color: SureBrand.fresh),
                            ),
                            child: Text(
                              message.actions[i].label,
                              style: SureTypography.style(
                                size: 12,
                                weight: FontWeight.w600,
                                color: i == 0
                                    ? SureBrand.darkGreen
                                    : c.primaryInk,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
