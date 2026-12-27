import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Horizontal slide + fade — mirrors Android `AppNavigation` tween (~600ms).
CustomTransitionPage<T> slideFadePage<T>({
  required LocalKey key,
  required Widget child,
  bool fromRight = true,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final begin = Offset(fromRight ? 0.2 : -0.2, 0);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: begin, end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}
