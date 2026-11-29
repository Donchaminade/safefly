import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

typedef Ph = PhosphorIconsRegular;
typedef PhFill = PhosphorIconsFill;
typedef PhBold = PhosphorIconsBold;

/// Colours sampled from the reel.
class Palette {
  static const page = Color(0xFFF4F4F1);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF15171C);
  static const sub = Color(0xFF6B6F76);
  static const faint = Color(0xFF9EA2A8);
  static const line = Color(0xFFEAEAE6);
  static const green = Color(0xFF1F8A4C);
  static const greenDeep = Color(0xFF17703D);
  static const greenLight = Color(0xFF5BC38A);
  static const mint = Color(0xFFE5F3EA);
  static const mintSoft = Color(0xFFF0F8F2);
  static const red = Color(0xFFF0384D);
  static const blue = Color(0xFF2F7BE5);
  static const navy = Color(0xFF15398C);
  static const sky = Color(0xFF3F9BE8);
  static const gold = Color(0xFFF4B740);

  static const button = LinearGradient(
    colors: [Color(0xFF1C8148), Color(0xFF3BAA66), Color(0xFF8ED7A8)],
    stops: [0, 0.55, 1],
  );
}

class Faces {
  static TextStyle sans(double size, {double weight = 400, Color color = Palette.ink, double? height, double spacing = 0}) {
    final w = weight >= 760
        ? FontWeight.w800
        : weight >= 660
            ? FontWeight.w700
            : weight >= 560
                ? FontWeight.w600
                : weight >= 460
                    ? FontWeight.w500
                    : FontWeight.w400;
    return TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      fontWeight: w,
      color: color,
      height: height,
      letterSpacing: spacing == 0 ? -size * 0.012 : spacing,
    );
  }
}

/// iOS-like "swift" ease used everywhere in the reel.
const swift = Cubic(0.2, 0.9, 0.25, 1.0);
const silk = Cubic(0.32, 0.72, 0, 1);

double span(double t, double a, double b, [Curve curve = Curves.linear]) {
  if (b <= a) return t >= b ? 1 : 0;
  final x = ((t - a) / (b - a)).clamp(0.0, 1.0);
  return curve.transform(x);
}

/// Damped spring that lands exactly on 1.
double overshoot(double p, {double damping = 7, double freq = 1.6}) {
  if (p <= 0) return 0;
  if (p >= 1) return 1;
  final v = 1 - math.exp(-damping * p) * math.cos(2 * math.pi * freq * p);
  return v + (1 - v) * math.pow(p, 6);
}

double lerp(double a, double b, double t) => lerpDouble(a, b, t)!;

class Haptic {
  static void light() => HapticFeedback.lightImpact();
  static void medium() => HapticFeedback.mediumImpact();
  static void click() => HapticFeedback.selectionClick();
}

/// The intro clock shared by a screen (value in seconds).
class Stage extends InheritedWidget {
  const Stage({super.key, required this.clock, required super.child});
  final Animation<double> clock;

  static Animation<double> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Stage>()?.clock ?? const AlwaysStoppedAnimation(99);

  @override
  bool updateShouldNotify(Stage old) => old.clock != clock;
}

/// Build an intro controller measured in seconds.
AnimationController stageController(TickerProvider vsync, double seconds) =>
    AnimationController(vsync: vsync, upperBound: seconds, duration: Duration(milliseconds: (seconds * 1000).round()));

bool reducedMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Fade + slide in on the Stage clock.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.at, this.length = 0.6, this.offset = const Offset(0, 14), this.scale = 1, required this.child});
  final double at;
  final double length;
  final Offset offset;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    return AnimatedBuilder(
      animation: clock,
      child: child,
      builder: (context, child) {
        final p = span(clock.value, at, at + length, swift);
        if (p >= 1) return child!;
        return Opacity(
          opacity: span(clock.value, at, at + length * 0.6),
          child: Transform.translate(
            offset: offset * (1 - p),
            child: Transform.scale(scale: lerp(scale, 1, p), child: child),
          ),
        );
      },
    );
  }
}

/// Word that rises from behind a mask with a spring (headline).
class RiseWord extends StatelessWidget {
  const RiseWord(this.text, {super.key, required this.at, required this.style, this.length = 0.75});
  final String text;
  final double at;
  final double length;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    return AnimatedBuilder(
      animation: clock,
      builder: (context, _) {
        final p = span(clock.value, at, at + length);
        final e = overshoot(p, damping: 7);
        return ClipRect(
          clipper: const _Above(top: -20, bottom: 6),
          child: Opacity(
            opacity: (p * 3).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, (1 - e) * (style.fontSize ?? 30) * 0.9638),
              child: Text(text, style: style),
            ),
          ),
        );
      },
    );
  }
}

class _Above extends CustomClipper<Rect> {
  const _Above({required this.top, required this.bottom});
  final double top;
  final double bottom;
  @override
  Rect getClip(Size size) => Rect.fromLTRB(-40, top, size.width + 40, size.height + bottom);
  @override
  bool shouldReclip(_Above old) => false;
}

/// Hand-drawn tapered stroke along a cubic bezier.
class Brush extends StatelessWidget {
  const Brush({super.key, required this.points, required this.progress, this.width = 3.4, this.color = Palette.green});
  final List<Offset> points;
  final double progress;
  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(child: CustomPaint(painter: _BrushPainter(points, progress, width, color)));
}

class _BrushPainter extends CustomPainter {
  _BrushPainter(this.points, this.progress, this.width, this.color);
  final List<Offset> points;
  final double progress;
  final double width;
  final Color color;

  Offset _at(double t) {
    final p = points;
    final u = 1 - t;
    return p[0] * (u * u * u) + p[1] * (3 * u * u * t) + p[2] * (3 * u * t * t) + p[3] * (t * t * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    const steps = 48;
    final end = progress.clamp(0.0, 1.0);
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final t = end * i / steps;
      final a = _at(t);
      final b = _at((t + 0.01).clamp(0.0, 1.0));
      var d = b - a;
      if (d.distance == 0) d = const Offset(1, 0);
      final n = Offset(-d.dy, d.dx) / d.distance;
      final w = width * 0.5 * math.sin(math.pi * t).clamp(0.08, 1.0);
      left.add(a + n * w);
      right.add(a - n * w);
    }
    final path = Path()..moveTo(left.first.dx, left.first.dy);
    for (final o in left.skip(1)) {
      path.lineTo(o.dx, o.dy);
    }
    for (final o in right.reversed) {
      path.lineTo(o.dx, o.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color..isAntiAlias = true);
  }

  @override
  bool shouldRepaint(_BrushPainter old) => old.progress != progress;
}

/// Slot-machine digits (price, rating, reviews).
class Roll extends StatelessWidget {
  const Roll(this.text, {super.key, required this.progress, required this.style});
  final String text;
  final double progress;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final h = (style.fontSize ?? 14) * 1.22;
    final chars = text.split('');
    var digitIndex = 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final c in chars)
          if (RegExp(r'\d').hasMatch(c))
            _digit(int.parse(c), digitIndex++, h)
          else
            Text(c, style: style.copyWith(height: 1.22)),
      ],
    );
  }

  Widget _digit(int d, int i, double h) {
    final local = span(progress, i * 0.08, 0.7 + i * 0.08, Curves.easeOutCubic);
    final turns = 2 + i;
    final f = d + 10 * turns * (1 - local);
    final base = f.floor();
    final frac = f - base;
    final cur = base % 10;
    final next = (base + 1) % 10;
    final opacity = progress <= 0 ? 0.0 : (progress * 4).clamp(0.0, 1.0);
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        height: h,
        child: ClipRect(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Transform.translate(offset: Offset(0, frac * h), child: Text('$cur', style: style.copyWith(height: 1.22))),
              if (frac > 0.001)
                Transform.translate(offset: Offset(0, (frac - 1) * h), child: Text('$next', style: style.copyWith(height: 1.22))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Press feedback: scale down on press, spring back.
class Tap extends StatefulWidget {
  const Tap({super.key, required this.child, this.onTap, this.scale = 0.95, this.haptic = true});
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 120), reverseDuration: const Duration(milliseconds: 420));

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => c.forward(),
      onTapCancel: () => c.reverse(),
      onTapUp: (_) => c.reverse(),
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) Haptic.click();
              widget.onTap!();
            },
      child: AnimatedBuilder(
        animation: c,
        child: widget.child,
        builder: (context, child) {
          final v = c.status == AnimationStatus.reverse ? overshoot(1 - c.value, damping: 6) : 1 - c.value;
          return Transform.scale(scale: lerp(widget.scale, 1, v.clamp(0.0, 1.15)), child: child);
        },
      ),
    );
  }
}

class Glyph extends StatelessWidget {
  const Glyph(this.icon, {super.key, this.size = 20, this.color = Palette.ink});
  final IconData icon;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Icon(icon, size: size, color: color);
}

/// White circular icon button (bell, share, heart, back).
class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.child, this.onTap, this.size = 40, this.color = Palette.white});
  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Tap(
        onTap: onTap,
        scale: 0.88,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 4))],
          ),
          child: child,
        ),
      );
}

/// Arc spinner drawn inside the collapsed search button.
class Spinner extends CustomPainter {
  Spinner(this.t, {this.color = Palette.white});
  final double t;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2 - 2);
    canvas.drawArc(
      r,
      t * math.pi * 2,
      math.pi * 1.3,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(Spinner old) => old.t != t;
}

/// Confetti burst (26 rounded rects, same maths as the reel).
class Confetti extends CustomPainter {
  Confetti(this.p);
  final double p;
  static const _colors = [Color(0xFF1F8F50), Color(0xFFF4B740), Color(0xFF2F7BE5), Color(0xFFF0384D), Color(0xFF5BC38A), Color(0xFFB57BFF)];

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0 || p >= 1) return;
    final c = size.center(Offset.zero);
    for (var i = 0; i < 26; i++) {
      final a = -math.pi / 2 + (i / 26 - 0.5) * math.pi * 1.15;
      final v = 90 + (i * 37 % 60);
      final x = c.dx + math.cos(a) * v * p * 1.3;
      final y = c.dy + math.sin(a) * v * p * 1.5 + 130 * p * p;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p * 8 + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-3, -5, 6, 10), const Radius.circular(2)),
        Paint()..color = _colors[i % _colors.length].withValues(alpha: (1 - p * p).clamp(0.0, 1.0)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(Confetti old) => old.p != p;
}

/// Gradient green pill with glow (Search Hotels, Reserve Now).
class GreenPill extends StatelessWidget {
  const GreenPill({super.key, required this.child, this.height = 50, this.width, this.onTap});
  final Widget child;
  final double height;
  final double? width;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Tap(
        onTap: onTap,
        scale: 0.97,
        child: Container(
          height: height,
          width: width,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: Palette.button,
            borderRadius: BorderRadius.circular(height),
            boxShadow: const [BoxShadow(color: Color(0x553BAA66), blurRadius: 18, offset: Offset(0, 8))],
          ),
          child: child,
        ),
      );
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 21});
  final double size;
  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: [
          TextSpan(text: 'Safefly', style: Faces.sans(size, weight: 800, color: Palette.navy, spacing: -0.6)),
          TextSpan(text: '.com', style: Faces.sans(size, weight: 600, color: Palette.sky, spacing: -0.4)),
        ]),
      );
}

/// Simple card surface used across secondary screens.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 20, this.color = Palette.white});
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 18, offset: Offset(0, 6))],
        ),
        child: child,
      );
}

/// Page route that fades + rises like the reel's secondary motion.
class RisePage<T> extends PageRouteBuilder<T> {
  RisePage(Widget page)
      : super(
          transitionDuration: const Duration(milliseconds: 520),
          reverseTransitionDuration: const Duration(milliseconds: 380),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (context, a, s, child) {
            final e = silk.transform(a.value);
            return Opacity(
              opacity: a.value.clamp(0.0, 1.0),
              child: Transform.translate(offset: Offset(0, 40 * (1 - e)), child: child),
            );
          },
        );
}

/// Shared header for secondary screens.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title, this.trailing, this.back = true});
  final String title;
  final Widget? trailing;
  final bool back;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Row(
          children: [
            if (back) ...[
              RoundButton(onTap: () => Navigator.of(context).maybePop(), child: const Glyph(Ph.arrowLeft, size: 19)),
              const SizedBox(width: 14),
            ],
            Expanded(child: Text(title, style: Faces.sans(22, weight: 700), overflow: TextOverflow.ellipsis)),
            ?trailing,
          ],
        ),
      );
}

void toast(BuildContext context, String text, {String? action, VoidCallback? onAction}) {
  final m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: Palette.ink,
    margin: const EdgeInsets.fromLTRB(20, 0, 20, 96),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    duration: const Duration(milliseconds: 2200),
    persist: false,
    content: Text(text, style: Faces.sans(13.5, weight: 500, color: Palette.white)),
    action: action == null ? null : SnackBarAction(label: action, textColor: Palette.greenLight, onPressed: onAction ?? () {}),
  ));
}

/// Neutral initials avatar (no photo of a real person).
class LetterAvatar extends StatelessWidget {
  const LetterAvatar({super.key, required this.name, this.size = 40, this.border = true});
  final String name;
  final double size;
  final bool border;
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Palette.mint, Color(0xFFCDEBD8)]),
          border: border ? Border.all(color: Palette.white, width: size > 60 ? 3 : 2) : null,
          boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 10, offset: Offset(0, 3))],
        ),
        child: Text(initials, style: Faces.sans(size * 0.36, weight: 700, color: Palette.greenDeep, spacing: 0.2)),
      );
}
