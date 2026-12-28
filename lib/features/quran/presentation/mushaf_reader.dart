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
  bool _progressUnavailable = false;
  int _request = 0;
  int _lastSuccessfulRequest = 0;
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
    var page = _current;
    try {
      page = await _progress.restore(page);
    } catch (_) {
      if (mounted) setState(() => _progressUnavailable = true);
    }
    if (!mounted) return;
    _current = page;
    _pages = PageController(initialPage: page.value - 1);
    setState(() {});
    await _load(page);
  }

  Future<void> _load(MushafPageNumber page) async {
    final request = ++_request;
    _cache.focus(page);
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
      setState(() {
        _image = image;
        _state = _PageState.ready;
      });
      _lastSuccessfulRequest = request;
      _queueProgress(page, request);
      unawaited(_preload(page.previous));
      unawaited(_preload(page.next));
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() => _state = _PageState.error);
    }
  }

  void _queueProgress(MushafPageNumber page, int request) {
    _lastProgressWrite = _lastProgressWrite.then((_) async {
      if (request != _lastSuccessfulRequest) return;
      try {
        await _progress.recordSuccessfulVisit(page);
        if (mounted && _progressUnavailable) {
          setState(() => _progressUnavailable = false);
        }
      } catch (_) {
        if (mounted && !_progressUnavailable) {
          setState(() => _progressUnavailable = true);
        }
      }
    });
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
          if (_progressUnavailable)
            const Text(AppStrings.readingProgressUnavailable),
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
    if (page != _current) return const SizedBox.shrink();
    final image = _image;
    if (_state == _PageState.error) {
      return const Center(child: Text(AppStrings.pageLoadError));
    }
    if (_state == _PageState.unavailable) {
      return const Center(child: Text(AppStrings.pageUnavailable));
    }
    if (image == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final pageImage = _OwnedPageImage(
      key: ValueKey(page.value),
      cache: _cache,
      page: page,
      image: image,
    );
    return InteractiveViewer(
      transformationController: _transform,
      minScale: 1,
      maxScale: 4,
      panEnabled: _zoomed,
      child: pageImage,
    );
  }
}

/// Keeps the page resource alive for as long as its image is mounted.
class _OwnedPageImage extends StatefulWidget {
  const _OwnedPageImage({
    required this.cache,
    required this.page,
    required this.image,
    super.key,
  });

  final MushafPageCache cache;
  final MushafPageNumber page;
  final MushafPageData image;

  @override
  State<_OwnedPageImage> createState() => _OwnedPageImageState();
}

class _OwnedPageImageState extends State<_OwnedPageImage> {
  @override
  void initState() {
    super.initState();
    widget.cache.retain(widget.page, widget.image);
  }

  @override
  void didUpdateWidget(_OwnedPageImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(widget.image, oldWidget.image)) return;
    oldWidget.cache.release(oldWidget.image);
    widget.cache.retain(widget.page, widget.image);
  }

  @override
  void dispose() {
    widget.cache.release(widget.image);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: AspectRatio(
      aspectRatio: widget.image.aspectRatio,
      child: Image.memory(widget.image.bytes, fit: BoxFit.contain),
    ),
  );
}
