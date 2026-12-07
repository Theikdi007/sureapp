import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';
import '../tokens/sure_colors.dart';
import '../tokens/sure_metrics.dart';
import 'glass_lens.dart';
import 'glass_tier.dart';

/// Forces every [GlassSurface] below it to one tier (previews, QA, tests).
class GlassTierOverride extends InheritedWidget {
  const GlassTierOverride({
    super.key,
    required this.tier,
    required super.child,
  });

  /// Null = use the device tier.
  final GlassTier? tier;

  static GlassTier? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassTierOverride>()?.tier;

  @override
  bool updateShouldNotify(GlassTierOverride old) => old.tier != tier;
}

/// The only way to draw glass in the app (nav bars, sheets, floating
/// buttons, overlays). Picks its tier from [glassTierProvider].
class GlassSurface extends ConsumerWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(SureRadius.xl)),
    this.padding,
    this.shadow = true,
    this.tier,
    this.tint,
    this.solidColor,
    this.interactive = false,
    this.edge = false,
    this.flat = false,
    this.pressScale = 0.95,
  });

  /// Size while pressed when [interactive]: the prototype's `style-active`
  /// scale (0.94 for 40 pt discs, 0.95 for the search bubble).
  final double pressScale;

  /// Plain glass, as the prototype's floating tab bar draws it: tint,
  /// blur and saturation only, no edge lens, rim or sheen. Those draw a
  /// second tone around the edge that a 62 pt bar can't hide, so the bar
  /// would read as two shapes instead of one sheet of glass.
  final bool flat;

  /// A full-width bar at the screen edge (status bar strip, pinned page
  /// header). Like iOS 26's scroll-edge effect it is tinted with the page
  /// colour and has no rim, lens or border: at rest it is indistinguishable
  /// from the page, so every screen's top looks the same, and it only
  /// frosts what scrolls under it.
  final bool edge;

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool shadow;

  /// Forces a tier (previews, tests). Normally null.
  final GlassTier? tier;

  /// Overrides the `glassTint` token, e.g. white 20% over a dark gradient.
  /// The solid tier then uses it at full opacity.
  final Color? tint;

  /// Fill for the solid tier (Reduce Transparency, low power). Defaults to
  /// the opaque tint or `raised`.
  final Color? solidColor;

  /// Glass controls answer a touch: the glass shrinks to [pressScale] like
  /// the prototype's buttons and lights up under the finger (iOS 26), then
  /// springs back. For tappable glass
  /// (floating buttons); the tap itself stays with the child.
  final bool interactive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surface = _surface(context, ref);
    return interactive
        ? _GlassPress(scale: pressScale, child: surface)
        : surface;
  }

  Widget _surface(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    var t =
        tier ??
        GlassTierOverride.maybeOf(context) ??
        ref.watch(glassTierProvider);
    if (MediaQuery.highContrastOf(context)) t = GlassTier.solid;

    Widget content = padding == null
        ? child
        : Padding(padding: padding!, child: child);

    if (edge) {
      if (t == GlassTier.solid) {
        return ColoredBox(color: c.page, child: content);
      }
      final glass = ClipRect(
        child: BackdropFilter(
          filter: t == GlassTier.liquid ? _liquidFilter : _frostedFilter,
          child: ColoredBox(
            color: c.page.withValues(alpha: _edgeTint),
            child: content,
          ),
        ),
      );
      // At rest the bar is the page (the prototype's status bar). The blur
      // reaches past the bar's bottom edge, so as glass it would smear the
      // first row's avatar or card into a grey band with nothing under it.
      return _ScrolledUnder(
        resting: ColoredBox(color: c.page, child: content),
        scrolled: glass,
      );
    }

    final shadows = shadow ? SureShadow.glass(c.shadow) : null;

    if (t == GlassTier.solid) {
      return DecoratedBox(
        decoration: BoxDecoration(
          // Without blur the tint is shown opaque (over the page color) so
          // text keeps its contrast; [solidColor] overrides, e.g. on a
          // dark gradient.
          color:
              solidColor ??
              (this.tint == null
                  ? c.raised
                  : Color.alphaBlend(this.tint!.withValues(alpha: 1), c.page)),
          borderRadius: borderRadius,
          border: Border.all(color: c.border),
          boxShadow: shadows,
        ),
        child: ClipRRect(borderRadius: borderRadius, child: content),
      );
    }

    final liquid = t == GlassTier.liquid;
    // Frosted has no saturation boost, so it gets a denser tint to keep text
    // contrast at the same level.
    final base = this.tint ?? c.glassTint;
    final tint = liquid
        ? base
        : base.withValues(alpha: (base.a + 0.15).clamp(0, 1));

    final surface = DecoratedBox(
      decoration: BoxDecoration(color: tint, borderRadius: borderRadius),
      position: DecorationPosition.background,
      child: flat
          ? content
          : liquid
          // Behind the content: the sheen must not wash out the colors of
          // buttons and text sitting on the glass.
          ? CustomPaint(
              painter: _SpecularRimPainter(radius: borderRadius, colors: c),
              child: content,
            )
          : DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(color: c.borderFaded),
              ),
              child: content,
            ),
    );
    content = liquid && !flat && GlassLens.available
        // iOS 26: blur + saturation, then the edge lens.
        ? GlassLensBackdrop(
            inner: _liquidFilter,
            radius: borderRadius.topLeft.x,
            child: surface,
          )
        : BackdropFilter(
            filter: liquid ? _liquidFilter : _frostedFilter,
            child: surface,
          );

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: borderRadius, boxShadow: shadows),
      child: RepaintBoundary(
        child: ClipRRect(borderRadius: borderRadius, child: content),
      ),
    );
  }

  /// Page tint of [edge] bars: enough to keep the clock and title readable
  /// over scrolled photos, light enough to still read as glass.
  static const double _edgeTint = 0.8;

  static final ui.ImageFilter _frostedFilter = ui.ImageFilter.blur(
    sigmaX: 12,
    sigmaY: 12,
    tileMode: TileMode.mirror,
  );

  static final ui.ImageFilter _liquidFilter = ui.ImageFilter.compose(
    outer: const ColorFilter.matrix(_saturate18),
    inner: ui.ImageFilter.blur(
      sigmaX: 20,
      sigmaY: 20,
      tileMode: TileMode.mirror,
    ),
  );

  /// Saturation 1.8 (the prototype's `saturate(1.8)`), Rec. 709 luma weights.
  static const List<double> _saturate18 = [
    1.6299, -0.5722, -0.0578, 0, 0, //
    -0.1701, 1.2278, -0.0578, 0, 0, //
    -0.1701, -0.5722, 1.7422, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}

class _GlassPress extends StatefulWidget {
  const _GlassPress({required this.scale, required this.child});

  final double scale;
  final Widget child;

  @override
  State<_GlassPress> createState() => _GlassPressState();
}

class _GlassPressState extends State<_GlassPress>
    with SingleTickerProviderStateMixin {
  late final _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    reverseDuration: const Duration(milliseconds: 420),
  );
  Offset? _at;

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (e) {
        setState(() => _at = e.localPosition);
        _press.forward();
      },
      onPointerMove: (e) => setState(() => _at = e.localPosition),
      onPointerUp: (_) => _press.reverse(),
      onPointerCancel: (_) => _press.reverse(),
      child: AnimatedBuilder(
        animation: _press,
        builder: (context, child) {
          // Springy on release, like the system controls.
          final v = _press.status == AnimationStatus.reverse
              ? Curves.easeOutBack.transform(_press.value)
              : Curves.easeOut.transform(_press.value);
          return Transform.scale(
            scale: reduceMotion ? 1 : 1 - (1 - widget.scale) * v,
            child: CustomPaint(
              foregroundPainter: _PressGlowPainter(
                at: _at,
                strength: _press.value,
              ),
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// The light under the finger.
class _PressGlowPainter extends CustomPainter {
  _PressGlowPainter({required this.at, required this.strength});

  final Offset? at;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (strength == 0) return;
    final center = at ?? size.center(Offset.zero);
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2)),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                Colors.white.withValues(alpha: 0.35 * strength),
                Colors.white.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: center, radius: size.longestSide * 0.75),
            ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PressGlowPainter old) =>
      old.at != at || old.strength != strength;
}

/// Light catching the top-left edge and a soft sheen across the top, the
/// cues that make glass read as a lens rather than a blur.
class _SpecularRimPainter extends CustomPainter {
  _SpecularRimPainter({required this.radius, required this.colors});

  final BorderRadius radius;
  final SureColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect).deflate(0.5);
    final rim = colors.glassRim;

    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            rim,
            rim.withValues(alpha: 0),
            rim.withValues(alpha: rim.a * 0.5),
          ],
          stops: const [0, 0.5, 1],
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.5),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            rim.withValues(alpha: rim.a * 0.25),
            rim.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpecularRimPainter old) =>
      old.radius != radius || old.colors != colors;
}

/// Shows [scrolled] once the enclosing scrollable has moved content under
/// the top edge, [resting] before that (or with no scrollable). Rebuilds
/// only when that flips, not on every scroll tick.
class _ScrolledUnder extends StatefulWidget {
  const _ScrolledUnder({required this.resting, required this.scrolled});

  final Widget resting;
  final Widget scrolled;

  @override
  State<_ScrolledUnder> createState() => _ScrolledUnderState();
}

class _ScrolledUnderState extends State<_ScrolledUnder> {
  ScrollPosition? _position;
  bool _under = false;

  bool get _isUnder {
    final p = _position;
    return p != null &&
        p.hasPixels &&
        p.hasContentDimensions &&
        p.pixels > p.minScrollExtent + 0.5;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (p == _position) return;
    _position?.removeListener(_onScroll);
    _position = p?..addListener(_onScroll);
    _under = _isUnder; // build runs next, no setState needed
  }

  void _onScroll() {
    if (_isUnder == _under) return;
    // A position can notify during layout (content size changes): defer.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isUnder != _under) setState(() => _under = _isUnder);
      });
    } else {
      setState(() => _under = _isUnder);
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _under ? widget.scrolled : widget.resting;
}
