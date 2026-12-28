import 'dart:convert';
import 'dart:io';

import 'package:al_falah/features/quran/domain/reading_progress.dart';
import 'package:path_provider/path_provider.dart';

/// A local, versioned record. Temporary files are never used for restoration.
final class FileReadingProgressStore implements ReadingProgressStore {
  FileReadingProgressStore({
    Future<Directory> Function()? directoryProvider,
    Future<void> Function(File temporary, String destination)? replaceFile,
    Future<void> Function(File temporary, int page)? writeTemporary,
  }) : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory,
       _replaceFile = replaceFile ?? _rename,
       _writeTemporary = writeTemporary ?? _write;

  static const fileName = 'quran_last_read_page_v1.txt';
  static const temporaryFilePrefix = '$fileName.tmp.';

  // Isolate-local only. Dart statics are not shared with other isolates or
  // processes. Reads and writes of every instance stay in invocation order.
  // No page is cached, so one instance cannot skip a write as unchanged after
  // another instance has replaced the record.
  static Future<void> _operations = Future.value();
  static int _temporarySequence = 0;

  final Future<Directory> Function() _directoryProvider;
  final Future<void> Function(File temporary, String destination) _replaceFile;
  final Future<void> Function(File temporary, int page) _writeTemporary;

  static Future<T> _ordered<T>(Future<T> Function() operation) {
    final result = _operations.then((_) => operation());
    _operations = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  static Future<void> _rename(File temporary, String destination) async {
    await temporary.rename(destination);
  }

  static Future<void> _write(File temporary, int page) async {
    await temporary.writeAsString('$page', flush: true);
  }

  Future<Directory> _directory() async {
    try {
      return await _directoryProvider();
    } catch (error) {
      throw ReadingProgressIoException('locate', error);
    }
  }

  @override
  Future<int?> readLastPage() => _ordered(_readLastPage);

  Future<int?> _readLastPage() async {
    final directory = await _directory();
    final file = File('${directory.path}${Platform.pathSeparator}$fileName');
    try {
      final type = (await file.stat()).type;
      if (type == FileSystemEntityType.notFound) return null;
      if (type != FileSystemEntityType.file) {
        throw const FileSystemException('Progress record is not a file');
      }
      final raw = utf8.decode(await file.readAsBytes(), allowMalformed: true);
      final page = int.tryParse(raw);
      return page != null && page >= 1 && page <= 604 ? page : null;
    } on FileSystemException catch (error) {
      throw ReadingProgressIoException('read', error);
    }
  }

  @override
  Future<void> writeLastPage(int page) async {
    RangeError.checkValueInInterval(page, 1, 604, 'page');
    await _ordered(() => _writeLastPage(page));
  }

  Future<File> _newTemporary(Directory directory) async {
    // The sequence makes reservations in this isolate distinct even when the
    // clock does not advance. pid and time separate other processes; exclusive
    // creation refuses a name another isolate already reserved.
    final nonce =
        '${pid}_${_temporarySequence++}_${DateTime.now().microsecondsSinceEpoch}';
    for (var attempt = 0; attempt < 100; attempt++) {
      final file = File(
        '${directory.path}${Platform.pathSeparator}$temporaryFilePrefix${nonce}_$attempt',
      );
      try {
        return await file.create(exclusive: true);
      } on PathExistsException {
        // A stale file or another isolate owns this name. Never reuse it.
      }
    }
    throw const FileSystemException(
      'Could not reserve progress temporary file',
    );
  }

  Future<void> _writeLastPage(int page) async {
    final directory = await _directory();
    final destination = '${directory.path}${Platform.pathSeparator}$fileName';
    File? temporary;
    try {
      // Re-read on the isolate queue. An earlier result from this instance is
      // not a reason to skip; another instance may have replaced the record.
      if (await _readLastPage() == page) return;
      await directory.create(recursive: true);
      temporary = await _newTemporary(directory);
      await _writeTemporary(temporary, page);
      await _replaceFile(temporary, destination);
    } catch (error) {
      // Only this operation's reserved file may be cleaned up.
      await _deleteReserved(temporary);
      if (error is ReadingProgressIoException) rethrow;
      throw ReadingProgressIoException('write', error);
    }
  }

  static Future<void> _deleteReserved(File? temporary) async {
    if (temporary == null) return;
    try {
      if (await temporary.exists()) await temporary.delete();
    } catch (_) {
      // Best-effort. A leftover temporary file is ignored on restore and is
      // never reused, because the next reservation uses a new name.
    }
  }
}

final class ReadingProgressIoException implements Exception {
  const ReadingProgressIoException(this.operation, this.cause);

  final String operation;
  final Object cause;

  @override
  String toString() => 'ReadingProgressIoException($operation)';
}
