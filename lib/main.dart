import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'notifier.dart';
import 'shell.dart';
import 'store.dart';
import 'theme.dart';
import 'welcome.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.load();
  await Notifier.init();
  runApp(const CuraApp());
}

class CuraApp extends StatefulWidget {
  const CuraApp({super.key});

  @override
  State<CuraApp> createState() => _CuraAppState();
}

class _CuraAppState extends State<CuraApp> with WidgetsBindingObserver {
  Timer? _idle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _idle = Timer.periodic(
        const Duration(seconds: 30), (_) => store.enforceIdle());
  }

  @override
  void dispose() {
    _idle?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) store.enforceIdle();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        navigatorKey: navKey,
        title: 'Cura',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        // The theme belongs to the signed-in user. Signed out is always light.
        themeMode: store.dark ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          Widget c = child ?? const SizedBox.shrink();
          if (mq.size.width > 720) {
            // Tablets and foldables: keep the phone layout centred.
            c = ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: c,
                ),
              ),
            );
          }
          return MediaQuery(
            // Keep layouts intact for users with very large or tiny system text.
            data: mq.copyWith(
              textScaler: mq.textScaler
                  .clamp(minScaleFactor: 0.9, maxScaleFactor: 1.3),
            ),
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => store.touch(),
              child: c,
            ),
          );
        },
        home: store.user == null ? const WelcomeScreen() : const Shell(),
      ),
    );
  }
}
