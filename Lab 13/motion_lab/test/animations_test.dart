import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/implicit_demo.dart';

void main() {
  group('ImplicitDemo', () {
    testWidgets('box width is mid-way after 300 ms and 220 when settled',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

      // Before the tap: 100 wide.
      expect(tester.getSize(find.byType(AnimatedContainer)).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // build the frame that starts the animation
      await tester.pump(const Duration(milliseconds: 300));

      final mid = tester.getSize(find.byType(AnimatedContainer)).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)).width, 220);
    });

    testWidgets('FadeTransition inside AnimatedOpacity reaches 1.0',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

      final fadeFinder = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fadeFinder).opacity.value,
          closeTo(0.2, 0.001));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(tester.widget<FadeTransition>(fadeFinder).opacity.value, 1.0);
    });
  });
}