import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_colors.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';

/// A collapsible JSON viewer: objects and arrays fold with a tap, values are
/// coloured by type, a long press copies a value. Opens three levels deep;
/// long arrays start folded and show their first [pageSize] items.
class JsonTree extends StatefulWidget {
  const JsonTree({super.key, required this.value, required this.onCopy});

  final Object? value;
  final ValueChanged<String> onCopy;

  static const pageSize = 50;

  @override
  State<JsonTree> createState() => JsonTreeState();
}

class JsonTreeState extends State<JsonTree> {
  /// Paths the user opened or closed; others follow [_openByDefault].
  final Map<String, bool> _open = {};

  /// Arrays showing more than [JsonTree.pageSize] items.
  final Map<String, int> _shown = {};

  bool _openByDefault(String path, int depth, Object? v) =>
      depth < 3 && !(v is List && v.length > 20);

  bool _isOpen(String path, int depth, Object? v) =>
      _open[path] ?? _openByDefault(path, depth, v);

  void expandAll() => setState(() {
    _open.clear();
    _walk(widget.value, r'$', (p) => _open[p] = true);
  });

  void collapseAll() => setState(() {
    _open.clear();
    _walk(widget.value, r'$', (p) => _open[p] = false);
    _open[r'$'] = true;
  });

  void _walk(Object? v, String path, void Function(String) f) {
    if (v is Map) {
      f(path);
      for (final e in v.entries) {
        _walk(e.value, '$path.${e.key}', f);
      }
    } else if (v is List) {
      f(path);
      for (var i = 0; i < v.length; i++) {
        _walk(v[i], '$path[$i]', f);
      }
    }
  }

  @override
  void didUpdateWidget(JsonTree oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.value, widget.value)) {
      _open.clear();
      _shown.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    _rows(rows, null, widget.value, r'$', 0, last: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  void _rows(
    List<Widget> out,
    String? key,
    Object? v,
    String path,
    int depth, {
    required bool last,
  }) {
    final container = v is Map || v is List;
    if (!container) {
      out.add(
        _Line(depth: depth, keyName: key, value: v, onCopy: widget.onCopy),
      );
      return;
    }
    final open = _isOpen(path, depth, v);
    final count = v is Map ? v.length : (v as List).length;
    out.add(
      _Line(
        depth: depth,
        keyName: key,
        value: v,
        open: open,
        count: count,
        onToggle: () => setState(() => _open[path] = !open),
        onCopy: widget.onCopy,
      ),
    );
    if (!open) return;
    if (v is Map) {
      final entries = v.entries.toList();
      for (var i = 0; i < entries.length; i++) {
        _rows(
          out,
          '${entries[i].key}',
          entries[i].value,
          '$path.${entries[i].key}',
          depth + 1,
          last: i == entries.length - 1,
        );
      }
    } else if (v is List) {
      final shown = _shown[path] ?? JsonTree.pageSize;
      final n = v.length < shown ? v.length : shown;
      for (var i = 0; i < n; i++) {
        _rows(out, '$i', v[i], '$path[$i]', depth + 1, last: i == n - 1);
      }
      if (v.length > n) {
        out.add(
          _MoreLine(
            depth: depth + 1,
            remaining: v.length - n,
            onTap: () =>
                setState(() => _shown[path] = shown + JsonTree.pageSize),
          ),
        );
      }
    }
  }
}

TextStyle jsonMono(BuildContext context) => SureText.caption1().copyWith(
  fontFamily: 'Menlo',
  fontFamilyFallback: const ['Roboto Mono', 'monospace'],
  height: 1.5,
);

class _Line extends StatelessWidget {
  const _Line({
    required this.depth,
    required this.keyName,
    required this.value,
    required this.onCopy,
    this.open = false,
    this.count = 0,
    this.onToggle,
  });

  final int depth;
  final String? keyName;
  final Object? value;
  final bool open;
  final int count;
  final VoidCallback? onToggle;
  final ValueChanged<String> onCopy;

  static const _indent = 14.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mono = jsonMono(context);
    final v = value;
    final container = v is Map || v is List;
    final spans = <InlineSpan>[
      if (keyName != null) ...[
        TextSpan(
          text: keyName,
          style: mono.copyWith(color: c.ink, fontWeight: SureTypography.medium),
        ),
        TextSpan(
          text: ': ',
          style: mono.copyWith(color: c.inkFaded),
        ),
      ],
      if (container)
        TextSpan(
          text: v is Map
              ? (open ? '{' : '{ $count ${count == 1 ? 'key' : 'keys'} }')
              : (open ? '[' : '[ $count ${count == 1 ? 'item' : 'items'} ]'),
          style: mono.copyWith(color: c.inkFaded),
        )
      else
        TextSpan(
          text: _literal(v),
          style: mono.copyWith(color: _color(c, v)),
        ),
    ];
    final line = Padding(
      padding: EdgeInsets.only(left: depth * _indent),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 18,
            height: mono.fontSize! * mono.height!,
            child: container
                ? AnimatedRotation(
                    turns: open ? 0.25 : 0,
                    duration: SureMotion.fast,
                    child: Icon(
                      LucideIcons.chevronRight,
                      size: 13,
                      color: c.inkFaded,
                    ),
                  )
                : null,
          ),
          Expanded(child: Text.rich(TextSpan(children: spans))),
        ],
      ),
    );
    return Semantics(
      button: container,
      expanded: container ? open : null,
      child: InkWell(
        onTap: onToggle,
        onLongPress: () => onCopy(
          v is String
              ? v
              : container
              ? const JsonEncoder.withIndent('  ').convert(v)
              : '$v',
        ),
        borderRadius: SureRadius.all(SureRadius.small),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: line,
        ),
      ),
    );
  }

  static String _literal(Object? v) => switch (v) {
    null => 'null',
    String s => '"$s"',
    _ => '$v',
  };

  static Color _color(SureColors c, Object? v) => switch (v) {
    null => c.inkPlaceholder,
    String _ => c.positiveInk,
    num _ => c.pointsInk,
    bool _ => c.primaryInk,
    _ => c.ink,
  };
}

class _MoreLine extends StatelessWidget {
  const _MoreLine({
    required this.depth,
    required this.remaining,
    required this.onTap,
  });

  final int depth;
  final int remaining;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(left: depth * _Line._indent + 18, top: 2),
        child: Text(
          'Show ${remaining > JsonTree.pageSize ? JsonTree.pageSize : remaining}'
          ' more of $remaining',
          style: jsonMono(context)
              .copyWith(color: c.primaryInk, fontWeight: SureTypography.medium),
        ),
      ),
    );
  }
}
