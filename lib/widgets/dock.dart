import 'package:flutter/material.dart';

import '../core/parts.dart';

class Dock extends StatefulWidget {
  const Dock({super.key, required this.tab, required this.onTap, required this.intro});
  final int tab;
  final ValueChanged<int> onTap;
  final Animation<double> intro;
  @override
  State<Dock> createState() => _DockState();
}

class _DockState extends State<Dock> with TickerProviderStateMixin {
  static const _tabs = [
    ('Home', Ph.house, PhFill.house),
    ('Bookings', Ph.calendarBlank, PhFill.calendarBlank),
    ('Trips', Ph.briefcase, PhFill.briefcase),
    ('Saved', Ph.heart, PhFill.heart),
    ('More', Ph.squaresFour, PhFill.squaresFour),
  ];
  late final ons = List.generate(5, (i) => AnimationController(vsync: this, duration: const Duration(milliseconds: 520), value: i == widget.tab ? 1 : 0));

  @override
  void didUpdateWidget(Dock old) {
    super.didUpdateWidget(old);
    if (old.tab != widget.tab) {
      ons[old.tab].animateTo(0, curve: Curves.easeOut, duration: const Duration(milliseconds: 260));
      ons[widget.tab].animateTo(1, curve: Curves.linear);
    }
  }

  @override
  void dispose() {
    for (final c in ons) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return AnimatedBuilder(
      animation: widget.intro,
      builder: (context, child) {
        final p = span(widget.intro.value, 0.1, 0.8, swift);
        return Transform.translate(offset: Offset(0, 90 * (1 - p)), child: child);
      },
      child: Container(
        height: 74 + bottom,
        padding: EdgeInsets.only(bottom: bottom),
        decoration: const BoxDecoration(
          color: Palette.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, -4))],
        ),
        child: LayoutBuilder(builder: (context, c) {
          final step = c.maxWidth / 5;
          return Stack(
            clipBehavior: Clip.none,
            children: [for (var i = 0; i < 5; i++) i == 2 ? _center(step * 2.5) : _tab(i, step * (i + 0.5))],
          );
        }),
      ),
    );
  }

  Widget _center(double cx) => Positioned(
        left: cx - 30,
        top: 9,
        width: 60,
        height: 56,
        child: Tap(
          onTap: () => widget.onTap(2),
          scale: 0.86,
          child: Center(
            child: AnimatedBuilder(
              animation: ons[2],
              builder: (context, _) {
                final on = ons[2].value;
                return Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Color.lerp(Palette.green, Palette.greenDeep, on),
                    shape: BoxShape.circle,
                    border: Border.all(color: Palette.white, width: 3),
                    boxShadow: const [BoxShadow(color: Color(0x551F8A4C), blurRadius: 14, offset: Offset(0, 6))],
                  ),
                  child: Transform.rotate(angle: on * 0.0, child: Glyph(on > 0.5 ? PhFill.briefcase : PhFill.briefcase, size: 21, color: Palette.white)),
                );
              },
            ),
          ),
        ),
      );

  Widget _tab(int i, double cx) {
    final (label, icon, active) = _tabs[i];
    return Positioned(
      left: cx - 38,
      top: 0,
      width: 76,
      height: 74,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTap(i),
        child: AnimatedBuilder(
          animation: ons[i],
          builder: (context, _) {
            final raw = ons[i].value;
            final on = raw.clamp(0.0, 1.0);
            final pop = ons[i].status == AnimationStatus.forward || (ons[i].isCompleted && raw == 1) ? overshoot(raw, damping: 6) : on;
            final color = Color.lerp(const Color(0xFF8A8E94), Palette.green, on)!;
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: 8,
                  child: Transform.scale(
                    scale: 0.4 + 0.6 * pop,
                    child: Opacity(
                      opacity: on,
                      child: Container(width: 54, height: 54, decoration: const BoxDecoration(color: Palette.mint, shape: BoxShape.circle)),
                    ),
                  ),
                ),
                Positioned(
                  top: 16,
                  width: 26,
                  height: 26,
                  child: Transform.scale(
                    scale: 1 + 0.12 * pop * (1 - on) + 0.04 * on,
                    child: Stack(alignment: Alignment.center, children: [
                      Opacity(opacity: 1 - on, child: Glyph(icon, size: 22, color: color)),
                      Opacity(opacity: on, child: Glyph(active, size: 22, color: color)),
                    ]),
                  ),
                ),
                Positioned(
                  top: 44,
                  child: Text(label, style: Faces.sans(10, weight: on > 0.5 ? 600 : 500, color: on > 0.5 ? Palette.ink : const Color(0xFF8A8E94))),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
