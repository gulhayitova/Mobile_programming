import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);
  final String message;
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded(
    this.people,
    this.uuids, {
    required this.total,
    this.query = '',
  });
  final List<Person> people; // shown on screen (newest first, filtered by query)
  final Set<String> uuids; // ALL favourite uuids, for the star buttons
  final int total; // count of all favourites
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading()) {
    load();
  }

  final FavouritesDb _db;

  Future<void> load({String query = ''}) async {
    try {
      final everyone = await _db.all();
      final shown = query.isEmpty ? everyone : await _db.search(query);
      final total = await _db.count();
      if (isClosed) return;
      emit(FavouritesLoaded(
        shown,
        {for (final p in everyone) p.uuid},
        total: total,
        query: query,
      ));
    } catch (_) {
      if (!isClosed) emit(const FavouritesError('Could not read favourites.'));
    }
  }

  String get _query {
    final s = state;
    return s is FavouritesLoaded ? s.query : '';
  }

  Future<void> toggle(Person person) async {
    final s = state;
    if (s is! FavouritesLoaded) return;
    if (s.uuids.contains(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load(query: s.query);
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load(query: _query);
  }

  Future<void> updateNote(String uuid, String? note) async {
    await _db.updateNote(uuid, note);
    await load(query: _query);
  }
}
