import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

void main() {
  // ---- P2: implicit (2 tests) ----
  group('ImplicitDemo', () {
    testWidgets('box width is mid-way after 300 ms and 220 when settled',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));
      expect(tester.getSize(find.byType(AnimatedContainer)).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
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
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value,
          closeTo(0.2, 0.001));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });
  });

  // ---- P3: explicit + staggered (2 tests) ----
  group('Explicit and staggered', () {
    testWidgets('Forward: after 1 s of a 2 s controller the text says 50 %',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));
      await tester.tap(find.text('Forward'));
      await tester.pump();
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

  // ---- P4: list + hero (2 tests) ----
  group('Hero and list', () {
    testWidgets('AnimatedList: add Item 4, then delete it', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);

      await tester.pumpAndSettle(); // let the insert finish so the button is fully visible
      await tester.tap(find.descendant(
        of: find.widgetWithText(ListTile, 'Item 4'),
        matching: find.byIcon(Icons.delete),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('Hero: tapping the first box opens the detail page',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HeroDemo()));
      await tester.tap(find.byType(Hero).first);
      await tester.pumpAndSettle();
      expect(find.text('box-0'), findsOneWidget);
    });
  });

  // ---- P5: custom (2 tests) ----
  group('Custom', () {
    test('RingPainter.shouldRepaint compares progress', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('CustomDemo runs for 1 s and paints a WavePainter',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is WavePainter),
        findsOneWidget,
      );

      // Dispose the screen so the repeating controller stops cleanly.
      await tester.pumpWidget(const SizedBox());
    });
  });
}