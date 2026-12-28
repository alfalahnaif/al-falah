import 'dart:typed_data';
import 'dart:async';

import 'package:al_falah/app/app.dart';
import 'package:al_falah/core/localization/app_strings.dart';
import 'package:al_falah/features/quran/domain/mushaf_page.dart';
import 'package:al_falah/features/quran/domain/reading_progress.dart';
import 'package:al_falah/features/quran/presentation/mushaf_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures/task014_reader_harness.dart' show task014FixtureImageBytes;

void main() {
  testWidgets('production Quran tab keeps unavailable content honest', (
    tester,
  ) async {
    await tester.pumpWidget(const AlFalahApp());
    await tester.tap(find.text(AppStrings.quranTab).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(AppStrings.contentUnavailable), findsOneWidget);
    expect(find.byType(MushafReader), findsNothing);
  });

  testWidgets('restores page 2 and navigates back to page 1 within bounds', (
    tester,
  ) async {
    final bytes = await _paintedFixture();
    final source = _Source(bytes);
    final store = _Store(2);
    await tester.pumpWidget(_app(source, store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 2 من 604'), findsOneWidget);
    await tester.tap(find.byTooltip('الصفحة السابقة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 1 من 604'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('الصفحة السابقة'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(store.value, 1);
  });

  testWidgets('page 604 disables next and returns to page 603', (tester) async {
    await tester.pumpWidget(
      _app(_Source(await _paintedFixture()), _Store(null), initialPage: 604),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 604 من 604'), findsOneWidget);
    final next = find.ancestor(
      of: find.byTooltip('الصفحة التالية'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(next).onPressed, isNull);
    await tester.tap(find.byTooltip('الصفحة السابقة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 603 من 604'), findsOneWidget);
  });

  testWidgets('rightward RTL swipe advances from page 1 to page 2', (
    tester,
  ) async {
    final bytes = await _paintedFixture();
    await tester.pumpWidget(_app(_Source(bytes), _Store(null)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.drag(find.byType(PageView), const Offset(550, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 2 من 604'), findsOneWidget);
  });

  testWidgets('two-finger pinch increases page scale', (tester) async {
    await tester.pumpWidget(
      _app(_Source(await _paintedFixture()), _Store(null)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final target = find.byType(InteractiveViewer).first;
    final center = tester.getCenter(target);
    final first = await tester.startGesture(center + const Offset(-20, 0));
    final second = await tester.startGesture(center + const Offset(20, 0));
    await first.moveTo(center + const Offset(-80, 0));
    await second.moveTo(center + const Offset(80, 0));
    await tester.pump();
    final viewer = tester.widget<InteractiveViewer>(target);
    expect(
      viewer.transformationController!.value.getMaxScaleOnAxis(),
      greaterThan(1.1),
    );
    await first.up();
    await second.up();
  });

  testWidgets('zoomed pan cannot turn the page', (tester) async {
    final bytes = await _paintedFixture();
    await tester.pumpWidget(_app(_Source(bytes), _Store(null)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer).first,
    );
    viewer.transformationController!.value = Matrix4.diagonal3Values(2, 2, 1);
    await tester.pump();
    expect(
      tester.widget<PageView>(find.byType(PageView)).physics,
      isA<NeverScrollableScrollPhysics>(),
    );
    await tester.drag(
      find.byType(InteractiveViewer).first,
      const Offset(300, 0),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 1 من 604'), findsOneWidget);
    await tester.tap(find.byTooltip('الصفحة التالية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 2 من 604'), findsOneWidget);
    expect(viewer.transformationController!.value.getMaxScaleOnAxis(), 1);
  });

  testWidgets('loading, unavailable, and error states remain explicit', (
    tester,
  ) async {
    final source = _Source(await _paintedFixture(), mode: _Mode.unavailable);
    final store = _Store(null);
    await tester.pumpWidget(_app(source, store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('الصفحة غير متاحة'), findsOneWidget);
    expect(store.value, isNull);
    source.mode = _Mode.error;
    await tester.tap(find.byTooltip('الصفحة التالية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('تعذّر تحميل الصفحة'), findsOneWidget);
    expect(store.value, isNull);
  });

  testWidgets('stale page load cannot replace a newer page or progress', (
    tester,
  ) async {
    final bytes = await _paintedFixture();
    final source = _DelayedSource(bytes);
    final store = _Store(null);
    await tester.pumpWidget(_app(source, store));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byTooltip('الصفحة التالية'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 2 من 604'), findsOneWidget);
    source.completeFirst();
    await tester.pump();
    expect(find.text('صفحة 2 من 604'), findsOneWidget);
    expect(store.value, 2);
  });

  testWidgets('a delayed progress write does not delay the page image', (
    tester,
  ) async {
    final store = _ProgressGateStore();
    await tester.pumpWidget(_app(_Source(await _paintedFixture()), store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(store.started, [1]);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    store.releaseFirst();
    await tester.pump();
    expect(store.value, 1);
  });

  testWidgets('progress failure warns without replacing a loaded page', (
    tester,
  ) async {
    final store = _ProgressGateStore();
    await tester.pumpWidget(_app(_Source(await _paintedFixture()), store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    store.failFirst();
    await tester.pump();
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
    expect(find.text(AppStrings.pageLoadError), findsNothing);
    expect(find.text(AppStrings.readingProgressUnavailable), findsOneWidget);
    expect(store.value, isNull);

    await tester.tap(find.byTooltip(AppStrings.nextPage));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 2 من 604'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text(AppStrings.readingProgressUnavailable), findsNothing);
    expect(store.value, 2);
  });

  testWidgets('rapid navigation skips queued stale progress writes', (
    tester,
  ) async {
    final store = _ProgressGateStore();
    await tester.pumpWidget(_app(_Source(await _paintedFixture()), store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip(AppStrings.nextPage));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip(AppStrings.nextPage));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 3 من 604'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(store.started, [1]);

    store.releaseFirst();
    await tester.pump();
    expect(store.started, [1, 3]);
    expect(store.value, 3);
  });

  testWidgets(
    'disposing still saves the latest visit after an in-flight write',
    (tester) async {
      final store = _ProgressGateStore();
      await tester.pumpWidget(_app(_Source(await _paintedFixture()), store));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byTooltip(AppStrings.nextPage));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('صفحة 2 من 604'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      store.releaseFirst();
      await tester.pump();
      expect(store.started, [1, 2]);
      expect(store.value, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reader teardown releases its mounted image exactly once', (
    tester,
  ) async {
    final source = _TrackedSource(await _paintedFixture());
    await tester.pumpWidget(_app(source, _Store(null)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(Image), findsOneWidget);
    expect(source.disposed, isNot(contains(1)));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(source.disposed, contains(1));
    expect(source.disposed.toSet(), source.loaded.toSet());
    expect(source.disposed.length, source.disposed.toSet().length);
    expect(tester.takeException(), isNull);
  });

  testWidgets('progress restore failure falls back to the starting page', (
    tester,
  ) async {
    final store = _ProgressGateStore(failRead: true);
    await tester.pumpWidget(_app(_Source(await _paintedFixture()), store));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('صفحة 1 من 604'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text(AppStrings.readingProgressUnavailable), findsOneWidget);
    store.releaseFirst();
    await tester.pump();
  });

  testWidgets('page tap exposes no ayah action', (tester) async {
    await tester.pumpWidget(
      _app(_Source(await _paintedFixture()), _Store(null)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(Image).first);
    await tester.pump();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('navigation controls expose Arabic accessibility labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(_Source(await _paintedFixture()), _Store(null)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel('الصفحة السابقة'), findsOneWidget);
    expect(find.bySemanticsLabel('الصفحة التالية'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}

Widget _app(
  MushafPageSource source,
  ReadingProgressStore store, {
  int initialPage = 1,
}) => MaterialApp(
  locale: const Locale('ar'),
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: MushafReader(
      source: source,
      progressStore: store,
      initialPage: initialPage,
    ),
  ),
);

enum _Mode { ready, unavailable, error }

class _Source implements MushafPageSource {
  _Source(this.bytes, {this.mode = _Mode.ready});
  final Uint8List bytes;
  _Mode mode;
  @override
  MushafContentAvailability get availability =>
      MushafContentAvailability.available;
  @override
  Future<MushafPageData?> load(MushafPageNumber page) async {
    if (mode == _Mode.error) throw StateError('fixture failure');
    if (mode == _Mode.unavailable) return null;
    return MushafPageData(bytes: bytes, aspectRatio: 0.7);
  }
}

class _DelayedSource implements MushafPageSource {
  _DelayedSource(this.bytes);
  final Uint8List bytes;
  final Completer<MushafPageData?> _first = Completer<MushafPageData?>();

  @override
  MushafContentAvailability get availability =>
      MushafContentAvailability.available;

  @override
  Future<MushafPageData?> load(MushafPageNumber page) {
    if (page.value == 1) return _first.future;
    return Future.value(MushafPageData(bytes: bytes, aspectRatio: 0.7));
  }

  void completeFirst() =>
      _first.complete(MushafPageData(bytes: bytes, aspectRatio: 0.7));
}

class _TrackedSource implements MushafPageSource {
  _TrackedSource(this.bytes);

  final Uint8List bytes;
  final loaded = <int>[];
  final disposed = <int>[];

  @override
  MushafContentAvailability get availability =>
      MushafContentAvailability.available;

  @override
  Future<MushafPageData?> load(MushafPageNumber page) async {
    loaded.add(page.value);
    return MushafPageData(
      bytes: bytes,
      aspectRatio: 0.7,
      onDispose: () => disposed.add(page.value),
    );
  }
}

class _Store implements ReadingProgressStore {
  _Store(this.value);
  int? value;
  @override
  Future<int?> readLastPage() async => value;
  @override
  Future<void> writeLastPage(int page) async => value = page;
}

class _ProgressGateStore implements ReadingProgressStore {
  _ProgressGateStore({this.failRead = false});

  final bool failRead;
  final Completer<void> _first = Completer<void>();
  final started = <int>[];
  int? value;

  @override
  Future<int?> readLastPage() async {
    if (failRead) throw StateError('fixture read failure');
    return value;
  }

  @override
  Future<void> writeLastPage(int page) async {
    started.add(page);
    if (started.length == 1) await _first.future;
    value = page;
  }

  void releaseFirst() => _first.complete();
  void failFirst() => _first.completeError(StateError('fixture write failure'));
}

Future<Uint8List> _paintedFixture() async => task014FixtureImageBytes();
