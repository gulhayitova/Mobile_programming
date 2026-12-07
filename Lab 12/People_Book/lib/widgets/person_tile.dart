import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class FavouriteStar extends StatelessWidget {
  const FavouriteStar({super.key, required this.person});
  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final isFav = state is FavouritesLoaded && state.uuids.contains(person.uuid);
        return IconButton(
          icon: Icon(isFav ? Icons.star : Icons.star_border,
              color: isFav ? Colors.amber : null),
          onPressed: () => context.read<FavouritesCubit>().toggle(person),
        );
      },
    );
  }
}

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person, required this.onTap, this.subtitleExtra});
  final Person person;
  final VoidCallback onTap;
  final String? subtitleExtra;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              const SizedBox(width: 48, height: 48, child: Icon(Icons.person)),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text(
        '${person.city}, ${person.country} · ${person.nat}'
        '${subtitleExtra == null ? '' : '\n$subtitleExtra'}',
      ),
      isThreeLine: subtitleExtra != null,
      trailing: FavouriteStar(person: person),
      onTap: onTap,
    );
  }
}
