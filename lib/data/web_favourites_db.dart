import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/person.dart';
import 'favourites_db.dart';

/// Fallback store used only when previewing in Chrome (Flutter Web),
/// where native Android/iOS sqflite is unavailable.
class WebFavouritesDb implements FavouritesDb {
  WebFavouritesDb(this._prefs);

  final SharedPreferences _prefs;
  static const _kWebRows = 'web_favourites_rows';

  List<Map<String, Object?>> _readRows() {
    final raw = _prefs.getString(_kWebRows);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Map<String, Object?>.from(item as Map))
        .toList();
  }

  Future<void> _writeRows(List<Map<String, Object?>> rows) async {
    await _prefs.setString(_kWebRows, jsonEncode(rows));
  }

  @override
  Future<void> add(Person person, {int? savedAt}) async {
    final rows = _readRows()..removeWhere((r) => r['uuid'] == person.uuid);
    rows.add({
      ...person.toMap(),
      'saved_at': savedAt ?? DateTime.now().millisecondsSinceEpoch,
    });
    await _writeRows(rows);
  }

  @override
  Future<List<Person>> all() async {
    final rows = _readRows()
      ..sort((a, b) => (b['saved_at'] as int).compareTo(a['saved_at'] as int));
    return rows.map(Person.fromMap).toList();
  }

  @override
  Future<bool> isFavourite(String uuid) async {
    return _readRows().any((r) => r['uuid'] == uuid);
  }

  @override
  Future<int> count() async => _readRows().length;

  @override
  Future<List<Person>> search(String text) async {
    final q = text.trim().toLowerCase();
    if (q.isEmpty) return all();
    final allPeople = await all();
    return allPeople
        .where(
          (p) =>
              p.firstName.toLowerCase().contains(q) ||
              p.lastName.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Future<void> updateNote(String uuid, String? note) async {
    final cleaned = (note == null || note.trim().isEmpty) ? null : note.trim();
    final rows = _readRows();
    for (final row in rows) {
      if (row['uuid'] == uuid) {
        row['note'] = cleaned;
      }
    }
    await _writeRows(rows);
  }

  @override
  Future<void> remove(String uuid) async {
    final rows = _readRows()..removeWhere((r) => r['uuid'] == uuid);
    await _writeRows(rows);
  }

  @override
  Future<void> close() async {}
}
