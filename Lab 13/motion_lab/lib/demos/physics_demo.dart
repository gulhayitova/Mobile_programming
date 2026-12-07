import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

// Three controllers -> TickerProviderStateMixin (not Single...).
class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  // Spring-back after dragging the card (unbounded so it can overshoot).
  late final AnimationController _controller =
      AnimationController.unbounded(vsync: this);

  // T10: bounded controller for the falling ball (0 = top, 1 = bottom).
  late final AnimationController _drop = AnimationController(vsync: this);

  // T10: unbounded controller for the little spring bounce after landing.
  late final AnimationController _bounce =
      AnimationController.unbounded(vsync: this);

  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation =
      const AlwaysStoppedAnimation(Alignment.center);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _dragAlignment = _animation.value));

    // When gravity finishes (ball hit the ground), play a spring bounce.
    _drop.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        const spring = SpringDescription(mass: 1, stiffness: 200, damping: 6);
        // Start at 0, rest at 0, kick upward (negative) -> bounces and settles.
        _bounce.animateWith(SpringSimulation(spring, 0, 0, -6));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    _bounce.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation =
        _controller.drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _bounce.stop();
    _bounce.value = 0;
    _drop.stop();
    _drop.value = 0;
    // x(t) = 0.5 * 2.0 * t^2 -> reaches 1.0 after 1 second.
    _drop.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring and gravity')),
      body: GestureDetector(
        onPanDown: (_) => _controller.stop(),
        onPanUpdate: (details) => setState(() {
          _dragAlignment += Alignment(
            details.delta.dx / (size.width / 2),
            details.delta.dy / (size.height / 2),
          );
        }),
        onPanEnd: (details) => _runSpring(details.velocity.pixelsPerSecond, size),
        child: Stack(
          children: [
            Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FlutterLogo(size: 96),
                ),
              ),
            ),
            // The ball: top (-1) to bottom (+1), plus a small upward bounce.
            AnimatedBuilder(
              animation: Listenable.merge([_drop, _bounce]),
              builder: (context, _) {
                final lift = math.min(0.0, _bounce.value); // never below ground
                final y = -1 + 2 * _drop.value + 2 * lift;
                return Align(
                  alignment: Alignment(0.85, y),
                  child: Container(
                    width: 28,
                    height: 28,
                    margin: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.deepOrange,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
    );
  }
}