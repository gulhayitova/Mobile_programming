import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: _big ? 220 : 100,
                height: _big ? 220 : 100,
                decoration: BoxDecoration(
                  color: _big ? Colors.teal : Colors.orange,
                  borderRadius: BorderRadius.circular(_big ? 48 : 8),
                ),
              ),
              const SizedBox(height: 24),
              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: const Text('Hello, motion!'),
              ),

              // T4: three more implicit widgets driven by the same _big flag.
              const SizedBox(height: 16),
              AnimatedPadding(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutBack, // overshoots, then settles back
                padding: EdgeInsets.all(_big ? 32 : 8),
                child: Container(width: 24, height: 24, color: Colors.indigo),
              ),
              SizedBox(
                width: 240,
                height: 40,
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                  alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(width: 24, height: 24, color: Colors.pink),
                ),
              ),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 400),
                style: TextStyle(
                  fontSize: _big ? 28 : 14,
                  fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                  color: _big ? Colors.teal : Colors.black54,
                ),
                child: const Text('Styled text'),
              ),

              // T5: a counter in an AnimatedSwitcher.
              const SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    // The key tells the switcher "this is a different child".
                    // Without it, Text -> Text looks like the same widget
                    // type, so nothing animates (the number just changes).
                    child: Text(
                      '$_count',
                      key: ValueKey(_count),
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filledTonal(
                    key: const Key('counter-button'),
                    onPressed: () => setState(() => _count++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}