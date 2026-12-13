import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Three dots whose radius follows a sine, each shifted by i/3 of a loop.
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, {this.color = Colors.teal})
      : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var i = 0; i < 3; i++) {
      final radius = 8 + 4 * math.sin((progress.value + i / 3) * 2 * math.pi);
      final center = Offset(size.width * (i + 0.5) / 3, size.height / 2);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}