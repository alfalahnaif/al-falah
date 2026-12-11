import 'dart:async';

import '../domain/mushaf_page.dart';

/// Owns at most [capacity] resident pages; mounted page images retain theirs.
final class MushafPageCache {
  MushafPageCache(this.source, {this.capacity = 3}) {
    if (capacity < 1) throw ArgumentError.value(capacity, 'capacity');
  }

  final MushafPageSource source;
  final int capacity;
  final _pages = <MushafPageNumber, MushafPageData>{};
  final _pending = <MushafPageNumber, Future<MushafPageData?>>{};
  final _retained = <MushafPageData, int>{};
  MushafPageNumber? _focused;
  Completer<void>? _capacityChanged;
  bool _closed = false;

  int get cachedCount => _pages.length;

  /// Keeps the visible page and its immediate neighbors eligible for caching.
  void focus(MushafPageNumber page) {
    if (_closed) return;
    _focused = page;
    _discardStale();
    _notifyCapacityChanged();
  }

  /// A mounted image owns its resource until it leaves the widget tree.
  void retain(MushafPageNumber page, MushafPageData data) {
    if (_closed || !identical(_pages[page], data)) {
      throw StateError('Cannot retain a page outside the cache');
    }
    _retained[data] = (_retained[data] ?? 0) + 1;
  }

  void release(MushafPageData data) {
    final count = _retained[data];
    if (count == null) throw StateError('Page resource was not retained');
    if (count == 1) {
      _retained.remove(data);
      if (_closed) {
        final page = _pages.keys.firstWhere(
          (candidate) => identical(_pages[candidate], data),
        );
        _pages.remove(page)?.dispose();
      } else {
        _discardStale();
      }
    } else {
      _retained[data] = count - 1;
    }
    _notifyCapacityChanged();
  }

  Future<MushafPageData?> load(MushafPageNumber page) {
    if (_closed || !_isWanted(page)) return Future.value(null);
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
      if (_closed || !_isWanted(page)) {
        result?.dispose();
        return null;
      }
      if (result == null) return null;
      while (_pages.length >= capacity) {
        final evictable = _pages.keys.where(
          (candidate) =>
              candidate != _focused &&
              !_retained.containsKey(_pages[candidate]),
        );
        if (evictable.isEmpty) {
          if (page != _focused) {
            result.dispose();
            return null;
          }
          await (_capacityChanged ??= Completer<void>()).future;
          if (_closed || page != _focused) {
            result.dispose();
            return null;
          }
          continue;
        }
        _pages.remove(evictable.first)?.dispose();
      }
      _pages[page] = result;
      return result;
    } finally {
      _pending.remove(page);
    }
  }

  bool _isWanted(MushafPageNumber page) {
    final focused = _focused;
    return focused == null || (page.value - focused.value).abs() <= 1;
  }

  void _discardStale() {
    for (final page in _pages.keys.toList()) {
      final data = _pages[page]!;
      if (!_isWanted(page) && !_retained.containsKey(data)) {
        _pages.remove(page)?.dispose();
      }
    }
  }

  void _notifyCapacityChanged() {
    final changed = _capacityChanged;
    _capacityChanged = null;
    changed?.complete();
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    for (final page in _pages.keys.toList()) {
      final data = _pages[page]!;
      if (!_retained.containsKey(data)) {
        _pages.remove(page)?.dispose();
      }
    }
    _notifyCapacityChanged();
  }
}
