import 'dart:typed_data';
import 'dart:io';

import 'package:al_falah/features/quran/data/mushaf_page_cache.dart';
import 'package:al_falah/features/quran/domain/mushaf_page.dart';
import 'package:al_falah/features/quran/domain/reading_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no unapproved Quran source assets are declared or bundled', () {
    final manifest = File('pubspec.yaml').readAsStringSync();
    expect(manifest, isNot(contains('assets/content/quran')));
    expect(
      Directory('assets/content/quran')
          .listSync(recursive: true)
          .where((entry) => entry is File && !entry.path.endsWith('.gitkeep')),
      isEmpty,
    );
  });

  test('page numbers stop at 1 and 604', () {
    expect(() => MushafPageNumber(0), throwsRangeError);
    expect(() => MushafPageNumber(605), throwsRangeError);
    expect(MushafPageNumber(1).previous, isNull);
    expect(MushafPageNumber(1).next, MushafPageNumber(2));
    expect(MushafPageNumber(604).next, isNull);
    expect(MushafPageNumber(604).previous, MushafPageNumber(603));
  });

  test('invalid stored progress falls back to configured start', () async {
    final store = _ProgressStore(700);
    final progress = ReadingProgress(store);
    expect(await progress.restore(MushafPageNumber(2)), MushafPageNumber(2));
    await progress.recordSuccessfulVisit(MushafPageNumber(604));
    expect(store.value, 604);
    expect(await progress.restore(MushafPageNumber(1)), MushafPageNumber(604));
  });

  test(
    'cache retains at most three pages and disposes evicted pages',
    () async {
      final source = _Source();
      final cache = MushafPageCache(source, capacity: 3);
      for (var number = 1; number <= 4; number++) {
        await cache.load(MushafPageNumber(number));
      }
      expect(cache.cachedCount, 3);
      expect(source.disposed, [1]);
      await cache.load(MushafPageNumber(2));
      expect(source.loaded, [1, 2, 3, 4]);
      await cache.close();
      expect(source.disposed.toSet(), {1, 2, 3, 4});
    },
  );

  test('closed cache disposes an in-flight result', () async {
    final source = _Source();
    final cache = MushafPageCache(source);
    final pending = cache.load(MushafPageNumber(1));
    await cache.close();
    await pending;
    expect(source.disposed, [1]);
    expect(cache.cachedCount, 0);
  });
}

class _ProgressStore implements ReadingProgressStore {
  _ProgressStore(this.value);
  int? value;
  @override
  Future<int?> readLastPage() async => value;
  @override
  Future<void> writeLastPage(int page) async => value = page;
}

class _Source implements MushafPageSource {
  final loaded = <int>[];
  final disposed = <int>[];
  @override
  MushafContentAvailability get availability =>
      MushafContentAvailability.available;

  @override
  Future<MushafPageData?> load(MushafPageNumber page) async {
    loaded.add(page.value);
    return MushafPageData(
      bytes: Uint8List(0),
      aspectRatio: 0.7,
      onDispose: () => disposed.add(page.value),
    );
  }
}
