import 'package:hive/hive.dart';

import '../../domain/repositories/search_history_repository.dart';

class HiveSearchHistoryRepository implements SearchHistoryRepository {
  const HiveSearchHistoryRepository(this._box);

  final Box<String> _box;

  @override
  Future<List<String>> getRecentSearches() async {
    return _box.values.toList().reversed.take(8).toList();
  }

  @override
  Future<void> saveSearch(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;

    final duplicateKeys = _box.keys.where(
      (key) => _box.get(key)?.toLowerCase() == normalized.toLowerCase(),
    ).toList();
    await _box.deleteAll(duplicateKeys);
    await _box.add(normalized);

    while (_box.length > 8) {
      await _box.deleteAt(0);
    }
  }

  @override
  Future<void> clearRecentSearches() => _box.clear();
}
