import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  Future<void> _editNote(BuildContext context, Person p) async {
    final controller = TextEditingController(text: p.note ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Note for ${p.fullName}'),
        content: TextField(controller: controller, autofocus: true, maxLength: 120),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && context.mounted) {
      context.read<FavouritesCubit>().updateNote(p.uuid, result.isEmpty ? null : result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name',
                border: OutlineInputBorder(),
              ),
              onChanged: (text) => context.read<FavouritesCubit>().load(query: text.trim()),
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) => switch (state) {
                FavouritesLoading() => const Center(child: CircularProgressIndicator()),
                FavouritesError(:final message) => Center(child: Text(message)),
                FavouritesLoaded() => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('${state.total} favourites'),
                        ),
                      ),
                      Expanded(
                        child: state.people.isEmpty
                            ? const Center(child: Text('Nothing here yet'))
                            : ListView.builder(
                                itemCount: state.people.length,
                                itemBuilder: (context, i) {
                                  final p = state.people[i];
                                  return Dismissible(
                                    key: ValueKey(p.uuid),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      color: Colors.red,
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(right: 20),
                                      child: const Icon(Icons.delete, color: Colors.white),
                                    ),
                                    onDismissed: (_) =>
                                        context.read<FavouritesCubit>().remove(p.uuid),
                                    child: PersonTile(
                                      person: p,
                                      subtitleExtra: p.note,
                                      onTap: () => _editNote(context, p),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}
