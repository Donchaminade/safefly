import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/parts.dart';
import '../core/store.dart';
import '../shell.dart';
import 'home.dart' show DestCard;
import 'secondary.dart';

Offer? offerById(String id) {
  for (final d in destinations) {
    for (final o in [...flightsFor('Lomé', d.id), ...carsIn(d.id), ...attractionsIn(d.id)]) {
      if (o.id == id) return o;
    }
  }
  return null;
}

void openBookingRef(BuildContext context, Booking b) {
  if (b.kind == Vertical.hotels) {
    Shell.of(context).openStay(stayById(b.ref));
  } else {
    final o = offerById(b.ref);
    if (o != null) Shell.of(context).openOffer(o);
  }
}

class _Fade extends StatelessWidget {
  const _Fade({required this.i, required this.child});
  final int i;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 480 + i * 70),
        curve: swift,
        builder: (c, v, ch) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, 22 * (1 - v)), child: ch)),
        child: child,
      );
}

// ───────── Bookings ─────────
class BookingsTab extends StatefulWidget {
  const BookingsTab({super.key});
  @override
  State<BookingsTab> createState() => _BookingsTabState();
}

class _BookingsTabState extends State<BookingsTab> {
  int seg = 0;
  @override
  Widget build(BuildContext context) {
    return Watch(builder: (context, s) {
      final up = s.bookings.where((b) => !b.past && !b.cancelled).toList();
      final past = s.bookings.where((b) => b.past || b.cancelled).toList();
      final list = seg == 0 ? up : past;
      return TabScaffold(
        title: 'Bookings',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _Segment(labels: ['Upcoming (${up.length})', 'Past (${past.length})'], index: seg, onTap: (i) => setState(() => seg = i)),
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            _Empty(icon: Ph.calendarBlank, title: seg == 0 ? 'No upcoming trips' : 'Nothing here yet', body: seg == 0 ? 'Reserve a stay and it will appear here.' : 'Past and cancelled bookings show up here.', cta: seg == 0 ? 'Find a stay' : null, onCta: () => Shell.of(context).pick(0)),
          for (var i = 0; i < list.length; i++)
            Padding(
              key: ValueKey('${list[i].id}-$seg'),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: _Fade(i: i, child: BookingCard(b: list[i])),
            ),
        ],
      );
    });
  }
}

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.b});
  final Booking b;
  @override
  Widget build(BuildContext context) {
    final status = b.cancelled ? ('Cancelled', Palette.red) : b.past ? ('Completed', Palette.sub) : ('Confirmed', Palette.green);
    return Tap(
      scale: 0.98,
      onTap: () => Navigator.of(context).push(RisePage(BookingPage(b: b))),
      child: Panel(
        padding: const EdgeInsets.all(8),
        radius: 18,
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(13), child: Image.asset(b.image, width: 92, height: 92, fit: BoxFit.cover)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: status.$2.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(status.$1, style: Faces.sans(10.5, weight: 700, color: status.$2)),
                ),
                const Spacer(),
                Text(b.id, style: Faces.sans(10.5, color: Palette.faint)),
              ]),
              const SizedBox(height: 6),
              Text(b.title, style: Faces.sans(14.5, weight: 700), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(b.kind == Vertical.attractions ? fmtDay(b.start) : fmtRange(b.start, b.end), style: Faces.sans(11.5, color: Palette.sub), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(money(b.total, AppState.i.currency), style: Faces.sans(13.5, weight: 700, color: Palette.green)),
            ]),
          ),
          const Glyph(Ph.caretRight, size: 16),
          const SizedBox(width: 4),
        ]),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.labels, required this.index, required this.onTap});
  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => Container(
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: Palette.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFEDEDE9))),
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth / labels.length;
          return Stack(children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 420),
              curve: swift,
              left: w * index,
              width: w,
              top: 0,
              bottom: 0,
              child: Container(decoration: BoxDecoration(color: Palette.green, borderRadius: BorderRadius.circular(18))),
            ),
            Row(children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      Haptic.click();
                      onTap(i);
                    },
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 260),
                        style: Faces.sans(12.5, weight: 600, color: i == index ? Palette.white : Palette.ink),
                        child: Text(labels[i]),
                      ),
                    ),
                  ),
                ),
            ]),
          ]);
        }),
      );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.title, required this.body, this.cta, this.onCta});
  final IconData icon;
  final String title;
  final String body;
  final String? cta;
  final VoidCallback? onCta;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(40, 50, 40, 20),
        child: Column(children: [
          Container(width: 72, height: 72, decoration: const BoxDecoration(color: Palette.mint, shape: BoxShape.circle), alignment: Alignment.center, child: Glyph(icon, size: 30, color: Palette.green)),
          const SizedBox(height: 16),
          Text(title, style: Faces.sans(17, weight: 700)),
          const SizedBox(height: 6),
          Text(body, style: Faces.sans(13, color: Palette.sub, height: 1.4), textAlign: TextAlign.center),
          if (cta != null) ...[
            const SizedBox(height: 18),
            GreenPill(width: 180, height: 46, onTap: onCta, child: Text(cta!, style: Faces.sans(14, weight: 600, color: Palette.white))),
          ],
        ]),
      );
}

// ───────── Trips (center briefcase) ─────────
class TripsTab extends StatelessWidget {
  const TripsTab({super.key});
  @override
  Widget build(BuildContext context) {
    return Watch(builder: (context, s) {
      final next = s.bookings.where((b) => !b.past && !b.cancelled).toList()..sort((a, b) => a.start.compareTo(b.start));
      final trip = next.isEmpty ? null : next.first;
      final packed = s.packing.values.where((v) => v).length;
      return TabScaffold(
        title: 'My Trip',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: trip == null
                ? Panel(
                    radius: 22,
                    child: Row(children: [
                      Container(width: 52, height: 52, decoration: const BoxDecoration(color: Palette.mint, shape: BoxShape.circle), alignment: Alignment.center, child: const Glyph(PhFill.briefcase, color: Palette.green, size: 24)),
                      const SizedBox(width: 14),
                      Expanded(child: Text('No trip planned yet. Reserve a stay to build your itinerary.', style: Faces.sans(13, color: Palette.sub, height: 1.4))),
                    ]),
                  )
                : Tap(
                    scale: 0.98,
                    onTap: () => Navigator.of(context).push(RisePage(BookingPage(b: trip))),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: SizedBox(
                        height: 190,
                        child: Stack(fit: StackFit.expand, children: [
                          Image.asset(trip.image, fit: BoxFit.cover),
                          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x10000000), Color(0xC0000000)]))),
                          Positioned(
                            left: 16,
                            top: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: Palette.white, borderRadius: BorderRadius.circular(10)),
                              child: Text('In ${trip.start.difference(today).inDays} days', style: Faces.sans(11.5, weight: 700, color: Palette.green)),
                            ),
                          ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 14,
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(trip.title, style: Faces.sans(20, weight: 700, color: Palette.white)),
                              const SizedBox(height: 4),
                              Text('${fmtRange(trip.start, trip.end)} · ${trip.guests}', style: Faces.sans(12, color: const Color(0xE6FFFFFF))),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 18),
          if (trip != null) ...[
            _Section('Itinerary'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Panel(
                radius: 20,
                child: Column(children: [
                  _Step(icon: Ph.airplaneTakeoff, title: 'Flight from ${s.fromCity}', sub: '${fmtDay(trip.start)} · 07:40', done: false),
                  _Step(icon: Ph.car, title: 'Airport transfer', sub: 'Driver waits at arrivals', done: false),
                  _Step(icon: Ph.bed, title: 'Check in · ${trip.title}', sub: '${fmtDay(trip.start)} · from 15:00', done: false),
                  _Step(icon: Ph.doorOpen, title: 'Check out', sub: '${fmtDay(trip.end)} · before 12:00', done: false, last: true),
                ]),
              ),
            ),
            const SizedBox(height: 18),
          ],
          _Section('Packing list · $packed/${s.packing.length}'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Panel(
              padding: const EdgeInsets.symmetric(vertical: 6),
              radius: 20,
              child: Column(children: [
                for (final k in s.packing.keys)
                  InkWell(
                    onTap: () {
                      Haptic.click();
                      s.packing[k] = !(s.packing[k] ?? false);
                      s.save();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                      child: Row(children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          curve: swift,
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(color: s.packing[k]! ? Palette.green : Palette.white, borderRadius: BorderRadius.circular(7), border: Border.all(color: s.packing[k]! ? Palette.green : const Color(0xFFD4D6DA), width: 1.5)),
                          child: s.packing[k]! ? const Glyph(PhBold.check, size: 13, color: Palette.white) : null,
                        ),
                        const SizedBox(width: 12),
                        Text(k, style: Faces.sans(13.5, weight: 500, color: s.packing[k]! ? Palette.sub : Palette.ink).copyWith(decoration: s.packing[k]! ? TextDecoration.lineThrough : null)),
                      ]),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 18),
          _Section('Travel tools'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              _Tool(icon: Ph.cloudSun, label: 'Weather', value: '29° Sunny', onTap: () => toast(context, 'Dubai: 29° and sunny all weekend')),
              const SizedBox(width: 10),
              _Tool(icon: Ph.currencyDollar, label: 'Currency', value: s.currency, onTap: () => Navigator.of(context).push(RisePage(const CurrencyPage()))),
              const SizedBox(width: 10),
              _Tool(icon: Ph.ticket, label: 'Documents', value: '${s.bookings.where((b) => !b.cancelled).length} files', onTap: () => Shell.of(context).pick(1)),
            ]),
          ),
        ],
      );
    });
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 10), child: Text(text, style: Faces.sans(16, weight: 700)));
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.title, required this.sub, required this.done, this.last = false});
  final IconData icon;
  final String title;
  final String sub;
  final bool done;
  final bool last;
  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Column(children: [
            Container(width: 34, height: 34, decoration: const BoxDecoration(color: Palette.mint, shape: BoxShape.circle), alignment: Alignment.center, child: Glyph(icon, size: 16, color: Palette.green)),
            if (!last) Expanded(child: Container(width: 2, color: Palette.mint)),
          ]),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 6, bottom: last ? 0 : 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Faces.sans(13.5, weight: 600), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(sub, style: Faces.sans(11.5, color: Palette.sub)),
              ]),
            ),
          ),
        ]),
      );
}

class _Tool extends StatelessWidget {
  const _Tool({required this.icon, required this.label, required this.value, required this.onTap});
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Tap(
          onTap: onTap,
          child: Panel(
            padding: const EdgeInsets.all(12),
            radius: 18,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Glyph(icon, size: 22, color: Palette.green),
              const SizedBox(height: 10),
              Text(label, style: Faces.sans(11, color: Palette.sub)),
              Text(value, style: Faces.sans(13, weight: 700), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ),
      );
}

// ───────── Saved ─────────
class SavedTab extends StatefulWidget {
  const SavedTab({super.key});
  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> with TickerProviderStateMixin {
  late final hearts = List.generate(destinations.length, (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 600), value: 1));
  @override
  void dispose() {
    for (final h in hearts) {
      h.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Watch(builder: (context, s) {
      final items = s.savedStays.toList();
      final dests = [for (var i = 0; i < destinations.length; i++) if (s.savedDests.contains(destinations[i].id)) i];
      return TabScaffold(
        title: 'Saved',
        children: [
          if (items.isEmpty && dests.isEmpty)
            const _Empty(icon: Ph.heart, title: 'Nothing saved yet', body: 'Tap the heart on a stay or a destination to keep it here.'),
          if (dests.isNotEmpty) ...[
            _Section('Destinations'),
            SizedBox(
              height: 128,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final i in dests)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: DestCard(
                        d: destinations[i],
                        heart: hearts[i],
                        onLike: () {
                          Haptic.light();
                          s.toggleDest(destinations[i].id);
                          toast(context, '${destinations[i].city} removed from Saved', action: 'Undo', onAction: () => s.toggleDest(destinations[i].id));
                        },
                        onTap: () => Shell.of(context).openStay(stays.firstWhere((x) => x.dest == destinations[i].id, orElse: () => stays.first), image: destinations[i].image),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          if (items.isNotEmpty) ...[
            _Section('Stays & activities'),
            for (var i = 0; i < items.length; i++)
              Padding(
                key: ValueKey(items[i]),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: _Fade(i: i, child: _SavedRow(id: items[i])),
              ),
          ],
        ],
      );
    });
  }
}

class _SavedRow extends StatelessWidget {
  const _SavedRow({required this.id});
  final String id;
  @override
  Widget build(BuildContext context) {
    final stay = stays.where((x) => x.id == id).firstOrNull;
    final offer = stay == null ? offerById(id) : null;
    if (stay == null && offer == null) return const SizedBox.shrink();
    final title = stay?.name ?? offer!.title;
    final sub = stay?.area ?? offer!.subtitle;
    final img = stay?.cover ?? offer!.image;
    final price = stay?.price ?? offer!.price;
    final s = AppState.i;
    return Tap(
      scale: 0.98,
      onTap: () => stay != null ? Shell.of(context).openStay(stay) : Shell.of(context).openOffer(offer!),
      child: Panel(
        padding: const EdgeInsets.all(8),
        radius: 18,
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(13), child: Image.asset(img, width: 84, height: 84, fit: BoxFit.cover)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Faces.sans(14.5, weight: 700), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(sub, style: Faces.sans(11.5, color: Palette.sub), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Text('${money(price, s.currency)} / ${stay != null ? 'night' : offer!.unit}', style: Faces.sans(13, weight: 700, color: Palette.green)),
            ]),
          ),
          IconButton(
            onPressed: () {
              Haptic.light();
              s.toggleStay(id);
              toast(context, 'Removed from Saved', action: 'Undo', onAction: () => s.toggleStay(id));
            },
            icon: const Glyph(PhFill.heart, color: Palette.red, size: 22),
          ),
        ]),
      ),
    );
  }
}

// ───────── More ─────────
class MoreTab extends StatelessWidget {
  const MoreTab({super.key});
  @override
  Widget build(BuildContext context) {
    return Watch(builder: (context, s) {
      Widget row(IconData i, String t, String? v, Widget page) => SettingRow(icon: i, title: t, value: v, onTap: () => Navigator.of(context).push(RisePage(page)));
      return TabScaffold(
        title: 'More',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Tap(
              scale: 0.98,
              onTap: () => Navigator.of(context).push(RisePage(const ProfilePage())),
              child: Panel(
                radius: 22,
                child: Row(children: [
                  const CircleAvatar(radius: 28, backgroundImage: AssetImage('assets/img/avatar.jpg')),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.name, style: Faces.sans(16, weight: 700)),
                      const SizedBox(height: 2),
                      Text(s.email, style: Faces.sans(12, color: Palette.sub)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Palette.mint, borderRadius: BorderRadius.circular(8)),
                        child: Text('Explorer · Level 2', style: Faces.sans(10.5, weight: 700, color: Palette.green)),
                      ),
                    ]),
                  ),
                  const Glyph(Ph.caretRight, size: 16),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SettingsGroup(children: [
            row(Ph.bell, 'Notifications', s.unread > 0 ? '${s.unread} new' : null, const NotificationsPage()),
            row(Ph.currencyDollar, 'Currency', s.currency, const CurrencyPage()),
            row(Ph.translate, 'Language', s.language, const LanguagePage()),
          ]),
          const SizedBox(height: 12),
          SettingsGroup(children: [
            row(Ph.question, 'Help & support', null, const HelpPage()),
            row(Ph.info, 'About safefly.com', null, const AboutPage()),
          ]),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('safefly.com · v1.0 · Concept indépendant, non officiel.\nMaquette sans backend : toutes les données restent sur l’appareil.', style: Faces.sans(11.5, color: Palette.faint, height: 1.5), textAlign: TextAlign.center),
          ),
        ],
      );
    });
  }
}
