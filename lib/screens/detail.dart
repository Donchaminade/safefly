import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/parts.dart';
import '../core/store.dart';
import '../shell.dart';
import 'results.dart';

class Feature {
  const Feature(this.icon, this.label);
  final IconData icon;
  final String label;
}

const _amenityIcons = {
  'Free WiFi': Ph.wifiHigh, 'Pool': Ph.swimmingPool, 'Gym': Ph.barbell, 'Parking': Ph.car, 'Spa': Ph.flowerLotus,
  'Restaurant': Ph.forkKnife, 'Bar': Ph.martini, 'Airport shuttle': Ph.van, 'Beach access': Ph.umbrella, 'Kids club': Ph.baby,
  'Room service': Ph.bellSimple, 'Laundry': Ph.tShirt,
};

class DetailModel {
  DetailModel({required this.id, required this.kind, required this.title, required this.location, required this.rating, required this.reviews, required this.verdict, required this.price, required this.unit, required this.images, required this.features, required this.about, this.stay, this.offer, this.cityId});
  final String id;
  final Vertical kind;
  final String title;
  final String location;
  final double rating;
  final int reviews;
  final String verdict;
  final int price;
  final String unit;
  final List<String> images;
  final List<Feature> features;
  final String about;
  final Stay? stay;
  final Offer? offer;
  final String? cityId;

  factory DetailModel.stay(Stay s) => DetailModel(
        id: s.id, kind: Vertical.hotels, title: s.name, location: s.area, rating: s.rating, reviews: s.reviews, verdict: s.verdict,
        price: s.price, unit: 'night', images: s.images, about: s.about, stay: s, cityId: s.dest,
        features: [for (final a in s.amenities) Feature(_amenityIcons[a] ?? Ph.check, a)],
      );

  factory DetailModel.offer(Offer o) => DetailModel(
        id: o.id, kind: o.kind, title: o.title, location: o.subtitle, rating: o.rating, reviews: o.reviews, verdict: o.rating >= 4.7 ? 'Excellent' : 'Very good',
        price: o.price, unit: o.unit, images: [o.image, 'assets/img/g9.jpg', 'assets/img/g5.jpg', 'assets/img/g3.jpg'], about: o.about, offer: o,
        features: [
          for (final f in o.facts)
            Feature(
              switch (f.$1) {
                'Depart' => Ph.airplaneTakeoff, 'Arrive' => Ph.airplaneLanding, 'Duration' => Ph.clock, 'Cabin' => Ph.seat, 'Bag' => Ph.suitcaseRolling,
                'Seat' => Ph.armchair, 'Gearbox' => Ph.gearSix, 'Seats' => Ph.users, 'Fuel' => Ph.gasPump, 'Mileage' => Ph.gauge, 'Pick-up' => Ph.mapPin,
                'Insurance' => Ph.shieldCheck, 'Language' => Ph.translate, 'Ticket' => Ph.ticket, 'Group' => Ph.usersThree, _ => Ph.calendarCheck,
              },
              f.$2,
            ),
        ],
      );
}

class DetailRoute<T> extends PageRoute<T> {
  DetailRoute({required this.model, this.from, this.burst, this.image});
  final DetailModel model;
  final Rect? from;
  final Offset? burst;
  final String? image;

  @override
  bool get opaque => false;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  bool get maintainState => true;
  @override
  Duration get transitionDuration => const Duration(milliseconds: 820);
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 560);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      Material(type: MaterialType.transparency, child: Detail(model: model, open: animation, from: from, burst: burst, image: image));

  @override
  Widget buildTransitions(BuildContext context, Animation<double> a, Animation<double> s, Widget child) => child;
}

class Detail extends StatefulWidget {
  const Detail({super.key, required this.model, required this.open, this.from, this.burst, this.image});
  final DetailModel model;
  final Animation<double> open;
  final Rect? from;
  final Offset? burst;
  final String? image;
  @override
  State<Detail> createState() => DetailState();
}

class DetailState extends State<Detail> with TickerProviderStateMixin {
  static DetailState? current;
  static const length = 2.4;
  late final intro = stageController(this, length);
  late final heart = AnimationController(vsync: this, duration: const Duration(milliseconds: 650), value: 1);
  late final share = AnimationController(vsync: this, duration: const Duration(milliseconds: 500), value: 1);
  late final reserve = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
  late final burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  late final spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  final scroll = ScrollController();
  final pager = PageController();
  int photo = 0;
  int room = 0;
  bool _booked = false;

  DetailModel get m => widget.model;
  int get price => m.stay == null ? m.price : m.stay!.rooms[room].price;

  @override
  void initState() {
    super.initState();
    current = this;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (reducedMotion(context)) {
        intro.value = length;
      } else {
        Future.delayed(Duration(milliseconds: widget.burst != null ? 260 : 120), () {
          if (mounted) intro.forward(from: 0);
        });
      }
    });
    reserve.addStatusListener((s) {
      if (s == AnimationStatus.completed && !_booked) _confirm();
    });
  }

  @override
  void dispose() {
    if (current == this) current = null;
    for (final c in [intro, heart, share, reserve, burst, spin]) {
      c.dispose();
    }
    scroll.dispose();
    pager.dispose();
    super.dispose();
  }

  void pickRoom(int i) => setState(() => room = i);

  void like() {
    Haptic.light();
    AppState.i.toggleStay(m.stay?.id ?? m.id);
    heart.forward(from: 0);
  }

  void book() {
    if (reserve.isAnimating) return;
    Haptic.medium();
    if (reserve.value == 1) {
      Shell.of(context).closeAllAndGo(1);
      return;
    }
    reserve.forward(from: 0);
  }

  void _confirm() {
    _booked = true;
    Haptic.medium();
    burst.forward(from: 0);
    final s = AppState.i;
    final nights = m.kind == Vertical.hotels ? s.nights : (m.kind == Vertical.cars ? s.nights + 1 : (s.adults + s.children).clamp(1, 9));
    s.book(
      kind: m.kind,
      ref: m.id,
      title: m.title,
      subtitle: m.stay != null ? '${m.location} · ${m.stay!.rooms[room].name}' : m.location,
      image: m.images.first,
      total: price * nights,
      e: m.kind == Vertical.attractions ? s.start : null,
      guests: m.kind == Vertical.cars ? '1 Car' : null,
    );
    toast(context, 'Reserved · added to Bookings', action: 'View', onAction: () => Shell.of(context).closeAllAndGo(1));
  }

  Future<void> close() async {
    Haptic.light();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final photoH = math.min(size.height * 0.4, 330.0) + mq.padding.top * 0.4;
    final photoRect = Rect.fromLTWH(0, 0, size.width, photoH);
    return Stage(
      clock: intro,
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.open, scroll]),
        builder: (context, _) {
          final o = widget.open.value.clamp(0.0, 1.0);
          final closing = widget.open.status == AnimationStatus.reverse;
          final e = Curves.easeInOutCubic.transform(o);
          final stretch = scroll.hasClients && scroll.offset < 0 ? -scroll.offset : 0.0;
          final lift = scroll.hasClients && scroll.offset > 0 ? scroll.offset : 0.0;
          final from = widget.from;
          Rect rect = photoRect;
          double radius = 0;
          if (from != null) {
            rect = Rect.lerp(from, photoRect, e)!;
            radius = lerp(16, 0, e);
          } else if (closing) {
            rect = photoRect.translate(0, -photoH * 0.7 * (1 - e));
          }
          final grown = Rect.fromLTRB(rect.left, rect.top - (from == null ? lift * 0.4 : 0), rect.right, rect.bottom + stretch - (from == null ? lift * 0.4 : 0));

          Widget page = Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              Opacity(
                opacity: from == null ? (closing ? e : 1) : span(o, 0, 0.6),
                child: const ColoredBox(color: Palette.page),
              ),
              Positioned.fromRect(
                rect: grown,
                child: _Photo(model: m, image: widget.image, radius: radius, pager: pager, burst: widget.burst != null && !closing, onPage: (i) => setState(() => photo = i)),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: closing ? span(o, 0.4, 1) : (from == null ? 1 : span(o, 0.55, 1)),
                  child: Transform.translate(
                    offset: Offset(0, closing ? size.height * 0.5 * (1 - e) : 0),
                    child: _Body(state: this, photoH: photoH, scroll: scroll),
                  ),
                ),
              ),
              Positioned(
                top: mq.padding.top + 8,
                left: 16,
                right: 16,
                child: Opacity(opacity: closing ? e : 1, child: _PhotoButtons(state: this, count: m.images.length)),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Opacity(opacity: closing ? e : 1, child: _BottomBar(state: this)),
              ),
            ],
          );
          if (widget.burst != null && !closing) {
            page = ClipPath(clipper: Iris(widget.burst!, e), child: page);
          }
          return page;
        },
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.model, this.image, required this.radius, required this.pager, required this.burst, required this.onPage});
  final DetailModel model;
  final String? image;
  final double radius;
  final PageController pager;
  final bool burst;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    final first = image ?? model.images.first;
    return AnimatedBuilder(
      animation: clock,
      builder: (context, child) {
        if (!burst) return child!;
        // Iris path: the photo drops in from above once the circle has filled the frame.
        final p = span(clock.value, 0.0, 0.6, swift);
        return ClipRect(child: Transform.translate(offset: Offset(0, -60 * (1 - p)), child: Opacity(opacity: span(clock.value, 0, 0.25), child: child)));
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: PageView.builder(
          controller: pager,
          physics: const BouncingScrollPhysics(),
          itemCount: model.images.length,
          onPageChanged: (i) {
            Haptic.click();
            onPage(i);
          },
          itemBuilder: (context, i) => Image.asset(i == 0 ? first : model.images[i], fit: BoxFit.cover, gaplessPlayback: true),
        ),
      ),
    );
  }
}

class _PhotoButtons extends StatelessWidget {
  const _PhotoButtons({required this.state, required this.count});
  final DetailState state;
  final int count;

  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([clock, state.heart, state.share]),
      builder: (context, _) {
        final t = clock.value;
        double pop(double at) => overshoot(span(t, at, at + 0.6), damping: 6);
        final h = state.heart.value;
        final liked = AppState.i.savedStays.contains(state.m.stay?.id ?? state.m.id);
        final hp = h >= 1 ? 1.0 : 0.55 + 0.45 * overshoot(h, damping: 5);
        return Row(
          children: [
            Transform.scale(scale: pop(0.35), child: RoundButton(size: 42, onTap: state.close, child: const Glyph(Ph.arrowLeft, size: 20))),
            const Spacer(),
            Transform.scale(
              scale: pop(0.45),
              child: RoundButton(
                size: 42,
                onTap: () {
                  state.share.forward(from: 0);
                  showShare(context, state.m.title);
                },
                child: Transform.translate(offset: Offset(0, -3 * math.sin(state.share.value * math.pi)), child: const Glyph(Ph.export, size: 19)),
              ),
            ),
            const SizedBox(width: 10),
            Transform.scale(
              scale: pop(0.55),
              child: RoundButton(
                size: 42,
                onTap: state.like,
                child: Transform.scale(scale: hp, child: Glyph(liked ? PhFill.heart : PhBold.heart, size: 20, color: liked ? Palette.red : Palette.ink)),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.photoH, required this.scroll});
  final DetailState state;
  final double photoH;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    final m = state.m;
    final mq = MediaQuery.of(context);
    return AnimatedBuilder(
      animation: clock,
      builder: (context, _) {
        final t = clock.value;
        final sheet = span(t, 0.2, 0.9, silk);
        final title = Faces.sans(25.7, weight: 700, spacing: -0.7);
        final titleW = (TextPainter(text: TextSpan(text: m.title, style: title), textDirection: TextDirection.ltr, maxLines: 1)..layout()).width;
        final typed = span(t, 0.45, 1.15, Curves.easeOut);
        final seal = overshoot(span(t, 0.95, 1.5), damping: 6);
        final rating = span(t, 0.75, 1.8);
        final bars = span(t, 1.0, 1.7, swift);
        final price = span(t, 0.85, 1.75);
        final best = span(t, 1.05, 1.75, swift);
        final check = span(t, 1.45, 1.95, swift);
        final room = span(t, 1.5, 2.2, swift);
        final cur = AppState.i.currency;
        return SingleChildScrollView(
          controller: scroll,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: EdgeInsets.only(top: photoH - 24, bottom: 110 + mq.padding.bottom),
          child: Transform.translate(
            offset: Offset(0, (1 - sheet) * (mq.size.height - photoH + 24)),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  right: 16,
                  top: -36,
                  child: Opacity(
                    opacity: span(t, 0.6, 1.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(color: const Color(0x8C1A1A1A), borderRadius: BorderRadius.circular(9)),
                      child: Row(children: [
                        const Glyph(PhFill.images, size: 12, color: Palette.white),
                        const SizedBox(width: 5),
                        Text('${state.photo + 1}/${m.images.length}', style: Faces.sans(10.5, weight: 600, color: Palette.white)),
                      ]),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(minHeight: mq.size.height - photoH + 24),
                  decoration: const BoxDecoration(color: Palette.page, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: const Color(0xFFD6D6D2), borderRadius: BorderRadius.circular(2)))),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Flexible(
                            child: ShaderMask(
                              blendMode: BlendMode.dstIn,
                              shaderCallback: (r) => LinearGradient(
                                colors: const [Color(0xFF000000), Color(0x00000000)],
                                stops: [(((titleW + 18) * typed - 18) / r.width).clamp(0.0, 1.0), (((titleW + 18) * typed) / r.width).clamp(0.0001, 1.0)],
                              ).createShader(r),
                              child: Text(m.title, style: title, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                          if (m.kind == Vertical.hotels) ...[
                            const SizedBox(width: 6),
                            Transform.scale(scale: seal, child: const Glyph(PhFill.sealCheck, size: 21, color: Palette.blue)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Opacity(
                        opacity: span(t, 0.6, 1.0),
                        child: Row(children: [
                          Glyph(m.kind == Vertical.flights ? Ph.airplaneTilt : Ph.mapPin, size: 14, color: Palette.sub),
                          const SizedBox(width: 5),
                          Expanded(child: Text(m.location, style: Faces.sans(12.5, color: Palette.sub), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ]),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Opacity(opacity: rating > 0 ? 1 : 0, child: const Glyph(PhFill.star, size: 17, color: Palette.green)),
                          const SizedBox(width: 5),
                          Roll(m.rating.toStringAsFixed(1), progress: rating, style: Faces.sans(13.5, weight: 700)),
                          const SizedBox(width: 5),
                          Opacity(opacity: rating > 0 ? 1 : 0, child: Text('(', style: Faces.sans(13, color: Palette.sub))),
                          Roll(thousands(m.reviews), progress: rating, style: Faces.sans(13, color: Palette.sub)),
                          Opacity(opacity: span(t, 1.2, 1.6), child: Text(' reviews)', style: Faces.sans(13, color: Palette.sub))),
                          const Spacer(),
                          Tap(
                            onTap: () => showReviews(context, m),
                            child: Opacity(
                              opacity: bars,
                              child: Transform.translate(
                                offset: Offset(14 * (1 - bars), 0),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                  decoration: BoxDecoration(color: Palette.mint, borderRadius: BorderRadius.circular(10)),
                                  child: Row(children: [
                                    _Bars(p: bars),
                                    const SizedBox(width: 6),
                                    Text(m.verdict, style: Faces.sans(11.5, weight: 600)),
                                  ]),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Roll(money(state.price, cur), progress: price, style: Faces.sans(31, weight: 700, spacing: -1)),
                                    const SizedBox(width: 5),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Opacity(opacity: span(t, 1.3, 1.7), child: Text('/ ${m.unit}', style: Faces.sans(13, color: Palette.sub))),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Opacity(
                                  opacity: check,
                                  child: Transform.translate(
                                    offset: Offset(-10 * (1 - check), 0),
                                    child: Text('+ Free cancellation', style: Faces.sans(12.5, weight: 600, color: Palette.green)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Opacity(
                            opacity: best,
                            child: Transform.scale(
                              scale: lerp(0.85, 1, best),
                              child: Container(
                                width: 128,
                                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                                decoration: BoxDecoration(color: Palette.mint, borderRadius: BorderRadius.circular(14)),
                                child: Row(children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: const BoxDecoration(color: Palette.white, shape: BoxShape.circle),
                                    alignment: Alignment.center,
                                    child: Transform.scale(scale: overshoot(span(t, 1.35, 1.9), damping: 6), child: const Glyph(PhFill.shieldCheck, size: 18, color: Palette.green)),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text('Best Price\nGuaranteed', style: Faces.sans(10.5, weight: 600, color: Palette.greenDeep, height: 1.25))),
                                ]),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _Features(state: state, t: t),
                      const SizedBox(height: 16),
                      if (m.stay != null)
                        Opacity(
                          opacity: room,
                          child: Transform.translate(offset: Offset(0, 20 * (1 - room)), child: _RoomCard(state: state)),
                        ),
                      const SizedBox(height: 18),
                      Opacity(
                        opacity: span(t, 1.8, 2.3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('About', style: Faces.sans(16, weight: 700)),
                            const SizedBox(height: 6),
                            Text(m.about, style: Faces.sans(13, color: Palette.sub, height: 1.5)),
                            if (m.cityId != null) ...[
                              const SizedBox(height: 14),
                              Tap(
                                onTap: () {
                                  AppState.i.setDest(m.cityId!);
                                  Navigator.of(context).push(RisePage(const Results(kind: Vertical.hotels)));
                                },
                                child: Panel(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                                  radius: 14,
                                  child: Row(children: [
                                    const Glyph(Ph.buildings, size: 19, color: Palette.green),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text('More stays in ${destById(m.cityId!).city} (${stays.where((s) => s.dest == m.cityId).length})', style: Faces.sans(13, weight: 600))),
                                    const Glyph(Ph.caretRight, size: 15),
                                  ]),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.p});
  final double p;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 14,
        height: 12,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 3; i++)
              Container(width: 3.4, height: 12 * (0.45 + 0.27 * i) * span(p, i * 0.15, 0.6 + i * 0.15, swift), decoration: BoxDecoration(color: Palette.green, borderRadius: BorderRadius.circular(1))),
          ],
        ),
      );
}

class _Features extends StatelessWidget {
  const _Features({required this.state, required this.t});
  final DetailState state;
  final double t;
  @override
  Widget build(BuildContext context) {
    final f = state.m.features;
    final hotel = state.m.kind == Vertical.hotels;
    final shown = hotel ? [...f.take(4), const Feature(Ph.dotsThree, 'More')] : f.take(5).toList();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < shown.length; i++)
          Builder(builder: (context) {
            final p = span(t, 1.2 + i * 0.07, 1.7 + i * 0.07, swift);
            return Opacity(
              opacity: p,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - p)),
                child: Tap(
                  onTap: () => showFeatures(context, state.m),
                  child: SizedBox(
                    width: 58,
                    child: Column(children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: const Color(0xFFEAEAE6), shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE2E2DD))),
                        alignment: Alignment.center,
                        child: Glyph(shown[i].icon, size: 18),
                      ),
                      const SizedBox(height: 6),
                      Text(shown[i].label, style: Faces.sans(10.5, color: Palette.sub), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                    ]),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.state});
  final DetailState state;
  @override
  Widget build(BuildContext context) {
    final r = state.m.stay!.rooms[state.room];
    return Tap(
      scale: 0.98,
      onTap: () => showRooms(context, state),
      child: Panel(
        padding: const EdgeInsets.all(8),
        radius: 16,
        child: Row(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(11), child: Image.asset(r.image, width: 128, height: 84, fit: BoxFit.cover)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name, style: Faces.sans(14.5, weight: 600)),
                  const SizedBox(height: 7),
                  Row(children: [
                    const Glyph(Ph.users, size: 13, color: Palette.sub),
                    const SizedBox(width: 5),
                    Flexible(child: Text('${r.guests} Adults • ${r.beds}', style: Faces.sans(11, color: Palette.sub), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Glyph(Ph.checkCircle, size: 13, color: Palette.green),
                    const SizedBox(width: 5),
                    Text('Free cancellation', style: Faces.sans(11, weight: 500, color: Palette.green)),
                  ]),
                ],
              ),
            ),
            const Glyph(Ph.caretRight, size: 16),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.state});
  final DetailState state;
  @override
  Widget build(BuildContext context) {
    final clock = Stage.of(context);
    final bottom = MediaQuery.of(context).padding.bottom;
    return AnimatedBuilder(
      animation: Listenable.merge([clock, state.reserve, state.burst, state.spin]),
      builder: (context, _) {
        final t = clock.value;
        final up = span(t, 1.3, 1.9, swift);
        final r = state.reserve.value;
        final done = r >= 0.86;
        final squish = r < 0.12 ? 1 - 0.05 * math.sin(r / 0.12 * math.pi) : 1.0;
        final line = span(r, 0.1, 0.84, Curves.easeInOut);
        final cur = AppState.i.currency;
        return Transform.translate(
          offset: Offset(0, 110 * (1 - up)),
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 14, 16, 14 + bottom),
            decoration: const BoxDecoration(
              color: Palette.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Color(0x12000000), blurRadius: 20, offset: Offset(0, -6))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(money(state.price, cur), style: Faces.sans(18, weight: 700)),
                        const SizedBox(width: 4),
                        Padding(padding: const EdgeInsets.only(bottom: 2), child: Text('/ ${state.m.unit}', style: Faces.sans(11.5, color: Palette.sub))),
                      ]),
                      const SizedBox(height: 2),
                      Text('+ Free cancellation', style: Faces.sans(11, weight: 500, color: Palette.green)),
                    ],
                  ),
                ),
                SizedBox(
                  width: 168,
                  height: 50,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: state.book,
                          child: Transform.scale(
                            scale: squish,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: done || r > 0 ? null : Palette.button,
                                color: done ? Palette.greenDeep : (r > 0 ? Palette.green : null),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: const [BoxShadow(color: Color(0x553BAA66), blurRadius: 18, offset: Offset(0, 8))],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(25),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 260),
                                      transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, 0.5), end: Offset.zero).animate(a), child: c)),
                                      child: done
                                          ? Row(key: const ValueKey('done'), mainAxisSize: MainAxisSize.min, children: [
                                              Transform.scale(scale: overshoot(span(r, 0.86, 1), damping: 5), child: const Glyph(PhBold.check, size: 16, color: Palette.white)),
                                              const SizedBox(width: 7),
                                              Text('Reserved', style: Faces.sans(14.5, weight: 600, color: Palette.white)),
                                            ])
                                          : r > 0
                                              ? Text('Reserving', key: const ValueKey('ing'), style: Faces.sans(14.5, weight: 600, color: Palette.white))
                                              : Row(key: const ValueKey('now'), mainAxisSize: MainAxisSize.min, children: [
                                                  Text('Reserve Now', style: Faces.sans(14.5, weight: 600, color: Palette.white)),
                                                  const SizedBox(width: 7),
                                                  const Glyph(PhBold.arrowRight, size: 15, color: Palette.white),
                                                ]),
                                    ),
                                    if (r > 0 && !done)
                                      Positioned(
                                        left: 0,
                                        bottom: 0,
                                        child: Container(width: 168 * line, height: 3, decoration: BoxDecoration(color: Palette.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(2))),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 84,
                        top: 25,
                        child: IgnorePointer(child: CustomPaint(size: Size.zero, painter: Confetti(state.burst.value))),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ───────── sheets ─────────

Future<T?> sheet<T>(BuildContext context, {required String title, required Widget child}) => showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x55000000),
      builder: (context) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.86),
        decoration: const BoxDecoration(color: Palette.page, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
        padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + MediaQuery.of(context).padding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: const Color(0xFFD6D6D2), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 14),
            Text(title, style: Faces.sans(19, weight: 700)),
            const SizedBox(height: 14),
            Flexible(child: child),
          ],
        ),
      ),
    );

void showShare(BuildContext context, String title) {
  final items = [(Ph.link, 'Copy link'), (Ph.whatsappLogo, 'WhatsApp'), (Ph.envelopeSimple, 'Mail'), (Ph.chatCircle, 'Messages'), (Ph.xLogo, 'X')];
  sheet(context,
      title: 'Share',
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('safefly.com/stay/${title.toLowerCase().replaceAll(' ', '-')}', style: Faces.sans(12.5, color: Palette.sub)),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (final it in items)
            Tap(
              onTap: () {
                Navigator.of(context).pop();
                toast(context, it.$2 == 'Copy link' ? 'Link copied' : 'Shared via ${it.$2} (demo)');
              },
              child: Column(children: [
                Container(width: 52, height: 52, decoration: const BoxDecoration(color: Palette.white, shape: BoxShape.circle), alignment: Alignment.center, child: Glyph(it.$1, size: 22)),
                const SizedBox(height: 6),
                Text(it.$2, style: Faces.sans(11, color: Palette.sub)),
              ]),
            ),
        ]),
      ]));
}

void showFeatures(BuildContext context, DetailModel m) {
  sheet(context,
      title: m.kind == Vertical.hotels ? 'All amenities' : 'Details',
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.25,
        children: [
          for (final f in m.features)
            Panel(
              padding: const EdgeInsets.all(8),
              radius: 14,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Glyph(f.icon, size: 22, color: Palette.green),
                const SizedBox(height: 6),
                Text(f.label, style: Faces.sans(11, weight: 500), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
              ]),
            ),
        ],
      ));
}

void showRooms(BuildContext context, DetailState state) {
  final rooms = state.m.stay!.rooms;
  sheet(context,
      title: 'Choose your room',
      child: ListView(shrinkWrap: true, children: [
        for (var i = 0; i < rooms.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Tap(
              onTap: () {
                state.pickRoom(i);
                Navigator.of(context).pop();
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Palette.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: i == state.room ? Palette.green : Colors.transparent, width: 1.6)),
                child: Row(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(11), child: Image.asset(rooms[i].image, width: 96, height: 72, fit: BoxFit.cover)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(rooms[i].name, style: Faces.sans(14, weight: 600)),
                      const SizedBox(height: 4),
                      Text('${rooms[i].guests} guests · ${rooms[i].beds} · ${rooms[i].size} m²', style: Faces.sans(11, color: Palette.sub)),
                      const SizedBox(height: 4),
                      Text('${money(rooms[i].price, AppState.i.currency)} / night', style: Faces.sans(13, weight: 700, color: Palette.green)),
                    ]),
                  ),
                  Glyph(i == state.room ? PhFill.checkCircle : Ph.circle, size: 22, color: i == state.room ? Palette.green : Palette.faint),
                  const SizedBox(width: 6),
                ]),
              ),
            ),
          ),
      ]));
}

void showReviews(BuildContext context, DetailModel m) {
  const reviews = [
    ('Amina K.', 'Lomé', 5, 'Stunning place, the staff remembered our names from day one.'),
    ('Lucas M.', 'Lyon', 5, 'The pool at sunset is even better than the photos.'),
    ('Kofi A.', 'Accra', 4, 'Great room and breakfast. Check-in took a little while.'),
  ];
  sheet(context,
      title: '${m.rating.toStringAsFixed(1)} · ${thousands(m.reviews)} reviews',
      child: ListView(shrinkWrap: true, children: [
        for (final r in reviews)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Panel(
              radius: 16,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  CircleAvatar(radius: 15, backgroundColor: Palette.mint, child: Text(r.$1[0], style: Faces.sans(13, weight: 700, color: Palette.green))),
                  const SizedBox(width: 10),
                  Expanded(child: Text('${r.$1} · ${r.$2}', style: Faces.sans(13, weight: 600))),
                  for (var i = 0; i < 5; i++) Glyph(i < r.$3 ? PhFill.star : Ph.star, size: 13, color: Palette.green),
                ]),
                const SizedBox(height: 8),
                Text(r.$4, style: Faces.sans(12.5, color: Palette.sub, height: 1.45)),
              ]),
            ),
          ),
      ]));
}
