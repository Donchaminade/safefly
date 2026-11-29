import 'package:flutter/material.dart';

import 'core/data.dart';
import 'core/store.dart';
import 'screens/detail.dart';
import 'screens/results.dart';
import 'shell.dart';

/// ?demo=1 : replays the reel flow with fixed timings (same on every device).
class Demo {
  static bool running = false;

  static Future<void> run(GlobalKey<NavigatorState> nav) async {
    running = true;
    Future<void> at(int ms) => Future.delayed(Duration(milliseconds: ms));
    final home = homeKey.currentState;
    final shell = shellKey.currentState;
    if (home == null || shell == null) return;

    await at(3300);
    for (final i in [1, 2, 3, 0]) {
      home.pick(i);
      await at(850);
    }
    await at(300);
    home.like(1);
    await at(900);
    home.toggle(1, sheet: false);
    await at(900);
    home.go();
    await at(3600);
    DetailState.current?.like();
    await at(900);
    final d = DetailState.current;
    if (d != null && d.scroll.hasClients) {
      await d.scroll.animateTo(-70, duration: const Duration(milliseconds: 420), curve: Curves.easeOut);
      await d.scroll.animateTo(0, duration: const Duration(milliseconds: 520), curve: Curves.easeOutBack);
    }
    await at(500);
    DetailState.current?.book();
    await at(3000);
    nav.currentState?.maybePop();
    await at(1300);
    home.openPlace(0);
    await at(3300);
    nav.currentState?.maybePop();
    await at(1300);
    for (final t in [3, 1, 2, 4]) {
      shell.pick(t);
      await at(1700);
    }
    shell.pick(0);
    await at(1400);
    home.pick(1);
    await at(900);
    home.go();
    await at(2800);
    nav.currentState?.maybePop();
    await at(900);
    home.pick(0);
    await at(700);
    nav.currentState?.push(MaterialPageRoute(builder: (_) => const Results(kind: Vertical.hotels)));
    await at(2600);
    nav.currentState?.maybePop();
    await at(1200);
    AppState.i.setVertical(0);
    running = false;
  }
}
