import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class OnboardingDemo extends StatefulWidget {
  const OnboardingDemo({super.key});

  @override
  State<OnboardingDemo> createState() => _OnboardingDemoState();
}

class _OnboardingDemoState extends State<OnboardingDemo> {
  static const _steps = [
    ('Welcome', 'Meet Motion Lab.', Icons.waving_hand),
    ('Move', 'Ten kinds of animation.', Icons.animation),
    ('Go', 'Tap Next to finish.', Icons.rocket_launch),
  ];

  int _step = 0;
  bool _reverse = false; // true when going Back: the axis flips direction

  void _go(int delta) => setState(() {
        _reverse = delta < 0;
        _step += delta;
      });

  @override
  Widget build(BuildContext context) {
    final (title, text, icon) = _steps[_step];
    return Scaffold(
      appBar: AppBar(title: const Text('Shared axis + dialog')),
      body: Column(
        children: [
          Expanded(
            child: PageTransitionSwitcher(
              reverse: _reverse,
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, primary, secondary) =>
                  SharedAxisTransition(
                animation: primary,
                secondaryAnimation: secondary,
                transitionType: SharedAxisTransitionType.horizontal,
                child: child,
              ),
              child: Center(
                key: ValueKey(_step),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 96),
                    const SizedBox(height: 16),
                    Text(title, style: Theme.of(context).textTheme.headlineMedium),
                    Text(text),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _step > 0 ? () => _go(-1) : null,
                  child: const Text('Back'),
                ),
                OutlinedButton(
                  onPressed: () => showModal<void>(
                    context: context,
                    configuration: const FadeScaleTransitionConfiguration(),
                    builder: (context) => AlertDialog(
                      title: const Text('Fade scale dialog'),
                      content: const Text('Material motion for a dialog.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Show dialog'),
                ),
                FilledButton(
                  onPressed: _step < _steps.length - 1 ? () => _go(1) : null,
                  child: const Text('Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}