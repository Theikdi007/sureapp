import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../design_system/components/order_components.dart';
import '../../../design_system/components/page_scaffold.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/service_components.dart';
import '../../../design_system/components/sheet_components.dart';
import '../../../design_system/components/sure_button.dart';
import '../../../design_system/components/sure_dialog.dart';
import '../../../design_system/components/sure_toast.dart';
import '../../../design_system/components/sure_image.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../data/order_dtos.dart';
import '../data/orders_repository.dart';
import '../../../design_system/adaptive/two_pane.dart';
import '../../cart/presentation/location_sheet.dart'
    show deliveryAddressProvider;
import '../../support/presentation/split_page.dart' show useSplitLayout;
import '../../profile/presentation/profile_providers.dart'
    show currentMemberIdProvider;
import 'order_detail_screen.dart' show OrderDetailScreen;

part 'orders_screen.g.dart';

/// Order numbers reviewed in this session so "To Review" updates immediately.
class ReviewedOrdersNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void markReviewed(String key) => state = {...state, key};
}

final reviewedOrdersProvider =
    NotifierProvider<ReviewedOrdersNotifier, Set<String>>(
      ReviewedOrdersNotifier.new,
    );

@riverpod
Future<List<OrderSummaryDto>> orderList(Ref ref, OrderTab tab) async =>
    (await ref.watch(ordersRepositoryProvider).orders(tab)).items;

@riverpod
Future<List<HomeSetupBookingDto>> homeSetupBookings(Ref ref) =>
    ref.watch(ordersRepositoryProvider).bookings();

/// Asks the Orders tab to show a tab ('all', 'unfulfilled', 'fulfilled',
/// 'setup') next time it builds, e.g. Profile › Scheduled Home Services.
@Riverpod(keepAlive: true)
class RequestedOrdersTab extends _$RequestedOrdersTab {
  @override
  String? build() {
    ref.watch(currentMemberIdProvider);
    return null;
  }

  void request(String tab) => state = tab;

  void clear() => state = null;
}

/// Orders tab (prototype `OrdersScreen`): All · Unfulfilled · Fulfilled ·
/// Home Setup. `GET orders?tab=`, `GET home-setup/bookings`.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String _tab = 'all';

  /// The order open in the detail pane (wide screens only).
  String? _selected;
  bool _split = false;

  @override
  void initState() {
    super.initState();
    _tab = ref.read(requestedOrdersTabProvider) ?? _tab;
    Future.microtask(() {
      if (mounted) ref.read(requestedOrdersTabProvider.notifier).clear();
    });
  }

  static String _normStatus(String raw) =>
      raw.toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');

  static bool _matchesBucket(
    OrderSummaryDto o,
    String bucket,
    Set<String> reviewed,
  ) {
    final s = _normStatus(o.status);
    return switch (bucket) {
      'pay' => s == 'pending' || s == 'unpaid' || s == 'placed' || s == 'new',
      'ship' =>
        s == 'processing' ||
            s == 'confirmed' ||
            s == 'preparing' ||
            s == 'packing' ||
            s == 'packed' ||
            s == 'inprogress',
      'receive' =>
        s == 'ongoing' ||
            s == 'shipped' ||
            s == 'intransit' ||
            s == 'outfordelivery' ||
            s == 'readyforpickup',
      'review' =>
        (o.fulfilled ||
                s == 'delivered' ||
                s == 'completed' ||
                s == 'pickedup') &&
            !reviewed.contains(o.number),
      'returns' =>
        s == 'returned' ||
            s == 'refunded' ||
            s == 'cancelled' ||
            s == 'canceled',
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(requestedOrdersTabProvider, (_, next) {
      if (next == null) return;
      setState(() => _tab = next);
      ref.read(requestedOrdersTabProvider.notifier).clear();
    });
    final setup = _tab == 'setup';
    final review = _tab == 'review';
    final allOrders = ref.watch(orderListProvider(OrderTab.all));
    final reviewed = ref.watch(reviewedOrdersProvider);
    final ordersVal = allOrders.value ?? const <OrderSummaryDto>[];

    final counts = <String, int>{
      for (final id in const ['pay', 'ship', 'receive', 'review', 'returns'])
        id: ordersVal.where((o) => _matchesBucket(o, id, reviewed)).length,
    };

    Widget page() => PageScaffold(
      title: 'Orders',
      headerGap: 16,
      showBack: false,
      actions: [
        SureButton(
          label: 'View all orders',
          size: SureButtonSize.small,
          variant: SureButtonVariant.outline,
          startIcon: LucideIcons.list,
          fullWidth: false,
          onPressed: () => setState(() => _tab = 'all'),
        ),
      ],
      onRefresh: () async {
        if (setup) {
          ref.invalidate(homeSetupBookingsProvider);
          await ref.read(homeSetupBookingsProvider.future);
        } else {
          ref.invalidate(orderListProvider(OrderTab.all));
          await ref.read(orderListProvider(OrderTab.all).future);
        }
      },
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          sliver: SliverToBoxAdapter(
            child: _OrderStatusStrip(
              selected: _tab,
              counts: counts,
              onToggle: (id) =>
                  setState(() => _tab = _tab == id ? 'all' : id),
            ),
          ),
        ),
        if (setup) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Home Setup Visits',
                    style: SureTypography.style(
                      size: 15,
                      weight: SureTypography.bold,
                      color: context.colors.ink,
                    ),
                  ),
                  SureLink(
                    'Show all orders',
                    onTap: () => setState(() => _tab = 'all'),
                  ),
                ],
              ),
            ),
          ),
          ..._bookingSlivers(ref.watch(homeSetupBookingsProvider)),
        ] else if (review)
          ..._reviewSlivers(allOrders, reviewed)
        else
          ..._orderSlivers(allOrders, reviewed),
      ],
    );
    // Medium/expanded widths (and a book-posture fold): the order opens
    // beside the list, as CLAUDE.md asks for list-detail screens.
    return LayoutBuilder(
      builder: (context, box) {
        _split = useSplitLayout(context, box.maxWidth);
        if (!_split) return page();
        final selected = _selected;
        return TwoPane(
          list: page(),
          detail: selected == null
              ? null
              : OrderDetailScreen(
                  key: ValueKey(selected),
                  number: selected,
                  embedded: true,
                ),
          // Material: text styles (no debug underline) and the page fill.
          emptyDetail: Material(
            color: context.colors.page,
            child: const Center(
              child: EmptyState(
                icon: LucideIcons.package,
                title: 'Select an order',
                description: 'Its details show here',
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _orderSlivers(
    AsyncValue<List<OrderSummaryDto>> v,
    Set<String> reviewed,
  ) => _async(
    v,
    () => ref.invalidate(orderListProvider(OrderTab.all)),
    (list) {
      final filtered = _tab == 'all'
          ? list
          : list.where((o) => _matchesBucket(o, _tab, reviewed)).toList();
      return filtered.isEmpty
          ? const EmptyState(
              icon: LucideIcons.package,
              title: 'No orders here',
              description: 'Orders you place will show up in this list',
            )
          : null;
    },
    (list) {
      final filtered = _tab == 'all'
          ? list
          : list.where((o) => _matchesBucket(o, _tab, reviewed)).toList();
      return SliverList.separated(
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) => OrderListCard(
          order: filtered[i],
          selected: _split && filtered[i].number == _selected,
          onTap: _split
              ? () => setState(() => _selected = filtered[i].number)
              : null,
        ),
      );
    },
  );

  List<Widget> _reviewSlivers(
    AsyncValue<List<OrderSummaryDto>> v,
    Set<String> reviewed,
  ) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final deliverTo = ref.watch(deliveryAddressProvider)?.shortLabel ?? 'Yangon';
    final items = (v.value ?? const <OrderSummaryDto>[])
        .where((o) => _matchesBucket(o, 'review', reviewed))
        .toList();
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList.list(
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: SureRadius.all(SureRadius.larger),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: dark
                      ? [const Color(0xFF192B22), const Color(0xFF13221B)]
                      : const [Color(0xFFF4FDE8), Color(0xFFE2F8C8)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -14,
                    right: -14,
                    child: Transform.rotate(
                      angle: 18 * 3.1415926535 / 180,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          borderRadius: SureRadius.all(30),
                          color: SureBrand.neon.withValues(
                            alpha: dark ? 0.18 : 0.45,
                          ),
                        ),
                        child: Icon(
                          LucideIcons.star,
                          size: 40,
                          color: dark ? SureBrand.neon : SureBrand.darkGreen,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: dark ? c.raised : Colors.white,
                            borderRadius: SureRadius.all(SureRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.mapPin,
                                size: 12,
                                color: dark
                                    ? SureBrand.neon
                                    : SureBrand.darkGreen,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Delivered to $deliverTo',
                                style: SureTypography.style(
                                  size: 11,
                                  weight: SureTypography.medium,
                                  color: dark
                                      ? SureBrand.neon
                                      : SureBrand.darkGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Rate your recent buys',
                          style: SureTypography.style(
                            size: 22,
                            height: 28 / 22,
                            weight: SureTypography.bold,
                            color: dark ? Colors.white : SureBrand.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tell others what you think and earn bonus points.',
                          style: SureTypography.style(
                            size: 13,
                            color: dark
                                ? Colors.white.withValues(alpha: 0.72)
                                : SureBrand.darkGreen.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Waiting for your review',
                        style: SureTypography.style(
                          size: 15,
                          weight: SureTypography.bold,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${items.length} ${items.length == 1 ? 'item' : 'items'} delivered · earn points for each review',
                        style: SureTypography.style(
                          size: 13,
                          color: c.inkFaded,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                PressScale(
                  scale: 0.95,
                  semanticLabel: 'Review history',
                  onTap: () => SureToast.show(
                    context,
                    'Review history: you\'ve reviewed ${reviewed.length} items this session',
                    icon: LucideIcons.history,
                  ),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.raised,
                      borderRadius: SureRadius.all(SureRadius.medium),
                      border: Border.all(color: c.boxBorder),
                    ),
                    child: Icon(
                      LucideIcons.history,
                      size: 20,
                      color: c.primaryInk,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const EmptyState(
                icon: LucideIcons.package,
                title: 'All caught up',
                description: "You've reviewed everything you bought. Thanks!",
              )
            else
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _ReviewItemCard(order: items[i]),
              ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _bookingSlivers(AsyncValue<List<HomeSetupBookingDto>> v) =>
      _async(
        v,
        () => ref.invalidate(homeSetupBookingsProvider),
        (list) => list.isEmpty
            ? const EmptyState(
                icon: LucideIcons.house,
                title: 'No home setup visits',
                description: 'Book a free setup visit from a product page and it will show up here',
              )
            : null,
        (list) {
          // Upcoming first.
          final sorted = [...list]
            ..sort((a, b) => (a.isScheduled ? 0 : 1) - (b.isScheduled ? 0 : 1));
          return SliverList.separated(
            itemCount: sorted.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, i) => BookingRow(booking: sorted[i]),
          );
        },
      );

  List<Widget> _async<T>(
    AsyncValue<T> v,
    VoidCallback retry,
    Widget? Function(T) empty,
    Widget Function(T) list,
  ) {
    Widget pad(Widget s) => SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: s,
    );
    return switch (v) {
      AsyncData(:final value) => [
        if (empty(value) case final e?)
          SliverToBoxAdapter(child: e)
        else
          pad(list(value)),
      ],
      AsyncError(:final error) when !v.isLoading => [
        SliverToBoxAdapter(
          child: EmptyState(
            icon: LucideIcons.wifiOff,
            title: "Couldn't load your orders",
            description: error is ApiException ? error.userMessage : null,
            action: SureLink('Try again', onTap: retry),
          ),
        ),
      ],
      _ => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 48),
            child: Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: context.colors.primaryInk,
                ),
              ),
            ),
          ),
        ),
      ],
    };
  }
}

/// 5-column order status icon strip from `Sure App Final.html` (`msItems`).
class _OrderStatusStrip extends StatelessWidget {
  const _OrderStatusStrip({
    required this.selected,
    required this.counts,
    required this.onToggle,
  });

  final String selected;
  final Map<String, int> counts;
  final ValueChanged<String> onToggle;

  static const _items = [
    ('pay', 'To Confirm', LucideIcons.clipboardCheck),
    ('ship', 'To Ship', LucideIcons.package),
    ('receive', 'To Receive', LucideIcons.truck),
    ('review', 'To Review', LucideIcons.messageSquareText),
    ('returns', 'Returns', LucideIcons.undo2),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _items.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: _StatusCell(
              label: _items[i].$2,
              icon: _items[i].$3,
              count: counts[_items[i].$1] ?? 0,
              active: selected == _items[i].$1,
              ink: c.ink,
              page: c.page,
              onTap: () => onToggle(_items[i].$1),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({
    required this.label,
    required this.icon,
    required this.count,
    required this.active,
    required this.ink,
    required this.page,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final int count;
  final bool active;
  final Color ink;
  final Color page;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
    scale: 0.95,
    semanticLabel: count > 0 ? '$label, $count' : label,
    onTap: onTap,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: SureRadius.all(14),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFC8F882),
                    Color(0xFFA0F04B),
                    Color(0xFF73D755),
                  ],
                ),
                boxShadow: active
                    ? [
                        const BoxShadow(
                          color: SureBrand.darkGreen,
                          spreadRadius: 4,
                        ),
                        BoxShadow(color: page, spreadRadius: 2),
                      ]
                    : null,
              ),
              child: Icon(icon, size: 22, color: SureBrand.darkGreen),
            ),
            if (count > 0)
              Positioned(
                top: -5,
                right: -5,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: SureBrand.darkGreen,
                    borderRadius: SureRadius.all(SureRadius.pill),
                    border: Border.all(color: page, width: 2),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: SureTypography.style(
                      size: 10,
                      weight: SureTypography.bold,
                      height: 1,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: SureTypography.style(
            size: 11.5,
            height: 14 / 11.5,
            weight: active ? SureTypography.bold : SureTypography.medium,
            color: ink,
          ),
        ),
      ],
    ),
  );
}

class _ReviewItemCard extends StatelessWidget {
  const _ReviewItemCard({required this.order});

  final OrderSummaryDto order;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PressScale(
      scale: 0.985,
      semanticLabel: 'Review ${order.title}',
      onTap: () => context.push(
        AppRoutes.writeReview,
        extra: {
          'orderNumber': order.number,
          'title': order.title,
          'imageUrl': order.imageUrl,
          'meta': order.meta.isNotEmpty ? order.meta : order.placedAt,
        },
      ),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? c.primaryFaded : const Color(0xFFF7FDEF),
          borderRadius: SureRadius.all(SureRadius.large),
          border: Border.all(
            color: const Color(0xFF73D755).withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 68,
              height: 68,
              margin: const EdgeInsets.fromLTRB(8, 8, 0, 8),
              padding: const EdgeInsets.all(2.8),
              decoration: BoxDecoration(
                borderRadius: SureRadius.all(SureRadius.large),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFC8F882),
                    Color(0xFFA0F04B),
                    Color(0xFF73D755),
                  ],
                ),
              ),
              child: ClipRRect(
                borderRadius: SureRadius.all(13),
                child: ColoredBox(
                  color: Colors.white,
                  child: SureImage(order.imageUrl),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11.2,
                  vertical: 9.6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SureTypography.style(
                              size: 14.4,
                              weight: SureTypography.bold,
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '#${order.number}${order.meta.isNotEmpty ? ' · ${order.meta}' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SureText.caption1().copyWith(
                              color: c.inkFaded,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                LucideIcons.coins,
                                size: 14,
                                color: c.primaryInk,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Earn 50 pts',
                                style: SureTypography.style(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: c.primaryInk,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: SureBrand.darkGreen,
                        borderRadius: SureRadius.all(SureRadius.pill),
                      ),
                      child: Text(
                        'Review',
                        style: SureTypography.style(
                          size: 12,
                          weight: SureTypography.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Short badge text: the API's label up to its " — " explanation.
String shortStatus(String label) => label.split(' — ').first;

/// Design system `OrderListCard` updated to match `Sure App Final.html`
/// (neon gradient thumbnail frame, compact padding, pill status badge).
class OrderListCard extends StatelessWidget {
  const OrderListCard({
    super.key,
    required this.order,
    this.onTap,
    this.selected = false,
  });

  final OrderSummaryDto order;

  /// Wide screens show the order beside the list instead of pushing it.
  final VoidCallback? onTap;

  /// Highlighted as the order open in the detail pane.
  final bool selected;

  (Color, Color) _pillColors(OrderSummaryDto o, SureColors c) {
    final s = o.status.toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
    if (o.fulfilled || s == 'delivered' || s == 'completed' || s == 'pickedup') {
      return (SureBrand.neon, SureBrand.darkGreen);
    }
    if (s == 'processing' ||
        s == 'pending' ||
        s == 'confirmed' ||
        s == 'preparing' ||
        s == 'packing' ||
        s == 'packed') {
      return (const Color(0xFFFFF3D8), const Color(0xFFBA7800));
    }
    if (s == 'ongoing' ||
        s == 'shipped' ||
        s == 'intransit' ||
        s == 'outfordelivery' ||
        s == 'readyforpickup') {
      return (SureBrand.darkGreen, SureBrand.neon);
    }
    return (c.neutralFaded, c.inkFaded);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final o = order;
    final caption = SureText.caption1().copyWith(color: c.inkFaded);
    final (stBg, stFg) = _pillColors(o, c);
    return PressScale(
      scale: 0.985,
      semanticLabel: '${o.title}, ${o.statusLabel}, order ${o.number}',
      onTap: onTap ?? () => context.push(AppRoutes.order(o.number)),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? c.primaryFaded : c.raised,
          borderRadius: SureRadius.all(SureRadius.large),
          border: Border.all(
            color: selected ? c.primaryFadedBorder : c.boxBorderFaded,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 68,
              height: 68,
              margin: const EdgeInsets.fromLTRB(8, 8, 0, 8),
              padding: const EdgeInsets.all(2.8),
              decoration: BoxDecoration(
                borderRadius: SureRadius.all(SureRadius.large),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFC8F882),
                    Color(0xFFA0F04B),
                    Color(0xFF73D755),
                  ],
                ),
              ),
              child: ClipRRect(
                borderRadius: SureRadius.all(13),
                child: ColoredBox(
                  color: Colors.white,
                  child: SureImage(o.imageUrl),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11.2,
                  vertical: 9.6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  o.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SureTypography.style(
                                    size: 14.4,
                                    weight: SureTypography.bold,
                                    color: c.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: stBg,
                                  borderRadius: SureRadius.all(SureRadius.pill),
                                ),
                                child: Text(
                                  shortStatus(o.statusLabel),
                                  style: SureTypography.style(
                                    size: 10.5,
                                    weight: SureTypography.bold,
                                    color: stFg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          if (o.express)
                            Text.rich(
                              TextSpan(
                                style: caption,
                                children: [
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Icon(
                                      LucideIcons.zap,
                                      size: 12,
                                      color: c.primaryInk,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' 3-Hr Express',
                                    style: caption.copyWith(
                                      fontWeight: SureTypography.bold,
                                      color: c.primaryInk,
                                    ),
                                  ),
                                  if (o.meta.isNotEmpty)
                                    TextSpan(text: ' · ${o.meta}'),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          else if (o.meta.isNotEmpty)
                            Text(
                              o.meta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: caption,
                            ),
                          const SizedBox(height: 4),
                          Text(
                            '#${o.number}',
                            style: SureTypography.style(
                              size: 12,
                              weight: FontWeight.w600,
                              color: c.primaryInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(LucideIcons.chevronRight, size: 16, color: c.inkFaded),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Home Setup tab row (prototype `svcRows`).
class BookingRow extends StatelessWidget {
  const BookingRow({super.key, required this.booking});

  final HomeSetupBookingDto booking;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = booking;
    final done = !b.isScheduled;
    // Prototype: completed visits use the literal mint pair (same in dark).
    final bg = done ? c.mintFaded : c.primaryFaded;
    final fg = done ? c.mintInk : c.primaryInk;
    final row = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: SureRadius.all(SureRadius.larger),
        border: Border.all(color: c.boxBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: SureRadius.all(SureRadius.medium),
            ),
            child: Icon(LucideIcons.house, size: 20, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.device,
                  style: SureText.body3(FontWeight.w600).copyWith(color: c.ink),
                ),
                Text(
                  [
                    b.whenLabel,
                    if (b.orderNumber != null) 'Order #${b.orderNumber}',
                  ].join(' · '),
                  style: SureText.caption1().copyWith(color: c.inkFaded),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: SureRadius.all(SureRadius.pill),
            ),
            child: Text(
              b.statusLabel,
              style: TextStyle(
                fontFamily: SureTypography.fontFamily,
                fontSize: 11,
                fontWeight: SureTypography.bold,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
    return PressScale(
      scale: 0.98,
      semanticLabel: '${b.device}, ${b.statusLabel}',
      onTap: () => showBookingSheet(context, b),
      child: row,
    );
  }
}

@riverpod
Future<HomeSetupBookingDto> homeSetupBooking(Ref ref, String number) =>
    ref.watch(ordersRepositoryProvider).booking(number);

/// One visit (`GET home-setup/bookings/{number}`) in the shared sheet, laid
/// out like the repair ticket sheet: status badge, detail card, then
/// "View order" and, while allowed, "Cancel visit"
/// (`POST home-setup/bookings/{number}/cancel`).
Future<void> showBookingSheet(BuildContext context, HomeSetupBookingDto b) =>
    showSureSheet<void>(
      context,
      title: b.device,
      builder: (_) => _BookingSheet(initial: b),
    );

class _BookingSheet extends ConsumerStatefulWidget {
  const _BookingSheet({required this.initial});

  final HomeSetupBookingDto initial;

  @override
  ConsumerState<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends ConsumerState<_BookingSheet> {
  bool _cancelling = false;

  Future<void> _cancel(HomeSetupBookingDto b) async {
    // The branch is emailed on cancel, and it can't be undone in the app.
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => SureDialog(
        title: const Text('Cancel this visit?'),
        content: Text(b.whenLabel),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep visit'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel visit'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _cancelling = true);
    try {
      await ref.read(ordersRepositoryProvider).cancelBooking(b.number);
      ref
        ..invalidate(homeSetupBookingProvider(b.number))
        ..invalidate(homeSetupBookingsProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      SureToast.show(
        context,
        'Home visit cancelled',
        icon: LucideIcons.house,
        color: SureToastColor.neutral,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _cancelling = false);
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
    // Show the row's copy at once; the fresh answer replaces it.
    final b =
        ref.watch(homeSetupBookingProvider(widget.initial.number)).value ??
        widget.initial;
    final done = !b.isScheduled;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: StatusBadge(
              label: b.statusLabel,
              color: done ? 'neutral' : 'primary',
            ),
          ),
          const SizedBox(height: SureSpace.x3),
          OutlinedCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                DetailRow(label: 'Visit', value: b.number),
                DetailRow(label: 'When', value: b.whenLabel),
                if (b.addressText != null)
                  DetailRow(label: 'Address', value: b.addressText!),
                if (b.orderNumber != null)
                  DetailRow(label: 'Order', value: '#${b.orderNumber}'),
              ],
            ),
          ),
          if (b.orderNumber != null) ...[
            const SizedBox(height: SureSpace.x3),
            SureButton(
              label: 'View order',
              variant: SureButtonVariant.outline,
              onPressed: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.order(b.orderNumber!));
              },
            ),
          ],
          if (b.canCancel) ...[
            const SizedBox(height: SureSpace.x2),
            SureButton(
              label: 'Cancel visit',
              variant: SureButtonVariant.ghost,
              critical: true,
              loading: _cancelling,
              onPressed: () => _cancel(b),
            ),
          ] else if (!done) ...[
            const SizedBox(height: SureSpace.x3),
            Text(
              'Visits can be cancelled up to 12 hours before the window.',
              textAlign: TextAlign.center,
              style: SureText.caption1().copyWith(color: c.inkFaded),
            ),
          ],
        ],
      ),
    );
  }
}
