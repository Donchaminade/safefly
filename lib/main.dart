import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/parts.dart';
import 'core/platform/ready_stub.dart' if (dart.library.js_interop) 'core/platform/ready_web.dart';
import 'core/store.dart';
import 'demo.dart';
import 'shell.dart';

final navKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.i.load();
  final q = Uri.base.queryParameters;
  final demo = q['demo'] == '1';
  if (demo) AppState.i.resetDemo();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  runApp(SafeflyApp(demo: demo, device: q['device'] == '1', screen: q['screen']));
  if (kIsWeb) {
    WidgetsBinding.instance.addPostFrameCallback((_) => markReady());
  }
}

class SafeflyApp extends StatefulWidget {
  const SafeflyApp({super.key, this.demo = false, this.device = false, this.screen});
  final String? screen;
  final bool demo;
  final bool device;
  @override
  State<SafeflyApp> createState() => _SafeflyAppState();
}

class _SafeflyAppState extends State<SafeflyApp> {
  @override
  void initState() {
    super.initState();
    if (widget.demo) {
      WidgetsBinding.instance.addPostFrameCallback((_) => Future.delayed(const Duration(milliseconds: 200), () => Demo.run(navKey)));
    } else if (widget.screen != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => openScreen(widget.screen!, navKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'safefly.com',
      debugShowCheckedModeBanner: false,
      navigatorKey: navKey,
      theme: ThemeData(
        fontFamily: 'Inter',
        scaffoldBackgroundColor: Palette.page,
        colorScheme: ColorScheme.fromSeed(seedColor: Palette.green, surface: Palette.page),
        splashFactory: NoSplash.splashFactory,
        highlightColor: const Color(0x0A000000),
        useMaterial3: true,
      ),
      builder: (context, child) => DeviceFrame(force: widget.device, child: child!),
      home: Shell(key: shellKey),
    );
  }
}

/// On wide screens the app sits in an iPhone-sized frame (402×874) with an iOS status bar.
class DeviceFrame extends StatelessWidget {
  const DeviceFrame({super.key, required this.child, this.force = false});
  final Widget child;
  final bool force;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final wide = kIsWeb && mq.size.width > 640;
    if (!wide && !force) return child;
    const w = 402.0, h = 874.0;
    final inner = Material(type: MaterialType.transparency, child: MediaQuery(
      data: mq.copyWith(size: const Size(w, h), padding: const EdgeInsets.only(top: 54, bottom: 30), viewPadding: const EdgeInsets.only(top: 54, bottom: 30)),
      child: Stack(children: [
        Positioned.fill(child: child),
        const Positioned(left: 0, right: 0, top: 0, child: IgnorePointer(child: StatusBar())),
        Positioned(
          left: 0,
          right: 0,
          bottom: 8,
          child: IgnorePointer(child: Center(child: Container(width: 134, height: 5, decoration: BoxDecoration(color: Palette.ink, borderRadius: BorderRadius.circular(3))))),
        ),
      ]),
    ));
    if (!wide) {
      // Forced device look at phone size (used for recordings): fill the viewport.
      return FittedBox(child: SizedBox(width: w, height: h, child: ClipRect(child: inner)));
    }
    return ColoredBox(
      color: const Color(0xFFE9F3EC),
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Container(
              width: w + 24,
              height: h + 24,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF111215),
                borderRadius: BorderRadius.circular(64),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 60, offset: Offset(0, 30))],
              ),
              child: ClipRRect(borderRadius: BorderRadius.circular(52), child: SizedBox(width: w, height: h, child: inner)),
            ),
          ),
        ),
      ),
    );
  }
}

class StatusBar extends StatelessWidget {
  const StatusBar({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 54,
        child: Stack(children: [
          Positioned(left: 50, top: 19, child: Text('9:41', style: Faces.sans(16, weight: 600, spacing: -0.2))),
          Positioned(
            top: 11,
            left: 0,
            right: 0,
            child: Center(child: Container(width: 124, height: 36, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)))),
          ),
          Positioned(
            right: 30,
            top: 21,
            child: Row(children: [
              const Icon(PhFill.cellSignalFull, size: 16, color: Palette.ink),
              const SizedBox(width: 5),
              const Icon(PhFill.wifiHigh, size: 16, color: Palette.ink),
              const SizedBox(width: 5),
              Container(
                width: 25,
                height: 12,
                padding: const EdgeInsets.all(1.6),
                decoration: BoxDecoration(border: Border.all(color: const Color(0x8015171C)), borderRadius: BorderRadius.circular(4)),
                child: Container(decoration: BoxDecoration(color: Palette.ink, borderRadius: BorderRadius.circular(2))),
              ),
            ]),
          ),
        ]),
      );
}
