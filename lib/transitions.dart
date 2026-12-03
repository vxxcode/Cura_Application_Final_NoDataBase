import 'package:material_ui/material_ui.dart';

/// Page transition used by every route in the app (applied through
/// [ThemeData.pageTransitionsTheme], so existing `MaterialPageRoute`s pick it
/// up automatically).
///
/// The incoming page fades in while sliding a few percent from the right; the
/// page underneath drifts slightly left. Pops play in reverse.
class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder();

  static final _enterSlide = Tween<Offset>(
    begin: const Offset(0.08, 0),
    end: Offset.zero,
  );
  static final _exitSlide = Tween<Offset>(
    begin: Offset.zero,
    end: const Offset(-0.05, 0),
  );

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    final exit =
        secondaryAnimation.drive(CurveTween(curve: Curves.easeInOutCubic));

    return SlideTransition(
      position: exit.drive(_exitSlide),
      child: FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
        child: SlideTransition(
          position: enter.drive(_enterSlide),
          child: child,
        ),
      ),
    );
  }
}

/// Drop-in replacement for [IndexedStack] that keeps every tab alive (state is
/// preserved) but cross-fades and nudges the selected one into place.
class FadeIndexedStack extends StatelessWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;

  const FadeIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 240),
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          IgnorePointer(
            ignoring: i != index,
            child: ExcludeSemantics(
              excluding: i != index,
              child: AnimatedOpacity(
                opacity: i == index ? 1 : 0,
                duration: duration,
                curve: Curves.easeInOut,
                child: AnimatedSlide(
                  offset: i == index ? Offset.zero : const Offset(0, 0.02),
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  // Inside the animations so hiding a tab doesn't freeze its
                  // own fade-out; only the tab's content stops ticking.
                  child: TickerMode(enabled: i == index, child: children[i]),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
