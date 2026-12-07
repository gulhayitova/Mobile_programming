import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';

void main() {
  group('ImplicitDemo', () {
    testWidgets('box width is mid-way after 300 ms and 220 when settled',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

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

  group('Explicit and staggered', () {
    testWidgets('Forward: after 1 s of a 2 s controller the text says 50 %',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

      await tester.tap(find.text('Forward'));
      await tester.pump(); // first frame starts the ticker
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('50 %'), findsOneWidget);
    });

    testWidgets('Staggered: box is 200 wide when the animation finishes',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byKey(const Key('stagger-box'))).width, 200);
    });
  });
}