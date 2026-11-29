import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/parts.dart';
import '../core/store.dart';
import '../shell.dart';
import 'pickers.dart';
import 'results.dart';
import 'secondary.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => HomeState();
}

class HomeState extends State<Home> with TickerProviderStateMixin {
  static const introLength = 2.7;
  late final intro = stageController(this, introLength);
  late final chip = AnimationController(vsync: this, upperBound: 3, duration: const Duration(milliseconds: 520))..value = AppState.i.vertical.toDouble();
  late final search = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  late final spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat();
  late final hearts = List.generate(destinations.length, (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..value = 1);
  late final rows = List.generate(3, (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 380), value: 1));
  final open = <int>{};
  final scroll = ScrollController();
  final _searchKey = GlobalKey();
  final _cardKeys = List.generate(destinations.length, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (reducedMotion(context)) {
        intro.value = introLength;
      } else {
        intro.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    intro.dispose();
    chip.dispose();
    search.dispose();
    spin.dispose();
    for (final h in hearts) {
      h.dispose();
    }
    for (final r in rows) {
      r.dispose();
    }
    scroll.dispose();
    super.dispose();
  }

  void replay() {
    if (scroll.hasClients) scroll.animateTo(0, duration: const Duration(milliseconds: 400), curve: silk);
    intro.forward(from: 0);
  }

  void pick(int i) {
    if (AppState.i.vertical == i) return;
    Haptic.click();
    AppState.i.setVertical(i);
    chip.animateTo(i.toDouble(), curve: Curves.linear);
  }

  void like(int i) {
    Haptic.light();
    AppState.i.toggleDest(destinations[i].id);
    hearts[i].forward(from: 0);
  }

  /// Flips the row chevron; [sheet] opens the matching picker.
  Future<void> toggle(int i, {bool sheet = true}) async {
    Haptic.click();
    setState(() => open.contains(i) ? open.remove(i) : open.add(i));
    rows[i].forward(from: 0);
    if (!sheet) return;
    final s = AppState.i;
    if (i == 0) {
      await Navigator.of(context).push(RisePage(const DestinationSearch()));
    } else if (i == 1) {
      await showDates(context);
    } else {
      await showGuests(context, flights: s.vertical == 1, cars: s.vertical == 2);
    }
    if (!mounted) return;
    setState(() => open.remove(i));
    rows[i].forward(from: 0);
  }

  Future<void> go() async {
    if (search.isAnimating) return;
    Haptic.medium();
    await search.forward(from: 0);
    if (!mounted) return;
    final box = _searchKey.currentContext?.findRenderObject() as RenderBox?;
    final center = box == null ? null : box.localToGlobal(box.size.center(Offset.zero));
    final s = AppState.i;
    final shell = Shell.of(context);
    if (s.vertical == 0) {
      final top = stays.firstWhere((x) => x.dest == s.destId, orElse: () => stays.first);
      shell.openStay(top, burst: center);
    } else {
      shell.openPage(Results(kind: Vertical.values[s.vertical]), burst: center);
    }
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) search.value = 0;
    });
  }

  void openPlace(int i) {
    final box = _cardKeys[i].currentContext?.findRenderObject() as RenderBox?;
    final rect = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final d = destinations[i];
    final top = stays.firstWhere((x) => x.dest == d.id, orElse: () => stays.first);
    Shell.of(context).openStay(top, from: rect, image: d.image);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    return Stage(
      clock: intro,
      child: ColoredBox(
        color: Palette.page,
        child: SingleChildScrollView(
          controller: scroll,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: EdgeInsets.only(bottom: 104 + mq.padding.bottom),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _Hero(top: mq.padding.top + 50, width: w, scroll: scroll),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: mq.padding.top + 6),
                  const _Header(),
                  const SizedBox(height: 22),
                  const _Headline(),
                  const SizedBox(height: 22),
                  _SearchPill(width: w - 40),
                  const SizedBox(height: 14),
                  _Chips(chip: chip, onPick: pick),
                  const SizedBox(height: 14),
                  _Form(rows: rows, open: open, onToggle: toggle, search: search, spin: spin, onGo: go, buttonKey: _searchKey),
                  const SizedBox(height: 22),
                  _Popular(hearts: hearts, keys: _cardKeys, onLike: like, onOpen: openPlace),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.top, required this.width, required this.scroll});
  final double top;
  final double width;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    final w = width * 0.62;
    return Positioned(
      top: top,
      right: 0,
      width: w,
      height: 232,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: Listenable.merge([clock, scroll]),
          builder: (context, _) {
            final t = clock.value;
            final p = span(t, 0.25, 1.3, swift);
            final drift = scroll.hasClients ? scroll.offset.clamp(-200.0, 400.0) * 0.25 : 0.0;
            return Opacity(
              opacity: span(t, 0.25, 0.95),
              child: Transform.translate(
                offset: Offset(24 * (1 - p), drift),
                child: Transform.scale(
                  scale: lerp(1.08, 1, p),
                  alignment: Alignment.centerRight,
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (r) => const LinearGradient(
                      colors: [Color(0x00000000), Color(0x66000000), Color(0xFF000000)],
                      stops: [0, 0.28, 0.55],
                    ).createShader(r),
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (r) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
                        stops: [0, 0.7, 1],
                      ).createShader(r),
                      child: Image.asset('assets/img/santorini.jpg', fit: BoxFit.cover, alignment: const Alignment(0.3, 0)),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            const Reveal(at: 0.05, length: 0.6, offset: Offset(-10, 0), child: Wordmark()),
            const Spacer(),
            Reveal(
              at: 0.15,
              length: 0.6,
              scale: 0.6,
              offset: Offset.zero,
              child: Watch(
                builder: (context, s) => RoundButton(
                  onTap: () => Navigator.of(context).push(RisePage(const NotificationsPage())),
                  child: Stack(clipBehavior: Clip.none, children: [
                    const Glyph(Ph.bell, size: 19),
                    if (s.unread > 0)
                      Positioned(right: 1, top: 0, child: Container(width: 7, height: 7, decoration: BoxDecoration(color: Palette.red, shape: BoxShape.circle, border: Border.all(color: Palette.white, width: 1.2)))),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Reveal(
              at: 0.22,
              length: 0.6,
              scale: 0.6,
              offset: Offset.zero,
              child: Tap(
                onTap: () => Navigator.of(context).push(RisePage(const ProfilePage())),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Palette.white, width: 2),
                    boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 10, offset: Offset(0, 3))],
                    image: const DecorationImage(image: AssetImage('assets/img/avatar.jpg'), fit: BoxFit.cover, alignment: Alignment(0, -0.6)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline();
  @override
  Widget build(BuildContext context) {
    final big = Faces.sans(32.6, weight: 700, height: 1.08, spacing: -1.1);
    final clock = Stage.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            RiseWord('Find', at: 0.3, style: big),
            const SizedBox(width: 8),
            RiseWord('your', at: 0.42, style: big),
          ]),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                RiseWord('perfect', at: 0.55, style: big),
                const SizedBox(width: 8),
                RiseWord('stay', at: 0.68, style: big),
              ]),
              Positioned(
                left: 2,
                bottom: -9,
                width: 170,
                height: 12,
                child: AnimatedBuilder(
                  animation: clock,
                  builder: (context, _) => Brush(
                    points: const [Offset(2, 9), Offset(48, 3), Offset(108, 1), Offset(168, 5)],
                    progress: span(clock.value, 1.0, 1.55, Curves.easeInOutCubic),
                    width: 3.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Reveal(
            at: 0.85,
            length: 0.6,
            child: Text.rich(
              TextSpan(children: [
                const TextSpan(text: 'Discover amazing places\naround the world  '),
                WidgetSpan(alignment: PlaceholderAlignment.middle, child: Icon(PhFill.sparkle, size: 14, color: Palette.gold)),
              ]),
              style: Faces.sans(13.5, color: Palette.sub, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.width});
  final double width;
  static const hint = 'Search destinations...';

  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 51,
        child: AnimatedBuilder(
          animation: clock,
          builder: (context, _) {
            final t = clock.value;
            final grow = span(t, 0.95, 1.6, swift);
            final w = lerp(51, width, grow);
            final type = span(t, 1.3, 2.0, Curves.easeOut);
            final shown = hint.substring(0, (hint.length * type).round());
            return Align(
              alignment: Alignment.centerLeft,
              child: Opacity(
                opacity: span(t, 0.9, 1.1),
                child: Tap(
                  scale: 0.98,
                  onTap: () => Navigator.of(context).push(RisePage(const DestinationSearch())),
                  child: Container(
                    width: w,
                    height: 51,
                    decoration: BoxDecoration(
                      color: Palette.white,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: const Color(0xFFEFEFEB)),
                      boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 18, offset: Offset(0, 6))],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: OverflowBox(
                        alignment: Alignment.centerLeft,
                        minWidth: width,
                        maxWidth: width,
                        child: Row(
                          children: [
                            const SizedBox(width: 16),
                            const Glyph(Ph.magnifyingGlass, size: 20),
                            const SizedBox(width: 12),
                            Expanded(child: Text(shown, style: Faces.sans(13.5, color: Palette.faint), maxLines: 1)),
                            Tap(
                              onTap: () => showFilters(context),
                              child: const Padding(padding: EdgeInsets.all(14), child: Glyph(Ph.slidersHorizontal, size: 19, color: Palette.sub)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.chip, required this.onPick});
  final Animation<double> chip;
  final ValueChanged<int> onPick;

  static const _items = [
    ('Hotels', Ph.bed, 0.0, 89.0),
    ('Flights', Ph.airplaneTilt, 99.0, 75.0),
    ('Car Rentals', Ph.car, 183.0, 94.0),
    ('Attractions', Ph.frameCorners, 287.0, 96.0),
  ];

  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: 383,
        height: 38,
        child: AnimatedBuilder(
          animation: Listenable.merge([clock, chip]),
          builder: (context, _) {
            final t = clock.value;
            final k = chip.value.clamp(0.0, 3.0);
            final i0 = k.floor().clamp(0, 2);
            final f = k - i0;
            final a = _items[i0];
            final b = _items[i0 + 1];
            // Leading edge runs ahead, trailing edge follows: the pill stretches then settles.
            final left = lerp(a.$3, b.$3, Curves.easeInCubic.transform(f));
            final right = lerp(a.$3 + a.$4, b.$3 + b.$4, Curves.easeOutCubic.transform(f));
            final pill = span(t, 1.2, 1.7, swift);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < 4; i++)
                  Positioned(
                    left: _items[i].$3,
                    width: _items[i].$4,
                    top: 0,
                    height: 38,
                    child: Opacity(
                      opacity: span(t, 1.05 + i * 0.07, 1.4 + i * 0.07),
                      child: Transform.translate(
                        offset: Offset(0, 10 * (1 - span(t, 1.05 + i * 0.07, 1.55 + i * 0.07, swift))),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Palette.white,
                            borderRadius: BorderRadius.circular(19),
                            border: Border.all(color: const Color(0xFFEDEDE9)),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: left,
                  width: math.max(0, right - left),
                  top: 0,
                  height: 38,
                  child: Transform.scale(
                    scale: lerp(0.6, 1, overshoot(pill)),
                    child: Opacity(
                      opacity: pill.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Palette.green,
                          borderRadius: BorderRadius.circular(19),
                          boxShadow: const [BoxShadow(color: Color(0x401F8A4C), blurRadius: 10, offset: Offset(0, 4))],
                        ),
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < 4; i++)
                  Positioned(
                    left: _items[i].$3,
                    width: _items[i].$4,
                    top: 0,
                    height: 38,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onPick(i),
                      child: Opacity(
                        opacity: span(t, 1.1 + i * 0.07, 1.45 + i * 0.07),
                        child: Builder(builder: (context) {
                          final on = (1 - (k - i).abs()).clamp(0.0, 1.0) * pill;
                          final c = Color.lerp(Palette.ink, Palette.white, on)!;
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Glyph(_items[i].$2, size: 15, color: c),
                              const SizedBox(width: 6),
                              Text(_items[i].$1, style: Faces.sans(11.5, weight: 500, color: c)),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.rows, required this.open, required this.onToggle, required this.search, required this.spin, required this.onGo, required this.buttonKey});
  final List<AnimationController> rows;
  final Set<int> open;
  final void Function(int) onToggle;
  final AnimationController search;
  final AnimationController spin;
  final VoidCallback onGo;
  final Key buttonKey;

  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    return Watch(builder: (context, s) {
      final v = Vertical.values[s.vertical];
      final labels = [
        switch (v) { Vertical.flights => '${s.fromCity.split(' ').first} → ${s.dest.city}', Vertical.cars => 'Pick-up: ${s.dest.label}', _ => s.dest.label },
        v == Vertical.cars ? '${fmtDay(s.start)} – ${fmtDay(s.end)} · 10:00' : fmtRange(s.start, s.end),
        switch (v) {
          Vertical.flights => '${s.adults + s.children} Traveller${s.adults + s.children == 1 ? '' : 's'}, Economy',
          Vertical.cars => 'Driver aged 30 – 65',
          Vertical.attractions => '${s.adults} Adult${s.adults == 1 ? '' : 's'}${s.children > 0 ? ', ${s.children} Child' : ''}',
          _ => s.guestsLabel,
        },
      ];
      final icons = [
        v == Vertical.flights ? Ph.airplaneTakeoff : Ph.mapPin,
        Ph.calendarDots,
        v == Vertical.cars ? Ph.identificationCard : Ph.users,
      ];
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: AnimatedBuilder(
          animation: clock,
          builder: (context, child) {
            final p = span(clock.value, 1.15, 1.75, swift);
            return Opacity(
              opacity: span(clock.value, 1.15, 1.45),
              child: Transform.translate(offset: Offset(0, 18 * (1 - p)), child: child),
            );
          },
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
            decoration: BoxDecoration(
              color: Palette.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 20, offset: Offset(0, 8))],
            ),
            child: Column(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  Reveal(
                    at: 1.3 + i * 0.09,
                    length: 0.5,
                    offset: const Offset(0, 8),
                    child: _Row(icon: icons[i], label: labels[i], turn: rows[i], up: open.contains(i), onTap: () => onToggle(i)),
                  ),
                  if (i < 2) const Divider(height: 1, thickness: 1, color: Palette.line, indent: 34),
                ],
                const SizedBox(height: 10),
                Reveal(
                  at: 1.55,
                  length: 0.6,
                  offset: const Offset(0, 10),
                  child: _SearchButton(key: buttonKey, label: v.button, search: search, spin: spin, onTap: onGo),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.turn, required this.up, required this.onTap});
  final IconData icon;
  final String label;
  final Animation<double> turn;
  final bool up;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            Glyph(icon, size: 20, color: Palette.ink),
            const SizedBox(width: 14),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, 0.3), end: Offset.zero).animate(a), child: c)),
                child: Align(
                  key: ValueKey(label),
                  alignment: Alignment.centerLeft,
                  child: Text(label, style: Faces.sans(13.5, weight: 500), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: turn,
              builder: (context, _) {
                final e = overshoot(turn.value, damping: 6);
                final from = up ? 0.0 : math.pi;
                final to = up ? math.pi : 0.0;
                return Transform.rotate(angle: lerp(from, to, e), child: const Glyph(Ph.caretDown, size: 16, color: Palette.ink));
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({super.key, required this.label, required this.search, required this.spin, required this.onTap});
  final String label;
  final Animation<double> search;
  final Animation<double> spin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final full = c.maxWidth;
      return AnimatedBuilder(
        animation: Listenable.merge([search, spin]),
        builder: (context, _) {
          final p = search.value;
          final e = Curves.easeInOutCubic.transform(span(p, 0, 0.7));
          final w = lerp(full, 50, e);
          final textOp = 1 - span(p, 0, 0.25);
          final spinOp = span(p, 0.55, 0.8);
          return SizedBox(
            height: 50,
            child: Center(
              child: GestureDetector(
                onTap: onTap,
                child: Container(
                  width: w,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: e > 0.6 ? null : Palette.button,
                    color: e > 0.6 ? Palette.green : null,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [BoxShadow(color: const Color(0x553BAA66).withValues(alpha: 0.33 * (1 - e) + 0.1), blurRadius: 18, offset: const Offset(0, 8))],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (textOp > 0)
                        Opacity(
                          opacity: textOp,
                          child: OverflowBox(
                            maxWidth: full,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              transitionBuilder: (c, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: c)),
                              child: Row(
                                key: ValueKey(label),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(label, style: Faces.sans(14.5, weight: 600, color: Palette.white)),
                                  const SizedBox(width: 6),
                                  const Glyph(PhBold.arrowRight, size: 15, color: Palette.white),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (spinOp > 0)
                        Opacity(opacity: spinOp, child: SizedBox(width: 22, height: 22, child: CustomPaint(painter: Spinner(spin.value)))),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }
}

class _Popular extends StatelessWidget {
  const _Popular({required this.hearts, required this.keys, required this.onLike, required this.onOpen});
  final List<Animation<double>> hearts;
  final List<GlobalKey> keys;
  final ValueChanged<int> onLike;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Reveal(at: 1.6, length: 0.7, offset: const Offset(-12, 0), child: Text('Popular Destinations', style: Faces.sans(16.5, weight: 700))),
              const Spacer(),
              Reveal(
                at: 1.7,
                length: 0.6,
                offset: const Offset(10, 0),
                child: Tap(
                  onTap: () => Navigator.of(context).push(RisePage(const AllDestinations())),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      Text('See all', style: Faces.sans(11.5, weight: 600, color: Palette.green)),
                      const SizedBox(width: 3),
                      const Glyph(PhBold.arrowRight, size: 11, color: Palette.green),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 128,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 6,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) => Reveal(
              at: 1.8 + i * 0.1,
              length: 0.6,
              offset: const Offset(24, 0),
              child: DestCard(key: keys[i], d: destinations[i], heart: hearts[i], onLike: () => onLike(i), onTap: () => onOpen(i)),
            ),
          ),
        ),
      ],
    );
  }
}

class DestCard extends StatelessWidget {
  const DestCard({super.key, required this.d, required this.heart, required this.onLike, required this.onTap, this.width = 122, this.height = 128});
  final Destination d;
  final Animation<double> heart;
  final VoidCallback onLike;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      scale: 0.96,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(d.image, fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x10000000), Color(0xB0000000)], stops: [0, 0.45, 1]),
                ),
              ),
              Positioned(
                left: 10,
                bottom: 9,
                right: 8,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d.city, style: Faces.sans(13, weight: 700, color: Palette.white)),
                  const SizedBox(height: 2),
                  Watch(builder: (context, s) => Text('from ${money(d.from, s.currency)}', style: Faces.sans(10.5, weight: 500, color: const Color(0xE6FFFFFF)))),
                ]),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onLike,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Watch(
                      builder: (context, s) => AnimatedBuilder(
                        animation: heart,
                        builder: (context, _) {
                          final on = s.savedDests.contains(d.id);
                          final pop = heart.value >= 1 ? 1.0 : 0.6 + 0.4 * overshoot(heart.value, damping: 5);
                          return Transform.scale(
                            scale: pop,
                            child: Glyph(on ? PhFill.heart : PhBold.heart, size: 19, color: on ? Palette.red : Palette.white),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
