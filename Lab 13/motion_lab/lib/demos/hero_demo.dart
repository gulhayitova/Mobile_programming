import 'package:flutter/material.dart';

const _boxRadius = BorderRadius.all(Radius.circular(16));
const _labelStyle = TextStyle(
  color: Colors.white,
  fontSize: 16,
  fontWeight: FontWeight.w600,
);

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HeroDetail(index: i, color: color),
              )),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Box hero: ClipRRect with the SAME radius on both routes.
                  Hero(
                    tag: 'box-$i',
                    child: ClipRRect(
                      borderRadius: _boxRadius,
                      child: Container(color: color),
                    ),
                  ),
                  // Label hero: transparent Material keeps the text style in flight.
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Hero(
                        tag: 'title-$i',
                        child: Material(
                          color: Colors.transparent,
                          child: Text('Box ${i + 1}', style: _labelStyle),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({super.key, required this.index, required this.color});

  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('box-$index')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'box-$index',
              child: ClipRRect(
                borderRadius: _boxRadius,
                child: Container(
                  height: 300,
                  width: double.infinity,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Hero(
              tag: 'title-$index',
              child: Material(
                color: Colors.transparent,
                child: Text(
                  'Box ${index + 1}',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Same tag on two routes: Flutter flies the widget between them.'),
          ],
        ),
      ),
    );
  }
}