import 'package:flutter/material.dart';
import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();

  double _ring = 0.75; // animates 0 -> 0.75 on first build

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom animation')),
      body: Stack(
        children: [
          CustomPaint(
            painter: WavePainter(_controller, Colors.teal.shade100),
            child: const SizedBox.expand(),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // T16: progress ring
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: _ring),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => SizedBox(
                    width: 140,
                    height: 140,
                    child: CustomPaint(
                      painter: RingPainter(value),
                      child: Center(
                        child: Text(
                          '${(value * 100).round()}%',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () =>
                      setState(() => _ring = _ring == 0.75 ? 0.25 : 0.75),
                  child: const Text('Animate ring'),
                ),
                const SizedBox(height: 32),
                // T17: loading dots on the same repeating controller
                SizedBox(
                  width: 90,
                  height: 30,
                  child: CustomPaint(painter: DotsPainter(_controller)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}