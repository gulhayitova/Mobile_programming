import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'person_details_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, Settings>(
      // changing page size or nationalities reloads the list
      listenWhen: (a, b) =>
          a.pageSize != b.pageSize || !listEquals(a.nationalities, b.nationalities),
      listener: (context, _) => context.read<PeopleCubit>().load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('People'),
          actions: [
            IconButton(
              icon: const Icon(Icons.star),
              tooltip: 'Favourites',
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const FavouritesScreen())),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Settings',
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ],
        ),
        body: BlocBuilder<PeopleCubit, PeopleState>(
          builder: (context, state) => switch (state) {
            PeopleLoading() => const Center(child: CircularProgressIndicator()),
            PeopleError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<PeopleCubit>().load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            PeopleLoaded() => RefreshIndicator(
                onRefresh: () => context.read<PeopleCubit>().refresh(),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: state.people.length + 1,
                  itemBuilder: (context, i) {
                    if (i == state.people.length) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: state.loadingMore
                            ? const Center(child: CircularProgressIndicator())
                            : OutlinedButton(
                                onPressed: () => context.read<PeopleCubit>().loadMore(),
                                child: Text('Load more (${state.people.length} shown)'),
                              ),
                      );
                    }
                    final person = state.people[i];
                    return PersonTile(
                      person: person,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => PersonDetailsScreen(person: person)),
                      ),
                    );
                  },
                ),
              ),
          },
        ),
      ),
    );
  }
}
