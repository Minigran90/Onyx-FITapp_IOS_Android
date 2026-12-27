import 'package:material_ui/material_ui.dart';

/// Allows user scrolling only when the scrollable content overflows the viewport.
class ScrollIfOverflowPhysics extends ScrollPhysics {
  const ScrollIfOverflowPhysics({super.parent});

  @override
  ScrollIfOverflowPhysics applyTo(ScrollPhysics? ancestor) {
    return ScrollIfOverflowPhysics(parent: buildParent(ancestor));
  }

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) {
    if (position.maxScrollExtent <= position.minScrollExtent) {
      return false;
    }
    return super.shouldAcceptUserOffset(position);
  }
}
