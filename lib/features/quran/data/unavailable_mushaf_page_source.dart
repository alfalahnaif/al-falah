import '../domain/mushaf_page.dart';

/// Production default until an exact page asset is approved and packaged.
final class UnavailableMushafPageSource implements MushafPageSource {
  const UnavailableMushafPageSource();

  @override
  MushafContentAvailability get availability =>
      MushafContentAvailability.unavailable;

  @override
  Future<MushafPageData?> load(MushafPageNumber page) async => null;
}
