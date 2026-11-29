import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'core/data.dart';
import 'core/parts.dart';
import 'core/store.dart';
import 'screens/detail.dart';
import 'screens/home.dart';
import 'screens/tabs.dart';
import 'widgets/dock.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  static ShellState of(BuildContext context) => context.findAncestorStateOfType<ShellState>() ?? shellKey.currentState!;
  @override
  State<Shell> createState() => ShellState();
}

final shellKey = GlobalKey<ShellState>();
final homeKey = GlobalKey<HomeState>();

class ShellState extends State<Shell> with TickerProviderStateMixin {
  int tab = 0;
  late final intro = stageController(this, 1.0);
  late final fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 420), value: 1);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) reducedMotion(context) ? intro.value = 1 : intro.forward();
    });
  }

  @override
  void dispose() {
    intro.dispose();
    fade.dispose();
    super.dispose();
  }

  void pick(int i) {
    if (i == tab) {
      if (i == 0) homeKey.currentState?.replay();
      return;
    }
    Haptic.click();
    setState(() => tab = i);
    fade.forward(from: 0);
  }

  /// Opens a stay with the rect-grow hero ([from]) or the iris burst ([burst]).
  Future<void> openStay(Stay stay, {Rect? from, Offset? burst, String? image}) {
    Haptic.medium();
    return Navigator.of(context).push(DetailRoute(model: DetailModel.stay(stay), from: from, burst: burst, image: image));
  }

  Future<void> openOffer(Offer offer, {Rect? from}) {
    Haptic.medium();
    return Navigator.of(context).push(DetailRoute(model: DetailModel.offer(offer), from: from));
  }

  /// Any page revealed through the iris (used by Search Flights / Cars / Attractions).
  Future<void> openPage(Widget page, {Offset? burst}) => Navigator.of(context).push(IrisRoute(page: page, burst: burst));

  void closeAllAndGo(int t) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    pick(t);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [Home(key: homeKey), const BookingsTab(), const TripsTab(), const SavedTab(), const MoreTab()];
    return Scaffold(
      backgroundColor: Palette.page,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: fade,
              builder: (context, child) {
                final e = swift.transform(fade.value);
                return Opacity(opacity: (0.2 + 0.8 * e).clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, 14 * (1 - e)), child: child));
              },
              child: IndexedStack(index: tab, children: pages),
            ),
          ),
          Positioned(left: 0, right: 0, bottom: 0, child: Dock(tab: tab, onTap: pick, intro: intro)),
        ],
      ),
    );
  }
}

/// Circle clip that grows from [center] until it covers the whole frame.
class Iris extends CustomClipper<Path> {
  Iris(this.center, this.p);
  final Offset center;
  final double p;

  @override
  Path getClip(Size size) {
    final far = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((c) => (c - center).distance).reduce(math.max);
    return Path()..addOval(Rect.fromCircle(center: center, radius: math.max(25, far * p)));
  }

  @override
  bool shouldReclip(Iris old) => old.p != p || old.center != center;
}

class IrisRoute<T> extends PageRouteBuilder<T> {
  IrisRoute({required Widget page, Offset? burst})
      : super(
          opaque: false,
          transitionDuration: const Duration(milliseconds: 760),
          reverseTransitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (context, a, s, child) {
            final size = MediaQuery.of(context).size;
            final c = burst ?? Offset(size.width / 2, size.height * 0.6);
            if (a.status == AnimationStatus.reverse) {
              final e = Curves.easeIn.transform(1 - a.value);
              return Opacity(opacity: 1 - e, child: Transform.translate(offset: Offset(0, 50 * e), child: child));
            }
            final p = Curves.easeInOutCubic.transform(a.value);
            return ClipPath(clipper: Iris(c, p), child: child);
          },
        );
}

/// Debug-free helper for the tab pages.
class TabScaffold extends StatelessWidget {
  const TabScaffold({super.key, required this.title, required this.children, this.trailing});
  final String title;
  final List<Widget> children;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return ColoredBox(
      color: Palette.page,
      child: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: EdgeInsets.fromLTRB(0, mq.padding.top + 8, 0, 110 + mq.padding.bottom),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: Row(children: [Expanded(child: Text(title, style: Faces.sans(28, weight: 700, spacing: -0.9))), ?trailing]),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// Helper kept here so tabs can reach the store without importing everything.
AppState get store => AppState.i;
