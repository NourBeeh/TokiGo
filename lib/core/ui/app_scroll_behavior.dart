import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class AppScrollPhysics extends BouncingScrollPhysics {
  const AppScrollPhysics({super.parent})
    : super(decelerationRate: ScrollDecelerationRate.fast);

  @override
  // Fast BouncingScrollPhysics doubles this threshold; keep light flicks
  // responsive across the feed and horizontal card rails.
  double get minFlingVelocity => kMinFlingVelocity;

  @override
  AppScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      AppScrollPhysics(parent: buildParent(ancestor));
}

class AppScrollBehavior extends ScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const AppScrollPhysics(
        parent: RangeMaintainingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
      );

  @override
  Set<PointerDeviceKind> get dragDevices => <PointerDeviceKind>{
    ...super.dragDevices,
    PointerDeviceKind.mouse,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
