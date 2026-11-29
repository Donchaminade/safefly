import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/parts.dart';
import '../core/store.dart';
import '../shell.dart';
import 'pickers.dart';

class Results extends StatelessWidget {
  const Results({super.key, required this.kind});
  final Vertical kind;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.page,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: Listenable.merge([AppState.i, Filters.maxPrice, Filters.minRating, Filters.sort]),
          builder: (context, _) {
            final s = AppState.i;
            final items = _items(s);
            return Column(
              children: [
                TopBar(
                  title: switch (kind) { Vertical.hotels => 'Stays in ${s.dest.city}', Vertical.flights => 'Flights to ${s.dest.city}', Vertical.cars => 'Cars in ${s.dest.city}', _ => 'Things to do' },
                  trailing: RoundButton(onTap: () => showFilters(context), child: const Glyph(Ph.slidersHorizontal, size: 18)),
                ),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _Pill(icon: Ph.mapPin, label: s.dest.city, onTap: () => Navigator.of(context).push(RisePage(const DestinationSearch()))),
                      _Pill(icon: Ph.calendarDots, label: '${months[s.start.month - 1]} ${s.start.day} – ${s.end.day}', onTap: () => showDates(context)),
                      _Pill(icon: Ph.users, label: kind == Vertical.flights ? '${s.adults + s.children} Travellers' : s.guestsLabel, onTap: () => showGuests(context, flights: kind == Vertical.flights, cars: kind == Vertical.cars)),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
                  child: Row(children: [
                    Text('${items.length} result${items.length == 1 ? '' : 's'}', style: Faces.sans(12.5, weight: 600, color: Palette.sub)),
                    const Spacer(),
                    Text(Filters.sort.value, style: Faces.sans(12.5, weight: 600, color: Palette.green)),
                  ]),
                ),
                Expanded(
                  child: items.isEmpty
                      ? Center(child: Text('No results with these filters', style: Faces.sans(14, color: Palette.sub)))
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(20, 8, 20, 30 + MediaQuery.of(context).padding.bottom),
                          itemCount: items.length,
                          itemBuilder: (context, i) => _Rise(i: i, child: items[i]),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _items(AppState s) {
    final max = Filters.maxPrice.value;
    final minR = Filters.minRating.value;
    if (kind == Vertical.hotels) {
      var list = stays.where((x) => x.dest == s.destId).toList();
      if (list.isEmpty) list = stays.take(4).toList();
      list = list.where((x) => x.price <= max && x.rating >= minR).toList();
      if (Filters.sort.value == 'Lowest price') list.sort((a, b) => a.price.compareTo(b.price));
      if (Filters.sort.value == 'Top rated') list.sort((a, b) => b.rating.compareTo(a.rating));
      return [for (final x in list) ResultCard(id: x.id, image: x.cover, title: x.name, sub: x.area, rating: x.rating, reviews: x.reviews, price: x.price, unit: 'night', onOpen: (ctx, r) => Shell.of(ctx).openStay(x, from: r))];
    }
    var offers = switch (kind) { Vertical.flights => flightsFor(s.fromCity.split(' ').first, s.destId), Vertical.cars => carsIn(s.destId), _ => attractionsIn(s.destId) };
    offers = offers.where((o) => o.price <= max * (kind == Vertical.flights ? 3 : 1) && o.rating >= minR).toList();
    if (Filters.sort.value == 'Lowest price') offers.sort((a, b) => a.price.compareTo(b.price));
    if (Filters.sort.value == 'Top rated') offers.sort((a, b) => b.rating.compareTo(a.rating));
    return [for (final o in offers) ResultCard(id: o.id, image: o.image, title: o.title, sub: o.subtitle, rating: o.rating, reviews: o.reviews, price: o.price, unit: o.unit, onOpen: (ctx, r) => Shell.of(ctx).openOffer(o, from: r))];
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Tap(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            decoration: BoxDecoration(color: Palette.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFEDEDE9))),
            child: Row(children: [Glyph(icon, size: 15, color: Palette.green), const SizedBox(width: 6), Text(label, style: Faces.sans(12, weight: 600))]),
          ),
        ),
      );
}

class _Rise extends StatelessWidget {
  const _Rise({required this.i, required this.child});
  final int i;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 520 + i * 90),
        curve: swift,
        builder: (c, v, ch) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, 30 * (1 - v)), child: ch)),
        child: child,
      );
}

/// Same visual language as the Popular cards: big photo, heart, white text panel.
class ResultCard extends StatefulWidget {
  const ResultCard({super.key, required this.id, required this.image, required this.title, required this.sub, required this.rating, required this.reviews, required this.price, required this.unit, required this.onOpen});
  final String id;
  final String image;
  final String title;
  final String sub;
  final double rating;
  final int reviews;
  final int price;
  final String unit;
  final void Function(BuildContext, Rect?) onOpen;
  @override
  State<ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<ResultCard> with SingleTickerProviderStateMixin {
  final _img = GlobalKey();
  late final heart = AnimationController(vsync: this, duration: const Duration(milliseconds: 650), value: 1);

  @override
  void dispose() {
    heart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Tap(
        scale: 0.98,
        onTap: () {
          final box = _img.currentContext?.findRenderObject() as RenderBox?;
          widget.onOpen(context, box == null ? null : box.localToGlobal(Offset.zero) & box.size);
        },
        child: Panel(
          padding: const EdgeInsets.all(8),
          radius: 20,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              height: 168,
              child: Stack(fit: StackFit.expand, children: [
                ClipRRect(key: _img, borderRadius: BorderRadius.circular(15), child: Image.asset(widget.image, fit: BoxFit.cover)),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Watch(
                    builder: (context, s) {
                      final on = s.savedStays.contains(widget.id);
                      return RoundButton(
                        size: 36,
                        onTap: () {
                          Haptic.light();
                          s.toggleStay(widget.id);
                          heart.forward(from: 0);
                        },
                        child: AnimatedBuilder(
                          animation: heart,
                          builder: (c, _) => Transform.scale(
                            scale: heart.value >= 1 ? 1 : 0.6 + 0.4 * overshoot(heart.value, damping: 5),
                            child: Glyph(on ? PhFill.heart : PhBold.heart, size: 17, color: on ? Palette.red : Palette.ink),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.title, style: Faces.sans(15, weight: 700), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(widget.sub, style: Faces.sans(11.5, color: Palette.sub), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Glyph(PhFill.star, size: 13, color: Palette.green),
                      const SizedBox(width: 4),
                      Text('${widget.rating.toStringAsFixed(1)} (${thousands(widget.reviews)})', style: Faces.sans(11.5, weight: 600)),
                    ]),
                  ]),
                ),
                Watch(
                  builder: (c, s) => Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(money(widget.price, s.currency), style: Faces.sans(18, weight: 700)),
                    Text('/ ${widget.unit}', style: Faces.sans(11, color: Palette.sub)),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
