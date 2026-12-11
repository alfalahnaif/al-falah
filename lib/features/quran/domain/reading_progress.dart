import 'mushaf_page.dart';

/// Raw stored integers are validated at the boundary before becoming page IDs.
abstract interface class ReadingProgressStore {
  Future<int?> readLastPage();
  Future<void> writeLastPage(int page);
}

final class ReadingProgress {
  const ReadingProgress(this.store);

  final ReadingProgressStore store;

  Future<MushafPageNumber> restore(MushafPageNumber fallback) async {
    final stored = await store.readLastPage();
    if (stored == null || stored < 1 || stored > 604) return fallback;
    return MushafPageNumber(stored);
  }

  Future<void> recordSuccessfulVisit(MushafPageNumber page) =>
      store.writeLastPage(page.value);
}
