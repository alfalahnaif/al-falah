import 'dart:convert';
import 'dart:typed_data';

import 'package:al_falah/features/quran/domain/mushaf_page.dart';
import 'package:al_falah/features/quran/domain/reading_progress.dart';
import 'package:al_falah/features/quran/presentation/mushaf_reader.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    locale: const Locale('ar'),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Banner(
        message: 'TEST FIXTURE',
        location: BannerLocation.topEnd,
        child: MushafReader(
          source: _SolidFixtureSource(),
          initialPage: const int.fromEnvironment(
            'TASK014_START_PAGE',
            defaultValue: 1,
          ),
          progressStore: _TemporaryProgress(),
        ),
      ),
    ),
  ),
);

class _SolidFixtureSource implements MushafPageSource {
  final Uint8List _bytes = task014FixtureImageBytes();

  @override
  MushafContentAvailability get availability =>
      MushafContentAvailability.available;

  @override
  Future<MushafPageData?> load(MushafPageNumber page) async =>
      MushafPageData(bytes: _bytes, aspectRatio: 0.7);
}

/// The same non-Quran PNG is decoded by the phone harness and widget tests.
Uint8List task014FixtureImageBytes() => base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGMwTpv5HwAENAIyWy0K4AAAAABJRU5ErkJggg==',
);

class _TemporaryProgress implements ReadingProgressStore {
  int? _last;
  @override
  Future<int?> readLastPage() async => _last;
  @override
  Future<void> writeLastPage(int page) async => _last = page;
}
