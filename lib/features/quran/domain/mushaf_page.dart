import 'dart:typed_data';

/// A printed Mushaf page number, independent of any particular page source.
final class MushafPageNumber {
  MushafPageNumber(this.value) {
    RangeError.checkValueInInterval(value, 1, 604, 'page');
  }

  final int value;

  MushafPageNumber? get previous =>
      value == 1 ? null : MushafPageNumber(value - 1);
  MushafPageNumber? get next =>
      value == 604 ? null : MushafPageNumber(value + 1);

  @override
  bool operator ==(Object other) =>
      other is MushafPageNumber && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

enum MushafContentAvailability { unavailable, available }

/// A page image from a local, approved source. Its aspect ratio is intrinsic.
final class MushafPageData {
  MushafPageData({
    required this.bytes,
    required this.aspectRatio,
    this.onDispose,
  }) {
    if (!aspectRatio.isFinite || aspectRatio <= 0) {
      throw ArgumentError.value(aspectRatio, 'aspectRatio');
    }
  }

  final Uint8List bytes;
  final double aspectRatio;
  final void Function()? onDispose;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    onDispose?.call();
  }
}

/// Implementations must read only local content and return null if a page is absent.
abstract interface class MushafPageSource {
  MushafContentAvailability get availability;
  Future<MushafPageData?> load(MushafPageNumber page);
}
