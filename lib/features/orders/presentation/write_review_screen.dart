import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../design_system/components/page_header.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/sure_image.dart';
import '../../../design_system/components/service_components.dart'
    show SureTextArea;
import '../../../design_system/components/sure_toast.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import 'orders_screen.dart' show reviewedOrdersProvider;

/// Write Review screen from `Sure App Final.html` (`writeReview`).
class WriteReviewScreen extends ConsumerStatefulWidget {
  const WriteReviewScreen({
    super.key,
    required this.orderNumber,
    required this.title,
    this.imageUrl,
    this.meta = '',
  });

  final String orderNumber;
  final String title;
  final String? imageUrl;
  final String meta;

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  int _rating = 0;
  final Set<String> _tags = {};
  final _text = TextEditingController();
  int _photos = 0;

  static const _labels = [
    'Tap a star to rate',
    'Not good',
    'Could be better',
    "It's okay",
    'Really good',
    'Love it!',
  ];

  static const _positiveTags = [
    'Great quality',
    'Fast delivery',
    'Good value',
    'Easy setup',
    'Well packed',
    'Helpful staff',
  ];

  static const _negativeTags = [
    'Late delivery',
    'Damaged box',
    'Not as described',
    'Hard to set up',
    'Too pricey',
    'Poor support',
  ];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _setRating(int n) {
    setState(() {
      if ((n >= 4) != (_rating >= 4)) _tags.clear();
      _rating = n;
    });
  }

  void _submit() {
    if (_rating == 0) {
      SureToast.show(
        context,
        'Tap a star to rate first',
        icon: LucideIcons.star,
      );
      return;
    }
    ref.read(reviewedOrdersProvider.notifier).markReviewed(widget.orderNumber);
    context.pop();
    SureToast.show(
      context,
      'Thanks! +50 points added',
      icon: LucideIcons.circleCheck,
      color: SureToastColor.positive,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final tags = _rating >= 4
        ? _positiveTags
        : (_rating >= 1 ? _negativeTags : const <String>[]);

    return Scaffold(
      backgroundColor: c.page,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 24),
              children: [
                PageHeader(
                  title: 'Write a review',
                  subtitle: 'Order #${widget.orderNumber}',
                  onBack: () => context.pop(),
                ),
                const SizedBox(height: 16),
                // Product summary card
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: dark ? c.primaryFaded : const Color(0xFFF7FDEF),
                    borderRadius: SureRadius.all(SureRadius.large),
                    border: Border.all(
                      color: const Color(0xFF73D755).withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: SureRadius.all(SureRadius.medium),
                        child: SizedBox.square(
                          dimension: 56,
                          child: ColoredBox(
                            color: Colors.white,
                            child: SureImage(widget.imageUrl),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SureTypography.style(
                                size: 15,
                                weight: SureTypography.bold,
                                color: c.ink,
                              ),
                            ),
                            if (widget.meta.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                widget.meta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SureText.caption1()
                                    .copyWith(color: c.inkFaded),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Star rating
                Column(
                  children: [
                    Text(
                      'How was it?',
                      style: SureTypography.style(
                        size: 20,
                        weight: SureTypography.bold,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var n = 1; n <= 5; n++) ...[
                          if (n > 1) const SizedBox(width: 8),
                          PressScale(
                            scale: 0.9,
                            semanticLabel: '$n star${n > 1 ? 's' : ''}',
                            onTap: () => _setRating(n),
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: n <= _rating
                                    ? SureBrand.neon
                                    : c.neutralFaded,
                                borderRadius: SureRadius.all(14),
                              ),
                              child: Icon(
                                LucideIcons.star,
                                size: 26,
                                color: n <= _rating
                                    ? SureBrand.darkGreen
                                    : c.disabledInk,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _labels[_rating],
                      style: SureTypography.style(
                        size: 14,
                        weight: FontWeight.w600,
                        color: _rating > 0 ? c.primaryInk : c.inkFaded,
                      ),
                    ),
                  ],
                ),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    _rating >= 4 ? 'What did you like?' : 'What went wrong?',
                    style: SureTypography.style(
                      size: 15,
                      weight: SureTypography.bold,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in tags)
                        PressScale(
                          scale: 0.96,
                          onTap: () => setState(() {
                            if (_tags.contains(t)) {
                              _tags.remove(t);
                            } else {
                              _tags.add(t);
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _tags.contains(t)
                                  ? SureBrand.darkGreen
                                  : c.raised,
                              borderRadius: SureRadius.all(SureRadius.pill),
                              border: _tags.contains(t)
                                  ? null
                                  : Border.all(color: c.boxBorder),
                            ),
                            child: Text(
                              t,
                              style: SureTypography.style(
                                size: 13,
                                weight: SureTypography.medium,
                                color: _tags.contains(t) ? Colors.white : c.ink,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Write your review ',
                        style: SureTypography.style(
                          size: 15,
                          weight: SureTypography.bold,
                          color: c.ink,
                        ),
                      ),
                      TextSpan(
                        text: '(optional)',
                        style: SureTypography.style(
                          size: 15,
                          color: c.inkFaded,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SureTextArea(
                  controller: _text,
                  placeholder: 'Share your experience with this product…',
                  minLines: 4,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    PressScale(
                      scale: 0.96,
                      onTap: () {
                        if (_photos < 3) {
                          setState(() => _photos++);
                        } else {
                          SureToast.show(
                            context,
                            'Up to 3 photos',
                            icon: LucideIcons.camera,
                          );
                        }
                      },
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: dark ? c.primaryFaded : const Color(0xFFF7FDEF),
                          borderRadius: SureRadius.all(14),
                          border: Border.all(
                            color: SureBrand.darkGreen.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.camera,
                              size: 20,
                              color: c.primaryInk,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add photo',
                              style: SureTypography.style(
                                size: 11,
                                weight: FontWeight.w600,
                                color: c.primaryInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    for (var i = 0; i < _photos; i++) ...[
                      const SizedBox(width: 10),
                      ClipRRect(
                        borderRadius: SureRadius.all(14),
                        child: SizedBox.square(
                          dimension: 72,
                          child: ColoredBox(
                            color: c.neutralFaded,
                            child: SureImage(widget.imageUrl),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.coins, size: 14, color: c.primaryInk),
                    const SizedBox(width: 6),
                    Text(
                      'Earn 50 points for this review',
                      style: SureTypography.style(
                        size: 12,
                        weight: FontWeight.w600,
                        color: c.primaryInk,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                PressScale(
                  scale: 0.98,
                  onTap: _submit,
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _rating > 0 ? SureBrand.darkGreen : c.disabled,
                      borderRadius: SureRadius.all(SureRadius.pill),
                    ),
                    child: Text(
                      'Submit review',
                      style: SureTypography.style(
                        size: 16,
                        weight: SureTypography.bold,
                        color: _rating > 0 ? Colors.white : c.disabledInk,
                      ),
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
