import 'package:flutter/material.dart';

class _Item {
  const _Item(this.name, this.note);
  final String name;
  final String note;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  static const _duration = Duration(milliseconds: 300);

  final _listKey = GlobalKey<AnimatedListState>();
  final _field = TextEditingController();
  final _items = <_Item>[
    const _Item('Milk', '2 litres'),
    const _Item('Bread', 'whole wheat'),
    const _Item('Rice', '1 kg'),
  ];
  bool _clearing = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  // 1. New item slides in from the right.
  void _add() {
    final name = _field.text.trim();
    if (name.isEmpty) return;
    _field.clear();
    _items.insert(0, _Item(name, 'just added')); // data first...
    _listKey.currentState!.insertItem(0, duration: _duration); // ...then list
    setState(() {}); // refresh the counter / empty message
  }

  // 2. Removed row fades and shrinks, still showing its own name.
  void _removeAt(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _row(removed, animation, removing: true),
      duration: _duration,
    );
    setState(() {});
  }

  // 3. Clear all: one row at a time, ~80 ms apart.
  Future<void> _clearAll() async {
    if (_clearing) return;
    _clearing = true;
    while (_items.isNotEmpty) {
      _removeAt(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (!mounted) return;
    }
    _clearing = false;
  }

  Widget _row(_Item item, Animation<double> animation, {bool removing = false}) {
    final card = Card(
      child: ListTile(
        leading: const Icon(Icons.shopping_basket_outlined),
        title: Text(item.name),
        subtitle: Text(item.note),
        trailing: removing
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  final i = _items.indexOf(item);
                  if (i >= 0) _removeAt(i);
                },
              ),
      ),
    );

    if (removing) {
      return SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(opacity: animation, child: card),
      );
    }
    return SizeTransition(
      sizeFactor: animation,
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeOut)),
        ),
        child: card,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _items.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          TextButton(onPressed: _clearAll, child: const Text('Clear all')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _field,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                AnimatedList(
                  key: _listKey,
                  initialItemCount: _items.length,
                  itemBuilder: (context, index, animation) =>
                      _row(_items[index], animation),
                ),
                if (_items.isEmpty)
                  const IgnorePointer(
                    child: Center(child: Text('Your list is empty')),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.primary),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count ${count == 1 ? 'item' : 'items'}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}