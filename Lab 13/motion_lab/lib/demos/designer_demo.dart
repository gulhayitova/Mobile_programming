import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

// CHANGE THESE two paths to the files you downloaded.
const kLottieAsset = 'assets/lottie/heart.json';
const kRiveAsset = 'assets/rive/animation.riv';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;

  SMIInput<bool>? _riveInput; // a bool or a trigger of the state machine

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  // T18: first tap plays forward, second tap plays in reverse.
  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward();
    } else {
      _lottie.reverse();
    }
  }

  // T19: attach a state machine controller and look up one input.
  void _onRiveInit(Artboard artboard) {
    if (artboard.stateMachines.isEmpty) return;
    final controller = StateMachineController.fromArtboard(
      artboard,
      artboard.stateMachines.first.name,
    );
    if (controller == null) return;
    artboard.addController(controller);

    for (final input in controller.inputs) {
      debugPrint('Rive input: ${input.name} (${input.runtimeType})');
      if (_riveInput == null && (input is SMIBool || input is SMITrigger)) {
        _riveInput = controller.findInput<bool>(input.name);
      }
    }
  }

  void _pressRiveInput() {
    final input = _riveInput;
    if (input is SMITrigger) {
      input.fire();
    } else if (input is SMIBool) {
      input.value = !input.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie like button (tap the heart)'),
          GestureDetector(
            onTap: _toggleLike,
            child: Lottie.asset(
              kLottieAsset,
              controller: _lottie,
              height: 160,
              onLoaded: (composition) => _lottie.duration = composition.duration,
            ),
          ),
          Center(child: Text(_liked ? 'Liked' : 'Not liked')),
          const SizedBox(height: 24),
          const Text('Rive state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              kRiveAsset,
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          FilledButton(
            onPressed: _pressRiveInput,
            child: const Text('Drive Rive input'),
          ),
        ],
      ),
    );
  }
}