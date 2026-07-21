import 'dart:io';

import 'package:alarab/features/Feed/data/repo/hive_search_history_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory temporaryDirectory;
  late Box<String> box;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'alarab_search_history_',
    );
    Hive.init(temporaryDirectory.path);
    box = await Hive.openBox<String>('recent_searches');
  });

  tearDown(() async {
    await box.close();
    await Hive.deleteFromDisk();
    await temporaryDirectory.delete(recursive: true);
  });

  test('stores unique searches in most-recent-first order', () async {
    final repository = HiveSearchHistoryRepository(box);

    await repository.saveSearch('الاقتصاد');
    await repository.saveSearch('السياسة');
    await repository.saveSearch('الاقتصاد');

    expect(await repository.getRecentSearches(), ['الاقتصاد', 'السياسة']);
  });
}
