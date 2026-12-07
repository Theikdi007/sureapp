import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/core_providers.dart';
import '../../../core/network/api_inspector.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/myanmar_time.dart';
import '../../../design_system/components/order_components.dart';
import '../../../design_system/components/page_scaffold.dart';
import '../../../design_system/components/section_header.dart';
import '../../../design_system/components/sheet_components.dart';
import '../../../design_system/components/sure_text_field.dart';
import '../../../design_system/components/sure_toast.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import 'json_tree.dart';

/// Profile › API Inspector (staging and debug builds only): every call the
/// app made since launch, newest first, updating live.
class ApiInspectorScreen extends ConsumerStatefulWidget {
  const ApiInspectorScreen({super.key});

  @override
  ConsumerState<ApiInspectorScreen> createState() => _ApiInspectorScreenState();
}

class _ApiInspectorScreenState extends ConsumerState<ApiInspectorScreen> {
  final _search = TextEditingController();
  String _filter = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<ApiCall> _visible(List<ApiCall> all) {
    final q = _search.text.trim().toLowerCase();
    return [
      for (final c in all)
        if ((_filter == 'all' || (_filter == 'errors' && c.isError)) &&
            (q.isEmpty ||
                c.uri.toString().toLowerCase().contains(q) ||
                c.method.toLowerCase() == q ||
                '${c.statusCode ?? ''}' == q ||
                (c.problemCode?.toLowerCase().contains(q) ?? false)))
          c,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final log = ref.watch(apiInspectorLogProvider);
    if (log == null) {
      return const PageScaffold(
        title: 'API Inspector',
        slivers: [
          SliverToBoxAdapter(
            child: EmptyState(
              icon: LucideIcons.lock,
              title: 'Not available in this build',
            ),
          ),
        ],
      );
    }
    return ListenableBuilder(
      listenable: Listenable.merge([log, _search]),
      builder: (context, _) {
        final all = log.calls;
        final calls = _visible(all);
        final errors = all.where((c) => c.isError).length;
        return PageScaffold(
          title: 'API Inspector',
          subtitle: 'Since launch · newest first',
          maxContentWidth: 840,
          actions: [
            _HeaderIconButton(
              icon: LucideIcons.trash2,
              label: 'Clear',
              onTap: all.isEmpty ? null : log.clear,
            ),
          ],
          pinnedHeight: 60,
          pinnedBelowHeader: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: PillTabs(
              fullWidth: false,
              items: [
                ('all', 'All ${all.length}'),
                ('errors', 'Errors $errors'),
              ],
              value: _filter,
              onChanged: (v) => setState(() => _filter = v),
            ),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                PageScaffold.sidePadding,
                4,
                PageScaffold.sidePadding,
                0,
              ),
              sliver: SliverList.list(
                children: [
                  SureTextField(
                    controller: _search,
                    placeholder: 'Search path, status or error code',
                    startIcon: LucideIcons.search,
                    textInputAction: TextInputAction.search,
                  ),
                  const SizedBox(height: SureSpace.x3),
                  _Summary(calls: all),
                  const SizedBox(height: SureSpace.x4),
                ],
              ),
            ),
            if (calls.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: all.isEmpty
                      ? LucideIcons.radioTower
                      : LucideIcons.searchX,
                  title: all.isEmpty ? 'No calls yet' : 'Nothing matches',
                  description: all.isEmpty
                      ? 'Use the app and every API call shows up here'
                      : 'Try another path, method or status',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: PageScaffold.sidePadding,
                ),
                sliver: SliverList.separated(
                  itemCount: calls.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: SureSpace.x2),
                  itemBuilder: (context, i) => _CallCard(
                    key: ValueKey(calls[i].id),
                    call: calls[i],
                    onTap: () =>
                        context.push(AppRoutes.apiInspectorCall(calls[i].id)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Calls / errors / average time, over everything logged.
class _Summary extends StatelessWidget {
  const _Summary({required this.calls});

  final List<ApiCall> calls;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = calls.where((x) => x.duration != null).toList();
    final avg = done.isEmpty
        ? null
        : done.map((x) => x.duration!.inMilliseconds).reduce((a, b) => a + b) ~/
              done.length;
    final errors = calls.where((x) => x.isError).length;
    Widget tile(String label, String value, Color ink) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: SureRadius.all(SureRadius.medium),
          border: Border.all(color: c.boxBorderFaded),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: SureText.caption1().copyWith(color: c.inkFaded)),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SureText.body1(SureTypography.bold).copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
    return Row(
      spacing: SureSpace.x2,
      children: [
        tile('Calls', '${calls.length}', c.ink),
        tile('Errors', '$errors', errors > 0 ? c.criticalInk : c.ink),
        tile('Avg time', avg == null ? '–' : _ms(avg), c.ink),
      ],
    );
  }
}

class _CallCard extends StatelessWidget {
  const _CallCard({super.key, required this.call, required this.onTap});

  final ApiCall call;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final query = call.uri.query;
    final meta = [
      DateFormat('HH:mm:ss').format(MyanmarTime.fromUtc(call.startedAt)),
      if (call.duration != null) _ms(call.duration!.inMilliseconds),
      if (call.responseBytes != null) _bytes(call.responseBytes!),
      ?call.problemCode,
      ?call.failure,
    ].join('  ·  ');
    return PressScale(
      onTap: onTap,
      scale: 0.98,
      semanticLabel:
          '${call.method} ${call.shortPath}, ${_statusText(call)}, $meta',
      child: AnimatedContainer(
        duration: SureMotion.medium,
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        decoration: BoxDecoration(
          color: c.raised,
          borderRadius: SureRadius.all(SureRadius.large),
          border: Border.all(
            color: call.isError
                ? c.critical.withValues(alpha: 0.35)
                : c.boxBorderFaded,
          ),
        ),
        child: Row(
          children: [
            _MethodPill(call.method),
            const SizedBox(width: SureSpace.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    call.shortPath,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SureText.body2(SureTypography.medium)
                        .copyWith(color: c.ink),
                  ),
                  if (query.isNotEmpty)
                    Text(
                      '?${ApiRedact.uri(call.uri).query}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SureText.caption1().copyWith(color: c.inkFaded),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    meta,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SureText.caption2(SureTypography.regular)
                        .copyWith(color: c.inkFaded),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SureSpace.x2),
            _StatusPill(call),
            Icon(LucideIcons.chevronRight, size: 16, color: c.inkFaded),
          ],
        ),
      ),
    );
  }
}

/// One call in full: overview, then Response / Request / Headers.
class ApiCallScreen extends ConsumerStatefulWidget {
  const ApiCallScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<ApiCallScreen> createState() => _ApiCallScreenState();
}

class _ApiCallScreenState extends ConsumerState<ApiCallScreen> {
  String _tab = 'response';

  void _copy(String text, String what) {
    Clipboard.setData(ClipboardData(text: text));
    SureToast.show(context, '$what copied');
  }

  @override
  Widget build(BuildContext context) {
    final log = ref.watch(apiInspectorLogProvider);
    if (log == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: log,
      builder: (context, _) {
        final call = log.byId(widget.id);
        if (call == null) {
          return const PageScaffold(
            title: 'API call',
            slivers: [
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: LucideIcons.history,
                  title: 'This call was cleared',
                ),
              ),
            ],
          );
        }
        return PageScaffold(
          title: '${call.method} ${call.shortPath}',
          subtitle: _statusText(call),
          maxContentWidth: 840,
          pinnedHeight: 60,
          pinnedBelowHeader: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: PillTabs(
              items: const [
                ('response', 'Response'),
                ('request', 'Request'),
                ('headers', 'Headers'),
              ],
              value: _tab,
              onChanged: (v) => setState(() => _tab = v),
            ),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                PageScaffold.sidePadding,
                4,
                PageScaffold.sidePadding,
                0,
              ),
              sliver: SliverList.list(
                children: [
                  _Overview(call: call, onCopy: _copy),
                  const SizedBox(height: SureSpace.x4),
                  // Out, then in: a cross-fade would stack two tabs of
                  // different heights for a moment.
                  AnimatedSwitcher(
                    duration: SureMotion.medium,
                    switchInCurve: const Interval(
                      0.5,
                      1,
                      curve: Curves.easeOut,
                    ),
                    switchOutCurve: const Interval(
                      0.5,
                      1,
                      curve: Curves.easeIn,
                    ),
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topCenter,
                      children: [...previous, ?current],
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(_tab),
                      child: switch (_tab) {
                        'request' => _RequestTab(call: call, onCopy: _copy),
                        'headers' => _HeadersTab(call: call, onCopy: _copy),
                        _ => _ResponseTab(call: call, onCopy: _copy),
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

typedef _CopyFn = void Function(String text, String what);

class _Overview extends StatelessWidget {
  const _Overview({required this.call, required this.onCopy});

  final ApiCall call;
  final _CopyFn onCopy;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final url = '${ApiRedact.uri(call.uri)}';
    final rows = <(String, String)>[
      (
        'Time',
        DateFormat('d MMM y, HH:mm:ss')
            .format(MyanmarTime.fromUtc(call.startedAt)),
      ),
      if (call.duration != null)
        ('Duration', _ms(call.duration!.inMilliseconds)),
      if (call.responseBytes != null) ('Size', _bytes(call.responseBytes!)),
      if (call.problemCode != null) ('Error code', call.problemCode!),
      if (call.failure != null) ('Failure', call.failure!),
    ];
    return OutlinedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MethodPill(call.method),
              const SizedBox(width: SureSpace.x2),
              _StatusPill(call, large: true),
              const Spacer(),
              if (call.pending)
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: c.primaryInk,
                  ),
                ),
            ],
          ),
          const SizedBox(height: SureSpace.x3),
          SelectableText(url, style: _mono(context).copyWith(color: c.ink)),
          const SizedBox(height: SureSpace.x3),
          for (final (k, v) in rows) _KeyValue(k, v),
          const SizedBox(height: SureSpace.x3),
          Wrap(
            spacing: SureSpace.x2,
            runSpacing: SureSpace.x2,
            children: [
              _ChipButton(
                icon: LucideIcons.link,
                label: 'Copy URL',
                onTap: () => onCopy(url, 'URL'),
              ),
              _ChipButton(
                icon: LucideIcons.squareTerminal,
                label: 'Copy cURL',
                onTap: () => onCopy(ApiRedact.curl(call), 'cURL'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResponseTab extends StatelessWidget {
  const _ResponseTab({required this.call, required this.onCopy});

  final ApiCall call;
  final _CopyFn onCopy;

  @override
  Widget build(BuildContext context) {
    if (call.pending) {
      return const EmptyState(
        icon: LucideIcons.hourglass,
        title: 'Waiting for the response',
      );
    }
    if (call.responseBody == null || call.responseBody == '') {
      return EmptyState(
        icon: LucideIcons.fileX,
        title: 'No response body',
        description: call.failure,
      );
    }
    return _BodyCard(title: 'Body', body: call.responseBody, onCopy: onCopy);
  }
}

class _RequestTab extends StatelessWidget {
  const _RequestTab({required this.call, required this.onCopy});

  final ApiCall call;
  final _CopyFn onCopy;

  @override
  Widget build(BuildContext context) {
    final query = ApiRedact.uri(call.uri).queryParameters;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (query.isNotEmpty) ...[
          _TableCard(title: 'Query', values: query, onCopy: onCopy),
          const SizedBox(height: SureSpace.x3),
        ],
        if (call.requestBody == null)
          const EmptyState(icon: LucideIcons.fileX, title: 'No request body')
        else
          _BodyCard(title: 'Body', body: call.requestBody, onCopy: onCopy),
      ],
    );
  }
}

class _HeadersTab extends StatelessWidget {
  const _HeadersTab({required this.call, required this.onCopy});

  final ApiCall call;
  final _CopyFn onCopy;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _TableCard(
        title: 'Request',
        values: ApiRedact.headers(call.requestHeaders),
        onCopy: onCopy,
        note: 'The bearer token is added after this point and is not shown.',
      ),
      const SizedBox(height: SureSpace.x3),
      if (call.responseHeaders.isNotEmpty)
        _TableCard(
          title: 'Response',
          values: ApiRedact.headers(call.responseHeaders),
          onCopy: onCopy,
        ),
    ],
  );
}

/// A JSON (or text) body: collapsible tree, Copy, Expand / Collapse all.
class _BodyCard extends StatefulWidget {
  const _BodyCard({
    required this.title,
    required this.body,
    required this.onCopy,
  });

  final String title;
  final Object? body;
  final _CopyFn onCopy;

  @override
  State<_BodyCard> createState() => _BodyCardState();
}

class _BodyCardState extends State<_BodyCard> {
  final _tree = GlobalKey<JsonTreeState>();
  bool _raw = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final value = ApiRedact.body(widget.body);
    final structured = value is Map || value is List;
    final text = ApiRedact.pretty(widget.body);
    return OutlinedCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                widget.title,
                style: SureText.body2(SureTypography.bold)
                    .copyWith(color: c.ink),
              ),
              const Spacer(),
              if (structured) ...[
                _SmallIcon(
                  icon: _raw ? LucideIcons.listTree : LucideIcons.code,
                  label: _raw ? 'Tree' : 'Raw',
                  onTap: () => setState(() => _raw = !_raw),
                ),
                if (!_raw) ...[
                  _SmallIcon(
                    icon: LucideIcons.chevronsUpDown,
                    label: 'Expand all',
                    onTap: () => _tree.currentState?.expandAll(),
                  ),
                  _SmallIcon(
                    icon: LucideIcons.chevronsDownUp,
                    label: 'Collapse all',
                    onTap: () => _tree.currentState?.collapseAll(),
                  ),
                ],
              ],
              _SmallIcon(
                icon: LucideIcons.copy,
                label: 'Copy',
                onTap: () => widget.onCopy(text, widget.title),
              ),
            ],
          ),
          const SizedBox(height: SureSpace.x2),
          if (structured && !_raw)
            JsonTree(
              key: _tree,
              value: value,
              onCopy: (v) => widget.onCopy(v, 'Value'),
            )
          else
            SelectableText(text, style: _mono(context).copyWith(color: c.ink)),
        ],
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  const _TableCard({
    required this.title,
    required this.values,
    required this.onCopy,
    this.note,
  });

  final String title;
  final Map<String, String> values;
  final _CopyFn onCopy;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final keys = values.keys.toList()..sort();
    return OutlinedCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: SureText.body2(SureTypography.bold)
                    .copyWith(color: c.ink),
              ),
              const Spacer(),
              _SmallIcon(
                icon: LucideIcons.copy,
                label: 'Copy',
                onTap: () => onCopy(
                  [for (final k in keys) '$k: ${values[k]}'].join('\n'),
                  title,
                ),
              ),
            ],
          ),
          const SizedBox(height: SureSpace.x1),
          for (final k in keys) _KeyValue(k, values[k]!, mono: true),
          if (note != null) ...[
            const SizedBox(height: SureSpace.x2),
            Text(note!, style: SureText.caption1().copyWith(color: c.inkFaded)),
          ],
        ],
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue(this.k, this.v, {this.mono = false});

  final String k;
  final String v;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final valueStyle = mono
        ? _mono(context).copyWith(color: c.ink)
        : SureText.body3().copyWith(color: c.ink);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              k,
              style: SureText.caption1().copyWith(color: c.inkFaded),
            ),
          ),
          Expanded(child: SelectableText(v, style: valueStyle)),
        ],
      ),
    );
  }
}

class _MethodPill extends StatelessWidget {
  const _MethodPill(this.method);

  final String method;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (method) {
      'GET' => (c.primaryFaded, c.primaryInk),
      'POST' => (c.positiveFaded, c.positiveInk),
      'PUT' || 'PATCH' => (c.warningFaded, c.warningInk),
      'DELETE' => (c.criticalFaded, c.criticalInk),
      _ => (c.neutralFaded, c.inkFaded),
    };
    return Container(
      constraints: const BoxConstraints(minWidth: 52),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: SureRadius.all(SureRadius.small),
      ),
      alignment: Alignment.center,
      child: Text(
        method,
        style: SureText.caption2(SureTypography.bold).copyWith(color: fg),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.call, {this.large = false});

  final ApiCall call;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final s = call.statusCode;
    final color = call.pending
        ? 'neutral'
        : s == null || s >= 500
        ? 'critical'
        : s >= 400
        ? 'warning'
        : s >= 300
        ? 'neutral'
        : 'positive';
    final label = call.pending
        ? '…'
        : s == null
        ? 'Failed'
        : large
        ? '$s ${_reason(s)}'.trim()
        : '$s';
    return StatusBadge(label: label, color: color);
  }
}

class _ChipButton extends StatelessWidget {
  const _ChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PressScale(
      onTap: onTap,
      scale: 0.96,
      semanticLabel: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: c.neutralFaded,
          borderRadius: SureRadius.all(SureRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Icon(icon, size: 14, color: c.ink),
            Text(
              label,
              style: SureText.caption1(SureTypography.medium)
                  .copyWith(color: c.ink),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallIcon extends StatelessWidget {
  const _SmallIcon({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: PressScale(
      onTap: onTap,
      scale: 0.9,
      semanticLabel: label,
      child: SizedBox.square(
        dimension: 36,
        child: Icon(icon, size: 16, color: context.colors.inkFaded),
      ),
    ),
  );
}

/// 40 pt disc like the back button, for header actions.
class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: PressScale(
        onTap: onTap,
        scale: 0.94,
        semanticLabel: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.neutralFaded,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 40,
            child: Icon(icon, size: 18, color: c.ink),
          ),
        ),
      ),
    );
  }
}

TextStyle _mono(BuildContext context) => jsonMono(context);

String _ms(int ms) => ms < 1000
    ? '$ms ms'
    : '${(ms / 1000).toStringAsFixed(ms < 10000 ? 2 : 1)} s';

String _bytes(int b) => b < 1024
    ? '$b B'
    : b < 1024 * 1024
    ? '${(b / 1024).toStringAsFixed(1)} KB'
    : '${(b / 1024 / 1024).toStringAsFixed(1)} MB';

String _statusText(ApiCall c) => c.pending
    ? 'Pending'
    : c.statusCode == null
    ? (c.failure ?? 'Failed')
    : '${c.statusCode} ${_reason(c.statusCode!)}'.trim();

String _reason(int s) => switch (s) {
  200 => 'OK',
  201 => 'Created',
  202 => 'Accepted',
  204 => 'No Content',
  304 => 'Not Modified',
  400 => 'Bad Request',
  401 => 'Unauthorized',
  403 => 'Forbidden',
  404 => 'Not Found',
  409 => 'Conflict',
  422 => 'Unprocessable',
  426 => 'Upgrade Required',
  429 => 'Too Many Requests',
  500 => 'Server Error',
  502 => 'Bad Gateway',
  503 => 'Unavailable',
  504 => 'Gateway Timeout',
  _ => '',
};
