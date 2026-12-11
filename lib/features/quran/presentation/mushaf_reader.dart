import 'dart:async';

import 'package:al_falah/core/localization/app_strings.dart';
import 'package:al_falah/features/quran/data/mushaf_page_cache.dart';
import 'package:al_falah/features/quran/domain/mushaf_page.dart';
import 'package:al_falah/features/quran/domain/reading_progress.dart';
import 'package:material_ui/material_ui.dart';

enum _PageState { loading, ready, unavailable, error }

/// One locally supplied printed page; deliberately has no ayah interaction API.
class MushafReader extends StatefulWidget {
  const MushafReader({
    required this.source,
    required this.progressStore,
    this.initialPage = 1,
    super.key,
  });
  final MushafPageSource source;
  final ReadingProgressStore progressStore;
  final int initialPage;
  @override
  State<MushafReader> createState() => _MushafReaderState();
}

class _MushafReaderState extends State<MushafReader> {
  late final MushafPageCache _cache;
  late final ReadingProgress _progress;
  late final TransformationController _transform;
  PageController? _pages;
  late MushafPageNumber _current;
  MushafPageData? _image;
  _PageState _state = _PageState.loading;
  bool _zoomed = false;
  int _request = 0;
  Future<void> _lastProgressWrite = Future.value();

  @override
  void initState() {
    super.initState();
    _current = MushafPageNumber(widget.initialPage);
    _cache = MushafPageCache(widget.source);
    _progress = ReadingProgress(widget.progressStore);
    _transform = TransformationController()..addListener(_onTransform);
    unawaited(_restore());
  }

  Future<void> _restore() async {
    try {
      final page = await _progress.restore(_current);
      if (!mounted) return;
      _current = page;
      _pages = PageController(initialPage: page.value - 1);
      setState(() {});
      await _load(page);
    } catch (_) {
      if (!mounted) return;
      setState(() => _state = _PageState.error);
    }
  }

  Future<void> _load(MushafPageNumber page) async {
    final request = ++_request;
    setState(() {
      _image = null;
      _state = _PageState.loading;
    });
    try {
      final image = await _cache.load(page);
      if (!mounted || request != _request) return;
      if (image == null) {
        setState(() => _state = _PageState.unavailable);
        return;
      }
      await _recordProgress(page, request);
      if (!mounted || request != _request) return;
      setState(() {
        _image = image;
        _state = _PageState.ready;
      });
      unawaited(_preload(page.previous));
      unawaited(_preload(page.next));
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() => _state = _PageState.error);
    }
  }

  Future<void> _recordProgress(MushafPageNumber page, int request) {
    final previous = _lastProgressWrite.catchError((Object _) {});
    final write = previous.then((_) async {
      if (!mounted || request != _request) return;
      await _progress.recordSuccessfulVisit(page);
    });
    _lastProgressWrite = write;
    return write;
  }

  Future<void> _preload(MushafPageNumber? page) async {
    if (page == null) return;
    try {
      await _cache.load(page);
    } catch (_) {
      // Speculative load errors surface if the page is visited.
    }
  }

  void _onTransform() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed || !mounted) return;
    setState(() => _zoomed = zoomed);
  }

  void _onPageChanged(int index) {
    _transform.value = Matrix4.identity();
    final page = MushafPageNumber(index + 1);
    setState(() => _current = page);
    unawaited(_load(page));
  }

  void _turn(MushafPageNumber? page) {
    final controller = _pages;
    if (page == null || controller == null) return;
    _transform.value = Matrix4.identity();
    unawaited(
      controller.animateToPage(
        page.value - 1,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _request++;
    _transform.removeListener(_onTransform);
    _transform.dispose();
    _pages?.dispose();
    unawaited(_cache.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text(AppStrings.quranTab)),
    body: SafeArea(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Semantics(
                label: AppStrings.previousPage,
                button: true,
                enabled: _current.previous != null,
                child: IconButton(
                  tooltip: AppStrings.previousPage,
                  onPressed: _current.previous == null
                      ? null
                      : () => _turn(_current.previous),
                  icon: const Icon(Icons.chevron_left),
                ),
              ),
              Text('صفحة ${_current.value} من 604'),
              Semantics(
                label: AppStrings.nextPage,
                button: true,
                enabled: _current.next != null,
                child: IconButton(
                  tooltip: AppStrings.nextPage,
                  onPressed: _current.next == null
                      ? null
                      : () => _turn(_current.next),
                  icon: const Icon(Icons.chevron_right),
                ),
              ),
            ],
          ),
          Expanded(
            child: _pages == null
                ? Center(
                    child: Text(
                      _state == _PageState.error
                          ? AppStrings.pageLoadError
                          : AppStrings.loading,
                    ),
                  )
                : PageView.builder(
                    key: const ValueKey('mushaf-pages'),
                    controller: _pages,
                    itemCount: 604,
                    physics: _zoomed
                        ? const NeverScrollableScrollPhysics()
                        : const PageScrollPhysics(),
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) => _pageAt(index),
                  ),
          ),
        ],
      ),
    ),
  );

  Widget _pageAt(int index) {
    final page = MushafPageNumber(index + 1);
    final current = page == _current;
    final image = current ? _image : _cache.peek(page);
    if (current && _state == _PageState.error) {
      return const Center(child: Text(AppStrings.pageLoadError));
    }
    if (current && _state == _PageState.unavailable) {
      return const Center(child: Text(AppStrings.pageUnavailable));
    }
    if (image == null) {
      return current
          ? const Center(child: CircularProgressIndicator())
          : const SizedBox.shrink();
    }
    final pageImage = Center(
      child: AspectRatio(
        aspectRatio: image.aspectRatio,
        child: Image.memory(image.bytes, fit: BoxFit.contain),
      ),
    );
    if (!current) return pageImage;
    return InteractiveViewer(
      transformationController: _transform,
      minScale: 1,
      maxScale: 4,
      panEnabled: _zoomed,
      child: pageImage,
    );
  }
}
