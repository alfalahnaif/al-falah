# Task 014 — Quran reader engineering foundation

**Status:** engineering foundation for owner review. No Quran source or ayah mapping is approved or bundled by this task.

## Components and boundaries

The Quran feature now has a bounded page-number value object for pages 1–604, a typed local page-source contract, an explicit available/unavailable source state, page image data with a disposal callback, a three-page LRU cache, an injectable local reading-progress store, and a reader widget. The default production source reports unavailable. The existing Quran tab retains its Arabic unavailable-content screen; its route can accept an approved source and progress store in a later owner-approved task. No new package, route, backend, or network request was added.

The page source returns asynchronous image bytes and an intrinsic aspect ratio, or null for a missing page. It must read local approved content only. A future provider must verify manifest integrity and source approval before exposing page bytes. The reader does not accept ayah regions or offer tap-to-identify actions. A verified region layer can later be added through a separate interface and review; no current page coordinate is treated as an ayah.

## Navigation and gestures

The reader builds one complete page per viewport and fits the supplied aspect ratio without cropping. The PageView uses the ambient Arabic right-to-left direction. A rightward swipe advances from page 1 to page 2; previous and next controls obey the 1–604 bounds. Starting page is configurable, and a valid stored page takes precedence. The current page label and navigation controls have Arabic accessibility text.

InteractiveViewer provides pinch zoom and pan. PageView scrolling is disabled above base scale, preventing zoomed pans from turning pages. Zoom resets after a page change. The test fixture is a non-religious one-pixel PNG used only in tests.

## Loading, cache, and progress

Page loading exposes loading, unavailable, and error states. Only the visible page and its immediate neighbors are requested. The LRU retains at most three page resources and calls each resource's disposal callback on eviction or shutdown. The visible page is protected while focused, and its mounted image retains ownership until it leaves the widget tree. Pending loads are deduplicated; late results after disposal or outside the current three-page window are released. A generation counter prevents stale asynchronous loads from replacing a newer page. Progress writes are serialized and scheduled only after a page loads successfully; they do not delay page display.

There is no approved writable persistence package in this project. The progress store is injected; this task adds no app-global or cloud store. The test harness stores progress in memory for its current process only. The production Quran route does not open the reader or persist reading progress. Stored integers outside 1–604 fall back to the configured starting page. A failed progress read falls back to that starting page. A future local persistence adapter must be reviewed and tested separately. The cache bounds retained raw page resources, but Flutter's decoded image cache, non-cancelable in-flight loads, and production-resolution memory behavior still require device measurement and an approved asset provider.

## Task 014.2 lifecycle and progress review fixes

The review found that the reader awaited a progress write before showing a loaded page, so slow or failed storage could keep the loading indicator or turn a storage error into a page-load error. The image now becomes ready before an ordered, best-effort write is queued. Writes still in flight may finish after navigation; queued writes for requests that are no longer current are skipped, so the newest successful write runs last. Disposing the reader skips queued writes but cannot cancel an already started write. A failed read or write shows a separate Arabic progress warning while the page remains visible. A later successful write clears the warning. A write that never completes does not block display, but later ordered writes wait behind it; there is no timeout or durable persistence guarantee.

The review also found that a completed speculative load could evict a resource still used by the visible page. The cache now protects the focused page, and the mounted image retains its resource until widget disposal. Results outside the focused page and immediate-neighbor window are discarded; other evictions target only unretained, unfocused pages. Neighbor pages remain eligible for preloading but are not mounted as images until they become current, so a swipe can briefly show a blank destination while its page loads. The three-resource bound applies to completed resident cache entries, not to source operations still in flight.

The follow-up ownership review confirmed that Flutter unmounts child elements before their parent, so the normal reader teardown releases its image before the reader closes its cache. The cache owns each completed page resource; a mounted image borrows that resource through a retain/release count. The page source must return a distinct resource object for each loaded page, even if it shares immutable underlying bytes. The cache now also honors the independent closure case: closing disposes only unretained entries, retained entries stay alive until their final release, and any source result arriving after closure is disposed. If every cache slot is protected, a newly focused page waits for a release instead of failing its load; a speculative result is discarded. This keeps resident entries within capacity while a focused completed result may briefly wait outside the cache. A focused load waiting on a resource that never releases remains pending. Disposal callbacks run once per resource.

Deterministic unit and widget tests cover delayed and failed progress writes, rapid navigation with ordered writes, disposal during a pending write, failed restore, current-page retention, out-of-order preload completion, stale results, bounded eviction, closure with retained and pending pages, a full protected cache, and reader widget teardown.

## Validation and limits

Unit and widget tests cover page bounds, invalid progress fallback, cache eviction and late disposal, offline asset guard, unavailable production route, restored start page, page 604 bounds, rightward RTL swipe, zoom/pan scroll conflict, explicit load states, stale result protection, Arabic navigation semantics, and absence of an ayah action on page tap.

The source approval register remains unchanged. The current official artwork still needs exact edition and distribution approval, qualified page review, and an approved local packaging pipeline. The candidate quran-ws mapping has unresolved overlap and self-intersection exceptions, historical archive equivalence, and qualified content-review gaps. Production ayah selection remains NO-GO. Production-resolution performance, TalkBack, and iOS behavior are unmeasured.

## Emulator observations

The original swipe concern was that early checks did not establish reliable RTL page turning. Automated emulator swipe readings were inconsistent, so the emulator result remains inconclusive for gesture acceptance. An initial one-pixel test fixture also produced an image-decompression error; its PNG bytes were corrected before the final automated and physical checks. These observations are kept separate from the physical-device result below.

## Task 014.1 physical Android verification (2026-12-11)

The connected phone was identified by ADB as Samsung SM-N975U, Android 12 (API 31), serial R38M803NVCH. The flutter devices command was attempted three times but did not return, including after the earlier emulator was stopped; ADB consistently reported the phone as an authorized device. The existing phone package com.example.al_falah was present, so the original harness APK with that package ID was never installed on the phone.

For this check only, the isolated debug build used temporary package suffixes. aapt verified com.example.al_falah.task014_harness and com.example.al_falah.task014_boundary in their APKs, and ADB confirmed each ID was absent before its plain install. The production app package was not replaced. The temporary Android build configuration was removed after testing. Both separate test packages remain installed on the phone for owner inspection; they contain a solid-color, non-Quran fixture and no ayah actions.

**Manual owner observation:** pinch zoom in/out, horizontal pan while zoomed, page turning by swipes in both directions, and page buttons worked. The owner reported that horizontal pan while zoomed kept the page number fixed, and changing pages with a button reset zoom. The test harness remained responsive without an observed freeze.

**ADB observations:** the separate boundary harness settled at page 604 and remained there across two no-touch readings five seconds apart. Its next control was disabled; its previous control moved to page 603. A rightward swipe returned to page 604, and a leftward swipe returned to page 603. The app process remained alive, and an app-PID-filtered recent log scan found no fatal exception, ANR, Flutter error, or image-decompression error. Earlier ADB swipe readings were inconsistent while the phone was also being handled manually; the controlled no-touch boundary check above is the reliable automated observation.

This is functional sampling on one device with a tiny fixture. Frame time, memory pressure with official-resolution pages, long-session stability, TalkBack, and production artwork remain unmeasured.
