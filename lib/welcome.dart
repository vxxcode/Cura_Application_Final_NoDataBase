import 'package:material_ui/material_ui.dart';

import 'auth.dart';
import 'notifier.dart';
import 'store.dart';
import 'theme.dart';

bool _askedForNotifications = false;

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String? _notice;

  @override
  void initState() {
    super.initState();
    _notice = store.notice;
    store.notice = null;
    if (!_askedForNotifications) {
      _askedForNotifications = true;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => Notifier.requestPermission());
    }
  }

  Widget _tile(IconData icon, String label) => Container(
        width: 98,
        height: 104,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
                color: Color(0x1A000000), blurRadius: 18, offset: Offset(0, 8)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: Cura.tealDark),
            const SizedBox(height: 6),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: Cura.ink)),
          ],
        ),
      );

  Widget _leaf(double size, double angle, int alpha) => Transform.rotate(
        angle: angle,
        child: Icon(Icons.eco, size: size, color: Cura.sage.withAlpha(alpha)),
      );

  @override
  Widget build(BuildContext context) {
    // Welcome is always shown in the light theme, whatever a user picked before.
    return Theme(
      data: buildTheme(Brightness.light),
      child: Scaffold(
        backgroundColor: Cura.mint,
        body: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Cura.mint, Cura.mint, Color(0xFFE6EEC9)],
                    stops: [0, 0.62, 1],
                  ),
                ),
              ),
            ),
            Positioned(top: 70, left: -48, child: _leaf(150, -0.5, 46)),
            Positioned(top: 210, right: -52, child: _leaf(170, 0.7, 40)),
            Positioned(bottom: 90, left: -40, child: _leaf(130, 0.4, 50)),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, box) {
                  final headline = (box.maxWidth * 0.125).clamp(36.0, 50.0);
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 58,
                                      height: 58,
                                      decoration: BoxDecoration(
                                        color: Cura.tealDark,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(Icons.eco,
                                          color: Colors.white, size: 34),
                                    ),
                                    const SizedBox(width: 10),
                                    Text('CURA',
                                        style: serif(
                                            size: 50,
                                            color: Cura.tealDark,
                                            height: 1.0)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Cura.yellow,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text('PRELOVED WITH PURPOSE',
                                    style: TextStyle(
                                        fontSize: 11,
                                        letterSpacing: 1.2,
                                        fontWeight: FontWeight.w800,
                                        color: Cura.tealDark)),
                              ),
                              if (_notice != null)
                                Container(
                                  margin: const EdgeInsets.only(top: 14),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Cura.yellow,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.info_outline,
                                          size: 18, color: Cura.tealDark),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(_notice!,
                                            style: const TextStyle(
                                                color: Cura.tealDark)),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 14),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: SizedBox(
                                  width: 340,
                                  height: 230,
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        left: 2,
                                        top: 62,
                                        child: Transform.rotate(
                                            angle: -0.16,
                                            child: _tile(
                                                Icons.inventory_2_outlined,
                                                'Give\nagain')),
                                      ),
                                      Positioned(
                                        right: 2,
                                        top: 40,
                                        child: Transform.rotate(
                                            angle: 0.18,
                                            child: _tile(Icons.favorite_border,
                                                'Share\ncare')),
                                      ),
                                      Align(
                                        alignment: Alignment.topCenter,
                                        child: Container(
                                          width: 190,
                                          height: 190,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: [Cura.sage, Cura.tealDark],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                          ),
                                          child: Center(
                                            child: Container(
                                              width: 140,
                                              height: 140,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: Colors.white24,
                                                    width: 2),
                                              ),
                                              child: const Icon(Icons.eco,
                                                  color: Colors.white,
                                                  size: 84),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        left: 206,
                                        top: 150,
                                        child: Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Cura.yellow,
                                            border: Border.all(
                                                color: Cura.mint, width: 3),
                                          ),
                                          child: const Icon(Icons.favorite,
                                              size: 24, color: Cura.tealDark),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text('THE MARKETPLACE THAT GIVES BACK',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 11,
                                      letterSpacing: 1.6,
                                      fontWeight: FontWeight.w700,
                                      color: Cura.tealDark)),
                              const SizedBox(height: 6),
                              Text('Buy. Sell.',
                                  textAlign: TextAlign.center,
                                  style: serif(
                                      size: headline,
                                      color: Cura.tealDark,
                                      height: 1.02)),
                              Text('Care.',
                                  textAlign: TextAlign.center,
                                  style: serif(
                                      size: headline,
                                      color: Cura.sage,
                                      height: 1.02,
                                      style: FontStyle.italic)),
                              const SizedBox(height: 12),
                              const Text(
                                'Give your preloved items a purpose.\nEvery sale supports a verified charity you believe in.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 15,
                                    height: 1.45,
                                    color: Cura.ink),
                              ),
                              const Spacer(),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                      backgroundColor: Cura.tealDark),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const RegisterScreen()),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Get started'),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward, size: 18),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const LoginScreen()),
                                ),
                                child: const Text('I already have an account',
                                    style: TextStyle(color: Cura.ink)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
