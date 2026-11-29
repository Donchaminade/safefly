import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

/// The maquette's fixed "today" so the reel dates (Fri, Nov 28 – Sun, Nov 30) stay valid.
final today = DateTime(2025, 11, 20);

class Booking {
  Booking({required this.id, required this.kind, required this.ref, required this.title, required this.subtitle, required this.image, required this.start, required this.end, required this.guests, required this.total, this.cancelled = false});
  final String id;
  final Vertical kind;
  final String ref;
  final String title;
  final String subtitle;
  final String image;
  final DateTime start;
  final DateTime end;
  final String guests;
  final int total;
  bool cancelled;

  bool get past => end.isBefore(today);

  Map<String, dynamic> toJson() => {
        'id': id, 'kind': kind.index, 'ref': ref, 'title': title, 'subtitle': subtitle, 'image': image,
        'start': start.toIso8601String(), 'end': end.toIso8601String(), 'guests': guests, 'total': total, 'cancelled': cancelled,
      };
  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'], kind: Vertical.values[j['kind']], ref: j['ref'], title: j['title'], subtitle: j['subtitle'], image: j['image'],
        start: DateTime.parse(j['start']), end: DateTime.parse(j['end']), guests: j['guests'], total: j['total'], cancelled: j['cancelled'] ?? false,
      );
}

class Note {
  Note(this.title, this.body, this.when, {this.read = false});
  final String title;
  final String body;
  final String when;
  bool read;
}

class AppState extends ChangeNotifier {
  AppState._();
  static final AppState i = AppState._();

  SharedPreferences? _prefs;

  int vertical = 0;
  String destId = 'dubai';
  DateTime start = DateTime(2025, 11, 28);
  DateTime end = DateTime(2025, 11, 30);
  int adults = 2;
  int children = 0;
  int rooms = 1;
  String fromCity = 'Lomé (LFW)';
  final savedStays = <String>{};
  final savedDests = <String>{'paris'};
  final bookings = <Booking>[];
  String currency = 'USD';
  String language = 'English';
  String name = 'Chaminade Adjolou';
  String email = 'chaminade@safefly.com';
  String phone = '+228 90 00 00 00';
  final notif = <String, bool>{'Booking updates': true, 'Price drops': true, 'Travel tips': false, 'Offers & deals': true};
  final packing = <String, bool>{'Passport & visa': true, 'Booking confirmations': true, 'Sunscreen': false, 'Swimwear': false, 'Power adapter': false, 'Light jacket': false, 'Sunglasses': true, 'Travel insurance': false};
  final notes = <Note>[
    Note('Price drop in Dubai', 'Atlantis The Royal is 12% cheaper for Nov 28 – 30.', '2 min ago'),
    Note('Your trip is coming up', 'Check in opens 48 h before your stay.', '1 h ago'),
    Note('Weekend deals', 'Save up to 30% on stays in Paris this month.', 'Yesterday', read: true),
  ];

  String get guestsLabel => '$adults Adult${adults == 1 ? '' : 's'}${children > 0 ? ', $children Child${children == 1 ? '' : 'ren'}' : ''}, $rooms Room${rooms == 1 ? '' : 's'}';
  int get nights => end.difference(start).inDays.clamp(1, 60);
  Destination get dest => destById(destId);
  int get unread => notes.where((n) => !n.read).length;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs!.getString('safefly.v1');
      if (raw == null) {
        _seed();
        return;
      }
      final j = jsonDecode(raw) as Map<String, dynamic>;
      vertical = j['vertical'] ?? 0;
      destId = j['dest'] ?? 'dubai';
      start = DateTime.parse(j['start']);
      end = DateTime.parse(j['end']);
      adults = j['adults'] ?? 2;
      children = j['children'] ?? 0;
      rooms = j['rooms'] ?? 1;
      fromCity = j['from'] ?? fromCity;
      savedStays..clear()..addAll((j['savedStays'] as List).cast<String>());
      savedDests..clear()..addAll((j['savedDests'] as List).cast<String>());
      bookings..clear()..addAll((j['bookings'] as List).map((e) => Booking.fromJson(e)));
      currency = j['currency'] ?? 'USD';
      language = j['language'] ?? 'English';
      name = j['name'] ?? name;
      email = j['email'] ?? email;
      phone = j['phone'] ?? phone;
      (j['notif'] as Map?)?.forEach((k, v) => notif[k] = v == true);
      (j['packing'] as Map?)?.forEach((k, v) => packing[k] = v == true);
    } catch (_) {
      _seed();
    }
  }

  void _seed() {
    bookings
      ..clear()
      ..add(Booking(id: 'SF-20931', kind: Vertical.hotels, ref: 'seine', title: 'Hôtel Rive Seine', subtitle: 'Paris, France · Deluxe Room', image: 'assets/img/paris4.jpg', start: DateTime(2025, 6, 12), end: DateTime(2025, 6, 15), guests: '2 Adults, 1 Room', total: 858))
      ..add(Booking(id: 'SF-18804', kind: Vertical.attractions, ref: 'att-rome-0', title: 'Rome Highlights Walking Tour', subtitle: 'Rome · 2–3 hours', image: 'assets/img/rome.jpg', start: DateTime(2025, 3, 2), end: DateTime(2025, 3, 2), guests: '2 Adults', total: 58));
  }

  /// Back to the reel's exact state (used by ?demo=1).
  void resetDemo() {
    vertical = 0;
    destId = 'dubai';
    start = DateTime(2025, 11, 28);
    end = DateTime(2025, 11, 30);
    adults = 2;
    children = 0;
    rooms = 1;
    savedStays.clear();
    savedDests.clear();
    _seed();
    notifyListeners();
  }

  void save() {
    notifyListeners();
    _prefs?.setString(
        'safefly.v1',
        jsonEncode({
          'vertical': vertical, 'dest': destId, 'start': start.toIso8601String(), 'end': end.toIso8601String(),
          'adults': adults, 'children': children, 'rooms': rooms, 'from': fromCity,
          'savedStays': savedStays.toList(), 'savedDests': savedDests.toList(),
          'bookings': bookings.map((b) => b.toJson()).toList(),
          'currency': currency, 'language': language, 'name': name, 'email': email, 'phone': phone,
          'notif': notif, 'packing': packing,
        }));
  }

  void setVertical(int v) { vertical = v; save(); }
  void setDest(String id) { destId = id; save(); }
  void setDates(DateTime a, DateTime b) { start = a; end = b; save(); }
  void setGuests(int a, int c, int r) { adults = a; children = c; rooms = r; save(); }
  void toggleStay(String id) { savedStays.contains(id) ? savedStays.remove(id) : savedStays.add(id); save(); }
  void toggleDest(String id) { savedDests.contains(id) ? savedDests.remove(id) : savedDests.add(id); save(); }

  Booking book({required Vertical kind, required String ref, required String title, required String subtitle, required String image, required int total, DateTime? s, DateTime? e, String? guests}) {
    final b = Booking(
      id: 'SF-${(30000 + bookings.length * 791 + DateTime.now().millisecond) % 99999}',
      kind: kind, ref: ref, title: title, subtitle: subtitle, image: image,
      start: s ?? start, end: e ?? end, guests: guests ?? guestsLabel, total: total,
    );
    bookings.insert(0, b);
    save();
    return b;
  }

  void cancel(Booking b) { b.cancelled = true; save(); }
  void readAll() { for (final n in notes) { n.read = true; } notifyListeners(); }
}

/// Rebuilds when AppState changes.
class Watch extends StatelessWidget {
  const Watch({super.key, required this.builder});
  final Widget Function(BuildContext context, AppState s) builder;
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: AppState.i, builder: (c, _) => builder(c, AppState.i));
}
