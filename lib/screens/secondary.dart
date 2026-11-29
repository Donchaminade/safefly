import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/parts.dart';
import '../core/store.dart';
import '../shell.dart';
import 'home.dart' show DestCard;
import 'tabs.dart' show openBookingRef;

class SettingRow extends StatelessWidget {
  const SettingRow({super.key, required this.icon, required this.title, this.value, this.onTap, this.trailing});
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap == null
            ? null
            : () {
                Haptic.click();
                onTap!();
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(children: [
            Container(width: 34, height: 34, decoration: const BoxDecoration(color: Palette.mint, shape: BoxShape.circle), alignment: Alignment.center, child: Glyph(icon, size: 17, color: Palette.green)),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: Faces.sans(14, weight: 500))),
            if (value != null) Text(value!, style: Faces.sans(12.5, weight: 500, color: Palette.sub)),
            if (trailing != null) trailing! else if (onTap != null) ...[const SizedBox(width: 6), const Glyph(Ph.caretRight, size: 15, color: Palette.faint)],
          ]),
        ),
      );
}

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Panel(
          padding: EdgeInsets.zero,
          radius: 20,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Material(
              color: Colors.transparent,
              child: Column(children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1) const Divider(height: 1, thickness: 1, color: Palette.line, indent: 62),
                ],
              ]),
            ),
          ),
        ),
      );
}

class Sub extends StatelessWidget {
  const Sub({super.key, required this.title, required this.children, this.trailing});
  final String title;
  final List<Widget> children;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Palette.page,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            TopBar(title: title, trailing: trailing),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                padding: EdgeInsets.fromLTRB(0, 8, 0, 30 + MediaQuery.of(context).padding.bottom),
                children: children,
              ),
            ),
          ]),
        ),
      );
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) => Watch(
        builder: (context, s) => Sub(
          title: 'Notifications',
          trailing: s.unread > 0 ? TextButton(onPressed: s.readAll, child: Text('Mark all read', style: Faces.sans(12.5, weight: 600, color: Palette.green))) : null,
          children: [
            for (final n in s.notes)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Tap(
                  scale: 0.98,
                  onTap: () {
                    n.read = true;
                    s.save();
                    if (n.title.startsWith('Price drop')) Shell.of(context).openStay(stays.first);
                  },
                  child: Panel(
                    radius: 18,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(width: 38, height: 38, decoration: const BoxDecoration(color: Palette.mint, shape: BoxShape.circle), alignment: Alignment.center, child: const Glyph(Ph.bellRinging, size: 18, color: Palette.green)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text(n.title, style: Faces.sans(13.5, weight: n.read ? 500 : 700))),
                            if (!n.read) Container(width: 8, height: 8, decoration: const BoxDecoration(color: Palette.green, shape: BoxShape.circle)),
                          ]),
                          const SizedBox(height: 3),
                          Text(n.body, style: Faces.sans(12, color: Palette.sub, height: 1.4)),
                          const SizedBox(height: 5),
                          Text(n.when, style: Faces.sans(11, color: Palette.faint)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 10), child: Text('Preferences', style: Faces.sans(16, weight: 700))),
            SettingsGroup(children: [
              for (final k in s.notif.keys)
                SettingRow(
                  icon: Ph.bellSimple,
                  title: k,
                  trailing: Switch(
                    value: s.notif[k]!,
                    activeThumbColor: Palette.white,
                    activeTrackColor: Palette.green,
                    onChanged: (v) {
                      s.notif[k] = v;
                      s.save();
                    },
                  ),
                ),
            ]),
          ],
        ),
      );
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final s = AppState.i;
  late final name = TextEditingController(text: s.name);
  late final email = TextEditingController(text: s.email);
  late final phone = TextEditingController(text: s.phone);

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    super.dispose();
  }

  Widget field(String label, TextEditingController c, IconData icon) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Panel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          radius: 16,
          child: Row(children: [
            Glyph(icon, size: 18, color: Palette.green),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: c,
                style: Faces.sans(14, weight: 500),
                cursorColor: Palette.green,
                decoration: InputDecoration(border: InputBorder.none, labelText: label, labelStyle: Faces.sans(12, color: Palette.sub)),
              ),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final done = s.bookings.where((b) => !b.cancelled).length;
    return Sub(title: 'Profile', children: [
      const SizedBox(height: 6),
      const Center(child: CircleAvatar(radius: 44, backgroundImage: AssetImage('assets/img/avatar.jpg'))),
      const SizedBox(height: 10),
      Center(child: Text(s.name, style: Faces.sans(18, weight: 700))),
      Center(child: Text('Lomé, Togo · member since 2024', style: Faces.sans(12, color: Palette.sub))),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          for (final st in [('$done', 'Bookings'), ('${s.savedStays.length + s.savedDests.length}', 'Saved'), ('2', 'Level')])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Panel(padding: const EdgeInsets.symmetric(vertical: 12), radius: 16, child: Column(children: [Text(st.$1, style: Faces.sans(18, weight: 700, color: Palette.green)), Text(st.$2, style: Faces.sans(11, color: Palette.sub))])),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      field('Full name', name, Ph.user),
      field('Email', email, Ph.envelopeSimple),
      field('Phone', phone, Ph.phone),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: GreenPill(
          onTap: () {
            s.name = name.text.trim().isEmpty ? s.name : name.text.trim();
            s.email = email.text.trim();
            s.phone = phone.text.trim();
            s.save();
            FocusScope.of(context).unfocus();
            toast(context, 'Profile saved on this device');
          },
          child: Text('Save changes', style: Faces.sans(14.5, weight: 600, color: Palette.white)),
        ),
      ),
    ]);
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.title, required this.options, required this.value, required this.onPick});
  final String title;
  final List<(String, String)> options;
  final String value;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context) => Sub(title: title, children: [
        SettingsGroup(children: [
          for (final o in options)
            SettingRow(
              icon: Ph.check,
              title: o.$2,
              value: o.$1,
              onTap: () => onPick(o.$1),
              trailing: Padding(padding: const EdgeInsets.only(left: 10), child: Glyph(value == o.$1 ? PhFill.checkCircle : Ph.circle, color: value == o.$1 ? Palette.green : Palette.faint, size: 21)),
            ),
        ]),
      ]);
}

class CurrencyPage extends StatelessWidget {
  const CurrencyPage({super.key});
  @override
  Widget build(BuildContext context) => Watch(
        builder: (context, s) => _Choice(
          title: 'Currency',
          value: s.currency,
          options: const [('USD', 'US Dollar'), ('EUR', 'Euro'), ('XOF', 'Franc CFA'), ('GBP', 'British Pound')],
          onPick: (v) {
            s.currency = v;
            s.save();
            toast(context, 'Prices now shown in $v');
          },
        ),
      );
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});
  @override
  Widget build(BuildContext context) => Watch(
        builder: (context, s) => _Choice(
          title: 'Language',
          value: s.language,
          options: const [('English', 'English'), ('Français', 'French'), ('Ewe', 'Eʋegbe'), ('Español', 'Spanish')],
          onPick: (v) {
            s.language = v;
            s.save();
            toast(context, 'Language set to $v (demo copy stays in English)');
          },
        ),
      );
}

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});
  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  int? open;
  static const faq = [
    ('How do I cancel a booking?', 'Open Bookings, choose the trip and tap Cancel booking. Free cancellation applies until 24 h before check-in.'),
    ('When am I charged?', 'This is a mock-up: nothing is ever charged. In a real app you would pay at the property.'),
    ('Can I change my dates?', 'Edit dates from the home card or the results bar, then reserve again.'),
    ('Where is my data stored?', 'Only on this device (local storage). There is no server.'),
  ];
  @override
  Widget build(BuildContext context) => Sub(title: 'Help & support', children: [
        for (var i = 0; i < faq.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Tap(
              scale: 0.99,
              onTap: () => setState(() => open = open == i ? null : i),
              child: Panel(
                radius: 16,
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 320),
                  curve: swift,
                  alignment: Alignment.topCenter,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(faq[i].$1, style: Faces.sans(13.5, weight: 600))),
                      AnimatedRotation(turns: open == i ? 0.5 : 0, duration: const Duration(milliseconds: 320), child: const Glyph(Ph.caretDown, size: 16)),
                    ]),
                    if (open == i) Padding(padding: const EdgeInsets.only(top: 8), child: Text(faq[i].$2, style: Faces.sans(12.5, color: Palette.sub, height: 1.45))),
                  ]),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GreenPill(onTap: () => toast(context, 'Chat with support opened (demo)'), child: Text('Chat with us', style: Faces.sans(14.5, weight: 600, color: Palette.white))),
        ),
      ]);
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => Sub(title: 'About', children: [
        const SizedBox(height: 10),
        const Center(child: Wordmark(size: 30)),
        const SizedBox(height: 8),
        Center(child: Text('Version 1.0 · Flutter', style: Faces.sans(12.5, color: Palette.sub))),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Panel(
            radius: 18,
            child: Text(
              'Concept indépendant, non officiel. Maquette Flutter sans backend : les recherches, favoris et réservations sont simulés et enregistrés uniquement sur l’appareil.\n\n'
              'Inspired by the “Booking App UI” reel by Zee Palm Labs (@zeepalm.labs). Not affiliated with Booking.com or any hotel shown.\n\n'
              'Photos: Unsplash (Unsplash License). Icons: Phosphor. Font: Inter.\n\n'
              'Design & build: Chaminade (Donchaminade), Lomé.',
              style: Faces.sans(12.5, color: Palette.sub, height: 1.55),
            ),
          ),
        ),
      ]);
}

class AllDestinations extends StatefulWidget {
  const AllDestinations({super.key});
  @override
  State<AllDestinations> createState() => _AllDestinationsState();
}

class _AllDestinationsState extends State<AllDestinations> with TickerProviderStateMixin {
  late final hearts = List.generate(destinations.length, (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 600), value: 1));
  @override
  void dispose() {
    for (final h in hearts) {
      h.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Sub(title: 'Popular Destinations', children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(builder: (context, c) {
            final w = (c.maxWidth - 12) / 2;
            return Wrap(spacing: 12, runSpacing: 12, children: [
              for (var i = 0; i < destinations.length; i++)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 460 + i * 70),
                  curve: swift,
                  builder: (c, v, ch) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: ch)),
                  child: DestCard(
                    d: destinations[i],
                    width: w,
                    height: w * 1.1,
                    heart: hearts[i],
                    onLike: () {
                      Haptic.light();
                      AppState.i.toggleDest(destinations[i].id);
                      hearts[i].forward(from: 0);
                    },
                    onTap: () {
                      final top = stays.firstWhere((x) => x.dest == destinations[i].id, orElse: () => stays.first);
                      Shell.of(context).openStay(top, image: destinations[i].image);
                    },
                  ),
                ),
            ]);
          }),
        ),
      ]);
}

class BookingPage extends StatelessWidget {
  const BookingPage({super.key, required this.b});
  final Booking b;
  @override
  Widget build(BuildContext context) => Watch(builder: (context, s) {
        final rows = [
          ('Booking ref', b.id),
          (b.kind == Vertical.hotels ? 'Check-in' : 'Date', fmtDay(b.start)),
          if (b.kind != Vertical.attractions) (b.kind == Vertical.hotels ? 'Check-out' : 'Until', fmtDay(b.end)),
          ('Guests', b.guests),
          ('Total', money(b.total, s.currency)),
          ('Status', b.cancelled ? 'Cancelled' : b.past ? 'Completed' : 'Confirmed'),
        ];
        return Sub(title: 'Your booking', children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.asset(b.image, height: 180, fit: BoxFit.cover)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Text(b.title, style: Faces.sans(21, weight: 700)),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 14), child: Text(b.subtitle, style: Faces.sans(12.5, color: Palette.sub))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Panel(
              radius: 20,
              child: Column(children: [
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(children: [
                      Text(r.$1, style: Faces.sans(13, color: Palette.sub)),
                      const Spacer(),
                      Text(r.$2, style: Faces.sans(13, weight: 600, color: r.$1 == 'Status' && b.cancelled ? Palette.red : Palette.ink)),
                    ]),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GreenPill(
              onTap: () => openBookingRef(context, b),
              child: Text(b.kind == Vertical.hotels ? 'View property' : 'View details', style: Faces.sans(14.5, weight: 600, color: Palette.white)),
            ),
          ),
          if (!b.cancelled && !b.past)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: TextButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      backgroundColor: Palette.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      title: Text('Cancel this booking?', style: Faces.sans(18, weight: 700)),
                      content: Text('${b.title} · ${fmtRange(b.start, b.end)}\nFree cancellation applies, you will not be charged.', style: Faces.sans(13, color: Palette.sub, height: 1.45)),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: Text('Keep it', style: Faces.sans(13.5, weight: 600, color: Palette.ink))),
                        TextButton(onPressed: () => Navigator.pop(c, true), child: Text('Cancel booking', style: Faces.sans(13.5, weight: 700, color: Palette.red))),
                      ],
                    ),
                  );
                  if (ok == true) {
                    Haptic.medium();
                    s.cancel(b);
                    if (context.mounted) toast(context, 'Booking ${b.id} cancelled');
                  }
                },
                child: Text('Cancel booking', style: Faces.sans(14, weight: 600, color: Palette.red)),
              ),
            ),
        ]);
      });
}
