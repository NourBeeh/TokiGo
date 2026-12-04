import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tokigo/core/ui/app_scroll_behavior.dart';

void main() {
  test('fast scroll physics accepts lighter flicks', () {
    const AppScrollPhysics physics = AppScrollPhysics();
    const BouncingScrollPhysics standardFastPhysics = BouncingScrollPhysics(
      decelerationRate: ScrollDecelerationRate.fast,
    );

    expect(physics.decelerationRate, ScrollDecelerationRate.fast);
    expect(physics.minFlingVelocity, kMinFlingVelocity);
    expect(
      physics.minFlingVelocity,
      lessThan(standardFastPhysics.minFlingVelocity),
    );
    expect(physics.dragStartDistanceMotionThreshold, 3.5);
  });

  testWidgets('the app scroll behavior is applied to regular scroll views', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const AppScrollBehavior(),
        home: Scaffold(
          body: ListView.builder(
            itemCount: 20,
            itemBuilder: (BuildContext context, int index) =>
                Text('Item $index'),
          ),
        ),
      ),
    );

    final ScrollableState scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    final ScrollPhysics physics = scrollable.position.physics;
    ScrollPhysics? configuredPhysics = physics;
    while (configuredPhysics != null &&
        configuredPhysics is! AppScrollPhysics) {
      configuredPhysics = configuredPhysics.parent;
    }

    expect(configuredPhysics, isA<AppScrollPhysics>());
    expect(physics.minFlingVelocity, kMinFlingVelocity);
  });
}
