import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.count,
    this.query = '',
  });

  final List<Person> people;
  final Set<String> uuids;
  final int count;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;
  String _query = '';

  Future<void> load() async {
    final allPeople = await _db.all();
    final total = await _db.count();
    final visible = _query.trim().isEmpty
        ? allPeople
        : await _db.search(_query);
    if (isClosed) return;
    emit(
      FavouritesLoaded(
        people: visible,
        uuids: allPeople.map((p) => p.uuid).toSet(),
        count: total,
        query: _query,
      ),
    );
  }

  Future<void> search(String text) async {
    _query = text;
    await load();
  }

  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> updateNote(String uuid, String? note) async {
    await _db.updateNote(uuid, note);
    await load();
  }
}
