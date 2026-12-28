import 'dart:async';
import 'dart:io';

import 'package:al_falah/features/quran/data/file_reading_progress_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;

  setUp(
    () async => directory = await Directory.systemTemp.createTemp('progress'),
  );
  tearDown(() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  File record() => File(
    '${directory.path}${Platform.pathSeparator}${FileReadingProgressStore.fileName}',
  );
  File foreignTemporary() => File(
    '${directory.path}${Platform.pathSeparator}${FileReadingProgressStore.temporaryFilePrefix}foreign',
  );
  FileReadingProgressStore store({
    Future<void> Function(File, String)? replaceFile,
    Future<void> Function(File, int)? writeTemporary,
  }) => FileReadingProgressStore(
    directoryProvider: () async => directory,
    replaceFile: replaceFile,
    writeTemporary: writeTemporary,
  );

  test(
    'first launch has no page and a new instance restores saved bounds',
    () async {
      expect(await store().readLastPage(), isNull);
      await store().writeLastPage(1);
      expect(await store().readLastPage(), 1);
      await store().writeLastPage(604);
      expect(await store().readLastPage(), 604);
    },
  );

  test('replaces saved progress twice across launches', () async {
    await store().writeLastPage(12);
    expect(await store().readLastPage(), 12);
    await store().writeLastPage(30);
    expect(await store().readLastPage(), 30);
    await store().writeLastPage(80);
    expect(await store().readLastPage(), 80);
    expect(await record().readAsString(), '80');
  });

  test('rejects invalid writes and treats bad records as absent', () async {
    for (final page in [0, 605]) {
      expect(() => store().writeLastPage(page), throwsRangeError);
      await record().writeAsString('$page');
      expect(await store().readLastPage(), isNull);
    }
    for (final raw in ['', 'not a page', '1.5']) {
      await record().writeAsString(raw);
      expect(await store().readLastPage(), isNull);
    }
    await record().writeAsBytes([0xff]);
    expect(await store().readLastPage(), isNull);
  });

  test('same page skips a replacement', () async {
    await store().writeLastPage(42);
    var replacements = 0;
    final next = store(
      replaceFile: (file, destination) async {
        replacements++;
        await file.rename(destination);
      },
    );
    await next.writeLastPage(42);
    await next.writeLastPage(42);
    expect(replacements, 0);
  });

  test('a temporary write failure preserves the prior page', () async {
    await store().writeLastPage(8);
    File? prepared;
    final failing = store(
      writeTemporary: (file, _) async {
        prepared = file;
        throw const FileSystemException('blocked');
      },
    );
    await expectLater(
      failing.writeLastPage(9),
      throwsA(isA<ReadingProgressIoException>()),
    );
    expect(await record().readAsString(), '8');
    expect(await prepared!.exists(), isFalse);
  });

  test('a failed replacement preserves the prior page', () async {
    await store().writeLastPage(8);
    final failing = store(
      replaceFile: (_, _) async => throw const FileSystemException('blocked'),
    );
    await expectLater(
      failing.writeLastPage(9),
      throwsA(isA<ReadingProgressIoException>()),
    );
    expect(await record().readAsString(), '8');
    final leftovers = directory.listSync().where(
      (entry) =>
          entry.path.contains(FileReadingProgressStore.temporaryFilePrefix),
    );
    expect(leftovers, isEmpty);
  });

  test(
    'an interrupted temporary write is ignored and replaced safely',
    () async {
      await store().writeLastPage(8);
      await foreignTemporary().writeAsString('9');
      expect(await store().readLastPage(), 8);
      await store().writeLastPage(10);
      expect(await store().readLastPage(), 10);
      expect(await foreignTemporary().readAsString(), '9');
    },
  );

  test('a location failure is distinct from missing progress', () async {
    final failing = FileReadingProgressStore(
      directoryProvider: () async => throw const FileSystemException('blocked'),
    );
    await expectLater(
      failing.readLastPage(),
      throwsA(isA<ReadingProgressIoException>()),
    );
    await expectLater(
      failing.writeLastPage(4),
      throwsA(isA<ReadingProgressIoException>()),
    );
  });

  test('a file read failure is distinct from missing progress', () async {
    await Directory(record().path).create();
    await expectLater(
      store().readLastPage(),
      throwsA(isA<ReadingProgressIoException>()),
    );
  });

  test('two instances serialize concurrent writes to one directory', () async {
    final firstStarted = Completer<void>();
    final releaseFirst = Completer<void>();
    final paths = <String>[];
    final first = store(
      replaceFile: (file, destination) async {
        paths.add(file.path);
        firstStarted.complete();
        await releaseFirst.future;
        await file.rename(destination);
      },
    );
    final second = store(
      replaceFile: (file, destination) async {
        paths.add(file.path);
        await file.rename(destination);
      },
    );
    final firstWrite = first.writeLastPage(10);
    await firstStarted.future;
    final secondWrite = second.writeLastPage(20);
    expect(paths.length, 1);
    releaseFirst.complete();
    await Future.wait([firstWrite, secondWrite]);
    expect(paths.toSet().length, 2);
    expect(await store().readLastPage(), 20);
  });

  test(
    'two instances replace an existing record in invocation order',
    () async {
      await store().writeLastPage(5);
      final first = store();
      final second = store();
      await Future.wait([first.writeLastPage(10), second.writeLastPage(20)]);
      expect(await record().readAsString(), '20');
    },
  );

  test('an old instance does not skip a write after another instance changes the record', () async {
    final first = store();
    final second = store();
    await first.writeLastPage(11);
    expect(await first.readLastPage(), 11);
    await second.writeLastPage(12);
    await first.writeLastPage(11);
    expect(await second.readLastPage(), 11);
  });

  test('failed write cleans only its own temporary file', () async {
    await store().writeLastPage(8);
    await foreignTemporary().writeAsString('foreign operation');
    File? failedTemporary;
    final failing = store(
      replaceFile: (file, _) async {
        failedTemporary = file;
        throw const FileSystemException('blocked');
      },
    );
    await expectLater(
      failing.writeLastPage(9),
      throwsA(isA<ReadingProgressIoException>()),
    );
    expect(await record().readAsString(), '8');
    expect(await foreignTemporary().readAsString(), 'foreign operation');
    expect(await failedTemporary!.exists(), isFalse);
  });

  test('back-to-back instances reserve distinct temporary files', () async {
    final paths = <String>[];
    Future<void> capture(File file, String destination) async {
      paths.add(file.path);
      await file.rename(destination);
    }

    final first = store(replaceFile: capture);
    final second = store(replaceFile: capture);
    await first.writeLastPage(3);
    await second.writeLastPage(4);
    expect(paths, hasLength(2));
    expect(paths.toSet(), hasLength(2));
    expect(
      paths.every(
        (path) => path.contains(FileReadingProgressStore.temporaryFilePrefix),
      ),
      isTrue,
    );
    expect(await record().readAsString(), '4');
  });

  test('rapid writes leave the last requested page on disk', () async {
    final first = store();
    final second = store();
    final writes = <Future<void>>[];
    for (var page = 1; page <= 40; page++) {
      writes.add((page.isEven ? first : second).writeLastPage(page));
    }
    await Future.wait(writes);
    expect(await store().readLastPage(), 40);
  });

  test('a failed write does not block a later instance', () async {
    await store().writeLastPage(8);
    final failing = store(
      replaceFile: (_, _) async => throw const FileSystemException('blocked'),
    );
    final failed = failing.writeLastPage(9);
    final later = store().writeLastPage(10);
    await expectLater(failed, throwsA(isA<ReadingProgressIoException>()));
    await later;
    expect(await record().readAsString(), '10');
  });
}
