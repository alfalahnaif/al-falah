import 'package:al_falah/app/router/feature_shell.dart';
import 'package:al_falah/core/localization/app_strings.dart';
import 'package:al_falah/features/quran/data/unavailable_mushaf_page_source.dart';
import 'package:al_falah/features/quran/domain/mushaf_page.dart';
import 'package:al_falah/features/quran/domain/reading_progress.dart';
import 'package:al_falah/features/quran/presentation/mushaf_reader.dart';
import 'package:material_ui/material_ui.dart';

/// The production route remains unavailable until a page source is approved.
class SurahIndexPage extends StatelessWidget {
  const SurahIndexPage({
    this.pageSource = const UnavailableMushafPageSource(),
    this.progressStore,
    super.key,
  });

  final MushafPageSource pageSource;
  final ReadingProgressStore? progressStore;

  @override
  Widget build(BuildContext context) {
    final store = progressStore;
    if (pageSource.availability != MushafContentAvailability.available ||
        store == null) {
      return const FeatureShell(
        title: AppStrings.quranTab,
        message: AppStrings.contentUnavailable,
        showBack: false,
      );
    }
    return MushafReader(source: pageSource, progressStore: store);
  }
}
