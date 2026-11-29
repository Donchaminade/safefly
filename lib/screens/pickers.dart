import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/parts.dart';
import '../core/store.dart';
import 'detail.dart' show sheet;

class Filters {
  static final maxPrice = ValueNotifier<double>(800);
  static final minRating = ValueNotifier<double>(0);
  static final freeCancel = ValueNotifier<bool>(false);
  static final sort = ValueNotifier<String>('Recommended');
}

class DestinationSearch extends StatefulWidget {
  const DestinationSearch({super.key});
  @override
  State<DestinationSearch> createState() => _DestinationSearchState();
}

class _DestinationSearchState extends State<DestinationSearch> {
  final ctrl = TextEditingController();
  String q = '';

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = destinations.where((d) => '${d.city} ${d.country}'.toLowerCase().contains(q.toLowerCase())).toList();
    return Scaffold(
      backgroundColor: Palette.page,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const TopBar(title: 'Where to?'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Container(
                height: 51,
                decoration: BoxDecoration(color: Palette.white, borderRadius: BorderRadius.circular(26), boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 18, offset: Offset(0, 6))]),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  const Glyph(Ph.magnifyingGlass, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      autofocus: false,
                      onChanged: (v) => setState(() => q = v),
                      style: Faces.sans(14, weight: 500),
                      cursorColor: Palette.green,
                      decoration: InputDecoration(border: InputBorder.none, isDense: true, hintText: 'Search destinations...', hintStyle: Faces.sans(13.5, color: Palette.faint)),
                    ),
                  ),
                  if (q.isNotEmpty)
                    Tap(onTap: () => setState(() { ctrl.clear(); q = ''; }), child: const Glyph(PhFill.xCircle, size: 18, color: Palette.faint)),
                ]),
              ),
            ),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
                children: [
                  if (q.isEmpty) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text('Popular right now', style: Faces.sans(13, weight: 600, color: Palette.sub))),
                  if (list.isEmpty)
                    Padding(padding: const EdgeInsets.only(top: 40), child: Center(child: Text('No destination matches “$q”', style: Faces.sans(14, color: Palette.sub)))),
                  for (var i = 0; i < list.length; i++)
                    _Appear(
                      i: i,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Tap(
                          scale: 0.98,
                          onTap: () {
                            AppState.i.setDest(list[i].id);
                            Navigator.of(context).pop(list[i]);
                          },
                          child: Panel(
                            padding: const EdgeInsets.all(8),
                            radius: 16,
                            child: Row(children: [
                              ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(list[i].image, width: 58, height: 58, fit: BoxFit.cover)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(list[i].label, style: Faces.sans(14, weight: 600), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 3),
                                  Text(list[i].blurb, style: Faces.sans(12, color: Palette.sub), maxLines: 1, overflow: TextOverflow.ellipsis),
                                ]),
                              ),
                              Watch(builder: (c, s) => s.destId == list[i].id ? const Glyph(PhFill.checkCircle, color: Palette.green, size: 20) : const Glyph(Ph.caretRight, size: 16)),
                              const SizedBox(width: 6),
                            ]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Appear extends StatelessWidget {
  const _Appear({required this.i, required this.child});
  final int i;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 420 + i * 60),
        curve: swift,
        builder: (c, v, ch) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: ch)),
        child: child,
      );
}

Future<void> showDates(BuildContext context) async {
  final s = AppState.i;
  DateTime? a = s.start;
  DateTime? b = s.end;
  var month = DateTime(s.start.year, s.start.month);
  await sheet(context,
      title: 'Select dates',
      child: StatefulBuilder(builder: (context, set) {
        final first = DateTime(month.year, month.month, 1);
        final days = DateTime(month.year, month.month + 1, 0).day;
        final lead = first.weekday - 1;
        bool inRange(DateTime d) => a != null && b != null && d.isAfter(a!) && d.isBefore(b!);
        bool same(DateTime? x, DateTime d) => x != null && x.year == d.year && x.month == d.month && x.day == d.day;
        return Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Tap(onTap: () => set(() => month = DateTime(month.year, month.month - 1)), child: const Padding(padding: EdgeInsets.all(8), child: Glyph(Ph.caretLeft, size: 18))),
            Expanded(child: Center(child: Text('${months[month.month - 1]} ${month.year}', style: Faces.sans(15, weight: 600)))),
            Tap(onTap: () => set(() => month = DateTime(month.year, month.month + 1)), child: const Padding(padding: EdgeInsets.all(8), child: Glyph(Ph.caretRight, size: 18))),
          ]),
          const SizedBox(height: 6),
          Row(children: [for (final w in weekdays) Expanded(child: Center(child: Text(w.substring(0, 2), style: Faces.sans(11, weight: 600, color: Palette.faint))))]),
          const SizedBox(height: 6),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 7,
            childAspectRatio: 1.15,
            children: [
              for (var i = 0; i < lead; i++) const SizedBox(),
              for (var d = 1; d <= days; d++)
                Builder(builder: (context) {
                  final day = DateTime(month.year, month.month, d);
                  final past = day.isBefore(today);
                  final edge = same(a, day) || same(b, day);
                  final mid = inRange(day);
                  return GestureDetector(
                    onTap: past
                        ? null
                        : () {
                            Haptic.click();
                            set(() {
                              if (a == null || b != null) {
                                a = day;
                                b = null;
                              } else if (day.isBefore(a!)) {
                                a = day;
                              } else if (!same(a, day)) {
                                b = day;
                              }
                            });
                          },
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(color: mid ? Palette.mint : null),
                      alignment: Alignment.center,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: edge ? Palette.green : null, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: Text('$d', style: Faces.sans(13, weight: edge ? 700 : 500, color: edge ? Palette.white : (past ? const Color(0xFFC6C8CC) : Palette.ink))),
                      ),
                    ),
                  );
                }),
            ],
          ),
          const SizedBox(height: 12),
          Text(a != null && b != null ? '${fmtRange(a!, b!)} · ${b!.difference(a!).inDays} nights' : 'Pick your check-out date', style: Faces.sans(12.5, color: Palette.sub)),
          const SizedBox(height: 12),
          GreenPill(
            onTap: a != null && b != null
                ? () {
                    s.setDates(a!, b!);
                    Navigator.of(context).pop();
                  }
                : null,
            child: Text('Apply dates', style: Faces.sans(14.5, weight: 600, color: Palette.white)),
          ),
        ]);
      }));
}

Future<void> showGuests(BuildContext context, {bool flights = false, bool cars = false}) async {
  final s = AppState.i;
  var ad = s.adults, ch = s.children, ro = s.rooms;
  await sheet(context,
      title: flights ? 'Travellers' : cars ? 'Driver' : 'Guests & rooms',
      child: StatefulBuilder(builder: (context, set) {
        Widget counter(String label, String sub, int v, int min, int max, void Function(int) on) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                radius: 16,
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: Faces.sans(14, weight: 600)), Text(sub, style: Faces.sans(11.5, color: Palette.sub))])),
                  _Step(icon: Ph.minus, enabled: v > min, onTap: () => set(() => on(v - 1))),
                  SizedBox(width: 38, child: Center(child: Text('$v', style: Faces.sans(16, weight: 700)))),
                  _Step(icon: Ph.plus, enabled: v < max, onTap: () => set(() => on(v + 1))),
                ]),
              ),
            );
        return Column(mainAxisSize: MainAxisSize.min, children: [
          if (cars)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: Text('Main driver aged 30 – 65 with a licence held for 2+ years.', style: Faces.sans(13, color: Palette.sub)))
          else ...[
            counter('Adults', 'Ages 13 or above', ad, 1, 9, (v) => ad = v),
            counter('Children', 'Ages 2 – 12', ch, 0, 6, (v) => ch = v),
            if (!flights) counter('Rooms', 'Max 4 per booking', ro, 1, 4, (v) => ro = v),
          ],
          const SizedBox(height: 6),
          GreenPill(
            onTap: () {
              s.setGuests(ad, ch, ro);
              Navigator.of(context).pop();
            },
            child: Text('Done', style: Faces.sans(14.5, weight: 600, color: Palette.white)),
          ),
        ]);
      }));
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.enabled, required this.onTap});
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tap(
        onTap: enabled ? onTap : null,
        scale: 0.85,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: enabled ? Palette.green : Palette.line, width: 1.4)),
          alignment: Alignment.center,
          child: Glyph(icon, size: 15, color: enabled ? Palette.green : Palette.faint),
        ),
      );
}

Future<void> showFilters(BuildContext context) async {
  await sheet(context,
      title: 'Filters',
      child: StatefulBuilder(builder: (context, set) {
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Sort by', style: Faces.sans(13, weight: 600, color: Palette.sub)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final o in ['Recommended', 'Lowest price', 'Top rated'])
              Tap(
                onTap: () => set(() => Filters.sort.value = o),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(color: Filters.sort.value == o ? Palette.green : Palette.white, borderRadius: BorderRadius.circular(19)),
                  child: Text(o, style: Faces.sans(12, weight: 600, color: Filters.sort.value == o ? Palette.white : Palette.ink)),
                ),
              ),
          ]),
          const SizedBox(height: 16),
          Text('Max price · ${money(Filters.maxPrice.value, AppState.i.currency)}', style: Faces.sans(13, weight: 600, color: Palette.sub)),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(activeTrackColor: Palette.green, thumbColor: Palette.green, inactiveTrackColor: Palette.line, overlayColor: const Color(0x221F8A4C)),
            child: Slider(value: Filters.maxPrice.value, min: 50, max: 800, onChanged: (v) => set(() => Filters.maxPrice.value = v)),
          ),
          Text('Minimum rating · ${Filters.minRating.value == 0 ? 'Any' : Filters.minRating.value.toStringAsFixed(1)}', style: Faces.sans(13, weight: 600, color: Palette.sub)),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(activeTrackColor: Palette.green, thumbColor: Palette.green, inactiveTrackColor: Palette.line, overlayColor: const Color(0x221F8A4C)),
            child: Slider(value: Filters.minRating.value, min: 0, max: 4.8, divisions: 8, onChanged: (v) => set(() => Filters.minRating.value = v)),
          ),
          Row(children: [
            Expanded(child: Text('Free cancellation only', style: Faces.sans(14, weight: 500))),
            Switch(value: Filters.freeCancel.value, activeThumbColor: Palette.white, activeTrackColor: Palette.green, onChanged: (v) => set(() => Filters.freeCancel.value = v)),
          ]),
          const SizedBox(height: 10),
          GreenPill(onTap: () => Navigator.of(context).pop(), child: Text('Show results', style: Faces.sans(14.5, weight: 600, color: Palette.white))),
        ]);
      }));
}
