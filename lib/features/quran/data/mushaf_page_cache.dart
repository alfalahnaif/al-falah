import '../domain/mushaf_page.dart';

/// Bounds resident page bytes and releases evicted resources.
final class MushafPageCache {
  MushafPageCache(this.source, {this.capacity = 3}) {
    if (capacity < 1) throw ArgumentError.value(capacity, 'capacity');
  }
  final MushafPageSource source;
  final int capacity;
  final _pages = <MushafPageNumber, MushafPageData>{};
  final _pending = <MushafPageNumber, Future<MushafPageData?>>{};
  bool _closed = false;
  int get cachedCount => _pages.length;
  MushafPageData? peek(MushafPageNumber page) => _pages[page];

  Future<MushafPageData?> load(MushafPageNumber page) {
    if (_closed) return Future.value(null);
    final cached = _pages.remove(page);
    if (cached != null) {
      _pages[page] = cached;
      return Future.value(cached);
    }
    return _pending.putIfAbsent(page, () => _fetch(page));
  }

  Future<MushafPageData?> _fetch(MushafPageNumber page) async {
    try {
      final result = await source.load(page);
      if (_closed) {
        result?.dispose();
        return null;
      }
      if (result == null) return null;
      _pages[page] = result;
      while (_pages.length > capacity) {
        _pages.remove(_pages.keys.first)?.dispose();
      }
      return result;
    } finally {
      _pending.remove(page);
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    for (final page in _pages.values) {
      page.dispose();
    }
    _pages.clear();
  }
}
