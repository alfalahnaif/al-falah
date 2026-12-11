import 'dart:async';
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
    await cache.close();
    await pending;
    expect(source.disposed, [1]);
    expect(cache.cachedCount, 0);
  });

  test(
    'out-of-order preloads cannot evict a mounted or focused page',
    () async {
      final source = _DelayedSource();
      final cache = MushafPageCache(source);
      cache.focus(MushafPageNumber(2));
      final second = cache.load(MushafPageNumber(2));
      source.complete(2);
      final secondImage = (await second)!;
      cache.retain(MushafPageNumber(2), secondImage);

      final first = cache.load(MushafPageNumber(1));
      final third = cache.load(MushafPageNumber(3));
      cache.focus(MushafPageNumber(4));
      final fourth = cache.load(MushafPageNumber(4));
      source.complete(1);
      expect(await first, isNull);
      source.complete(4);
      final fourthImage = (await fourth)!;
      cache.retain(MushafPageNumber(4), fourthImage);
      source.complete(3);
      expect(await third, isNotNull);
      expect(cache.cachedCount, 3);
      expect(source.disposed, [1]);

      final fifth = cache.load(MushafPageNumber(5));
      source.complete(5);
      expect(await fifth, isNotNull);
      expect(cache.cachedCount, 3);
      expect(source.disposed, [1, 3]);
      cache.release(secondImage);
      expect(source.disposed, [1, 3, 2]);
      cache.release(fourthImage);
      await cache.close();
      expect(source.disposed.toSet(), {1, 2, 3, 4, 5});
      expect(source.disposed.length, 5);
    },
  );

  test('rapid focus changes discard stale pending results', () async {
    final source = _DelayedSource();
    final cache = MushafPageCache(source);
    cache.focus(MushafPageNumber(1));
    final first = cache.load(MushafPageNumber(1));
    cache.focus(MushafPageNumber(2));
    final second = cache.load(MushafPageNumber(2));
    cache.focus(MushafPageNumber(3));
    final third = cache.load(MushafPageNumber(3));
    cache.focus(MushafPageNumber(4));
    final fourth = cache.load(MushafPageNumber(4));

    source.complete(3);
    expect(await third, isNotNull);
    source.complete(1);
    source.complete(2);
    expect(await first, isNull);
    expect(await second, isNull);
    source.complete(4);
    expect(await fourth, isNotNull);
    expect(cache.cachedCount, 2);
    expect(source.disposed, [1, 2]);
    await cache.close();
    expect(source.disposed.toSet(), {1, 2, 3, 4});
    expect(source.disposed.length, 4);
  });

  test('closure releases late results once', () async {
    final source = _DelayedSource();
    final cache = MushafPageCache(source);
    final pending = cache.load(MushafPageNumber(1));
    await cache.close();
    source.complete(1);
    expect(await pending, isNull);
    await cache.close();
    expect(source.disposed, [1]);
  });

  test('close waits for the final release of a retained page', () async {
    final source = _Source();
    final cache = MushafPageCache(source);
    final image = (await cache.load(MushafPageNumber(1)))!;
    cache.retain(MushafPageNumber(1), image);
    cache.retain(MushafPageNumber(1), image);

    await cache.close();
    expect(cache.cachedCount, 1);
    expect(source.disposed, isEmpty);
    cache.release(image);
    expect(source.disposed, isEmpty);
    cache.release(image);
    expect(cache.cachedCount, 0);
    expect(source.disposed, [1]);
    await cache.close();
    expect(source.disposed, [1]);
  });

  test('close releases idle pages but preserves retained resources', () async {
    final source = _Source();
    final cache = MushafPageCache(source);
    await cache.load(MushafPageNumber(1));
    final second = (await cache.load(MushafPageNumber(2)))!;
    await cache.load(MushafPageNumber(3));
    cache.retain(MushafPageNumber(2), second);

    await cache.close();
    expect(source.disposed, [1, 3]);
    expect(cache.cachedCount, 1);
    cache.release(second);
    expect(source.disposed, [1, 3, 2]);
    expect(source.disposed.toSet().length, 3);
    expect(cache.cachedCount, 0);
  });

  test(
    'focused load waits for a protected slot without cache growth',
    () async {
      final source = _DelayedSource();
      final cache = MushafPageCache(source, capacity: 1);
      cache.focus(MushafPageNumber(1));
      final first = cache.load(MushafPageNumber(1));
      source.complete(1);
      final firstImage = (await first)!;
      cache.retain(MushafPageNumber(1), firstImage);

      cache.focus(MushafPageNumber(2));
      final second = cache.load(MushafPageNumber(2));
      var secondCompleted = false;
      unawaited(
        second.then((_) {
          secondCompleted = true;
        }),
      );
      source.complete(2);
      await Future<void>.delayed(Duration.zero);
      expect(secondCompleted, isFalse);
      expect(cache.cachedCount, 1);
      expect(source.disposed, isEmpty);

      cache.release(firstImage);
      final secondImage = (await second)!;
      expect(secondCompleted, isTrue);
      expect(cache.cachedCount, 1);
      expect(source.disposed, [1]);
      cache.retain(MushafPageNumber(2), secondImage);

      final speculative = cache.load(MushafPageNumber(3));
      source.complete(3);
      expect(await speculative, isNull);
      expect(source.disposed, [1, 3]);
      expect(cache.cachedCount, 1);
      await cache.close();
      expect(source.disposed, [1, 3]);
      cache.release(secondImage);
      expect(source.disposed, [1, 3, 2]);
    },
  );

  test('close preserves a retained page and disposes a late result', () async {
    final source = _DelayedSource();
    final cache = MushafPageCache(source);
    cache.focus(MushafPageNumber(1));
    final first = cache.load(MushafPageNumber(1));
    source.complete(1);
    final image = (await first)!;
    cache.retain(MushafPageNumber(1), image);
    final pending = cache.load(MushafPageNumber(2));

    await cache.close();
    expect(source.disposed, isEmpty);
    source.complete(2);
    expect(await pending, isNull);
    expect(source.disposed, [2]);
    cache.release(image);
    expect(source.disposed, [2, 1]);
    expect(source.disposed.toSet().length, 2);
    expect(cache.cachedCount, 0);
  });

  test('close wakes a focused result waiting for a protected slot', () async {
    final source = _DelayedSource();
    final cache = MushafPageCache(source, capacity: 1);
    cache.focus(MushafPageNumber(1));
    final first = cache.load(MushafPageNumber(1));
    source.complete(1);
    final image = (await first)!;
    cache.retain(MushafPageNumber(1), image);
    cache.focus(MushafPageNumber(2));
    final pending = cache.load(MushafPageNumber(2));
    source.complete(2);
    await Future<void>.delayed(Duration.zero);
    expect(source.disposed, isEmpty);

    await cache.close();
    expect(await pending, isNull);
    expect(source.disposed, [2]);
    cache.release(image);
    expect(source.disposed, [2, 1]);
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

class _DelayedSource implements MushafPageSource {
  final pending = <int, Completer<MushafPageData?>>{};
  final disposed = <int>[];

  @override
  MushafContentAvailability get availability =>
      MushafContentAvailability.available;

  @override
  Future<MushafPageData?> load(MushafPageNumber page) =>
      (pending[page.value] = Completer<MushafPageData?>()).future;

  void complete(int page) => pending[page]!.complete(
    MushafPageData(
      bytes: Uint8List(0),
      aspectRatio: 0.7,
      onDispose: () => disposed.add(page),
    ),
  );
}
