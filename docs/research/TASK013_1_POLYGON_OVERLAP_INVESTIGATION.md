# Task 013.1 — page 2 polygon overlap investigation

**Date:** 2026-12-10 (Asia/Riyadh). **Scope:** investigation only. No Quran text, candidate polygon, production reader, or app asset was modified. No source is approved for production.

## Sources and preservation

The complete Task 012 and Task 013 research documents were read before the original investigation. Their existing files and unrelated local files remain untouched. At that time, those documents were uncommitted in the original checkout; their presence on `main` was **not** assumed. They were subsequently merged through PRs #10 and #11; this Task 013.1 documentation is prepared from the merged `main` (`e5fb9c23041937115eb6da0f30cad6a35868c7a8`). The original investigation was performed before any Git operation, in accordance with the Task 013.1 reporting order.

Official artwork: the current [King Fahd Complex Hafs Illustrator archive](https://qurancomplex.gov.sa/mushaf-printing), 443,825,492 bytes, locally rehashed SHA-256 `C2FA8D93A7C4F689B58EB32756E1AE56CD1B7CE4826F63E09723BE8B092224FB`, matching the publisher's displayed digest. Task 012 recorded the official page 2 `.ai` SHA-256 `C48BA58F26F34E964DDE19A2C49A53DBB9C380FC66D063E23E9F8E9DA8544450`. Candidate mapping: [quran-ws/quran-svg at pinned commit `ad3dfc17a2853635e3ed566ebce9f6d3cad8d478`](https://github.com/quran-ws/quran-svg/tree/ad3dfc17a2853635e3ed566ebce9f6d3cad8d478). Pinned `mushafs/hafs/kfqc/json/002.json` SHA-256: `F3C909DFA1156EA4A034D6E62AE123CAEF60A9450520E32D52CE312D41CC4E91`. Source files were used read-only in temporary research directories.

## Exact page 2 overlap

The two source records are labeled **`(surahNumber=2, ayahNumber=4)`** and **`(surahNumber=2, ayahNumber=5)`**. These are labels in the candidate dataset; their religious correctness is unreviewed. Both are single point-list polygons, so a multi-subpath grouping mistake is not needed to reproduce the overlap. The pinned JSON coordinates, reproduced as geometry only, are:

```text
2:4  113.95,101.66 11.46,101.66 11.46,160.15 228.52,160.15
     228.52,133.63 113.95,133.63 113.95,101.66
2:5  200.01,158.53 37.73,158.53 37.73,187.05 69.37,187.05
     69.37,216.20 168.87,216.20 168.87,188.17 200.01,188.17
     200.01,158.53
```

Their **positive-area intersection in original SVG page units** is the rectangle `x ∈ [37.73, 200.01]`, `y ∈ [158.53, 160.15]`. Its width is `162.28`, height `1.62`, and exact area from decimal input values is **262.8936 square SVG units**. Shoelace areas are **9,033.0365** for `2:4` and **7,563.5274** for `2:5`; the intersection occupies **2.9104%** and **3.4758%** of those areas, respectively. This is more than a shared boundary. One-pixel erosion of masks still left 444 shared pixels at the prior 700×1000 official-page raster; an independent 2×SVG-grid screen left 648 shared pixels. Those pixel areas depend on sampling and are not the source-space area above.

The pinned page 2 SVG declares `viewBox="-53.3109 -198.4777 345 550"`. Candidate JSON and root-level ayah polygons use that unflipped SVG space. Task 013 fitted the source's 690×1100 SVG raster to the official 700×1000 page raster using a partial affine transform, approximately `[[0.68523,0.00040,113.11898],[-0.00040,0.68523,67.25681]]`. The source point first becomes raster point `2 × (p − viewBox origin)`, then the fitted transform maps it to the official raster. For the diagnostic overlay these compose to SVG `matrix(1.37046,-0.0008,0.0008,1.37046,186.338218174,339.219910022)`. These are resolution-specific **research estimates**, not production constants. The transform is invertible, so it cannot create or remove the already present source-space overlap.

### Root-cause tests

| Possible cause | Finding |
|---|---|
| Original polygon geometry | **Confirmed.** The rectangle intersects before any transform, rendering, or hit-test code. |
| Incorrect multi-line grouping | **Excluded for this pair.** Each page 2 record is one point-list ring. Other multi-line records still need separate validation. |
| Page-space transform / boundary expansion / raster conversion | **Not the origin of this overlap.** The source intersection is nonzero. Raster masks reproduce it; affine mapping preserves it. Production touch padding could worsen ambiguity but was not applied here. |
| Incorrect verse associations | **Unresolved.** Geometry alone cannot establish whether either label or boundary follows the official printed ayah. |
| Upstream cause of the coordinates | **Hypothesis only.** The pinned [generator documentation](https://github.com/quran-ws/quran-svg/blob/ad3dfc17a2853635e3ed566ebce9f6d3cad8d478/tools/README.md) says opening pages 1–2 were hand-corrected outside the normal generator. That explains why this pair is a point-list exception, but does not prove how the overlapping numbers arose. |

## Read-only audit of all 604 Hafs JSON files

The files were read from the pinned source into a temporary sparse checkout. The audit parsed each JSON record and its separate rings, checked numeric fields, closure/vertices, nonzero shoelace area, proper self-crossings of nonadjacent edges, page viewBox bounds, ID uniqueness and candidate-internal ID continuity. Distinct-region overlap was screened with 2× source-coordinate raster masks and one 3×3 erosion per region to remove shared-edge pixels. This raster screen can miss subpixel intersections; it is not a mathematical proof that all other pairs are disjoint. The exact page 2 intersection above was calculated directly from source coordinates.

| Check | Result |
|---|---|
| Numbered files / records / rings | **604 / 6,236 / 11,386**. All numbered files present. |
| Duplicate candidate `(surah,ayah)` IDs | **0**. No ID appears on more than one page. |
| Missing or extra IDs against candidate's own `surah.json` ayah counts | **0 / 0**. This is an internal consistency check, not validation against an independent canonical reference. |
| Candidate page/record ordering violations | **0** when sorted by source order and numeric IDs. This does not verify printed placement. |
| Degenerate rings, zero-length edges, fewer than three unique vertices | **0** detected. Ring vertex counts were 4–13. |
| Coordinates outside declared page viewBox | **0** detected, using negative viewBox origin for pages 1–2 and `(0,0,345,550)` for later pages. |
| Proper self-intersections | **2 records**, listed below. |
| Distinct ayah interior overlaps at 2× raster screen | **1 pair**, page 2 `2:4` with `2:5`. |

**Every detected geometric exception:**

1. Page **1**, candidate `1:6`: nonadjacent source edges `(8.09,129.77)→(229.52,131.26)` and `(114.20,160.65)→(114.20,130.39)` cross at approximately **`(114.20,130.484013)`**. The crossing lies close to the endpoint of the second edge. The resulting ring is self-intersecting; its enclosed region depends on the renderer's fill rule. This is a geometric invalidity, not a verified semantic error.
2. Page **2**, candidate `2:2`: edges `(33.75,72.23)→(225.78,72.36)` and `(172.36,102.49)→(172.36,71.98)` cross at approximately **`(172.36,72.323836)`**. This ring is also self-intersecting. No different-ayah positive-area overlap for `2:2` was detected by the raster screen.
3. Page **2**, candidate **`2:4` and `2:5`**: positive-area overlap detailed above. A tap in the intersection has two geometric candidates; no preferred ID is justified.

No candidate ID is repeated across pages. The upstream generator documentation describes possible page-spanning ayahs with polygons on both pages, so the absence of repeated IDs requires an independent page-transition audit; it does **not** prove an actual missing fragment. The checks cannot establish missing religious IDs from the dataset's own index, missed ink, wrong semantic labels, or true false-positive rates. Those remain unresolved mapping questions.

## Edition alignment and diagnostic interaction

The [pinned provenance file](https://github.com/quran-ws/quran-svg/blob/ad3dfc17a2853635e3ed566ebce9f6d3cad8d478/docs/PROVENANCE.md) reports a historical `1441-AI-hafs.zip` of 466,430,736 bytes with SHA-256 `280c5d71ca16aaeeb3a343be1b92c76fa6df71d0671e202c026fde12402d9eef`. The current official ZIP has different bytes and hash. The historical bytes remain unavailable in this investigation; the former official endpoint returned HTTP 404 in Task 012. Therefore no historical/current page-file byte diff or geometry diff was possible. Task 013's eight-page text-ink fits and 81 aligned end-marker centers are encouraging but do **not** establish edition equivalence. The polygon overlap is internal to the pinned mapping and cannot be explained away by a difference between those archives.

An isolated, dependency-free HTML diagnostic was made at `%TEMP%/al-falah-task013-map/page2-diagnostic.html` with the **original official page 2 research raster** (`official-002.png`) under visible candidate outlines. It marks the exact overlap in red and reports official raster tap coordinates, inverse-mapped SVG coordinates, and **all** candidate IDs. A test point at source `(118.87,159.34)` maps to about official `(349.37,557.49)` and displays `2:4, 2:5` with status **UNRESOLVED**. It never silently selects one. Headless Edge rendered the diagnostic; screenshot `%TEMP%/al-falah-task013-map/page2-diagnostic.png` has SHA-256 `678EAD099EC5BEEAF8A2558AE31218359B5EB40BF867B5F38DD712CE138CAD7B`. The HTML has SHA-256 `F1589151AD7428FF85E828FD174CCA7D0B33A15D95709FA179D2DC1C811DB50E`. The official raster copy has SHA-256 `916957B94B9408FF69E4EEE3E6202078ADE5B8EA1658A040DF398A5CF3888F07`. All three remain outside production assets and the repository. This is a **diagnostic** only; the sample fit and self-intersections prevent a verified ayah-selection prototype.

## Safe remediation and acceptance gates

1. Preserve the pinned JSON unchanged. Open a documented discrepancy with the mapping maintainer, including page/IDs, original coordinates, exact intersection, and both self-crossings. Request the source derivation and proposed correction; do not invent or silently trim a boundary.
2. Obtain an authoritative 1441H reference and, if possible, the historical archive bytes. Reconcile edition and page geometry with the current official SHA-verified archive. Keep page-specific transforms and residuals in a reproducible manifest; require independent checks across full ink and marker positions, not only RANSAC inliers.
3. Audit **all 604 pages** at vector precision for polygon validity and pairwise intersections, then rasterize at multiple scales to check rendering behavior. Require **zero unresolved positive-area overlaps**, self-intersections, degenerate/out-of-page regions, missing candidate IDs, or ambiguous tap outcomes. Treat exact shared edges with a documented non-ayah neutral tolerance rather than picking an ID by order.
4. Have qualified Quran reviewers verify every candidate ID, page transition and possible page-spanning fragment, multi-line ayah, first/last ayah, and exclusion of headings, Bismillah and ornaments against the official page. Require **zero unresolved wrong-ID, missed-fragment, or false-positive cases** before approval. Automated checks do not certify Quran content.
5. After independently reviewed corrections, rerun the complete geometry, visual, zoom/pan, Android touch and performance suite. Record source hashes, correction diffs, reviewer names/dates, exceptions, and owner approval. No production import or ayah action is authorized now.

**Decision:** **NO-GO** for production ayah selection; **CONDITIONAL GO** for controlled source-discrepancy resolution and whole-Mushaf validation. The official artwork, Tanzil text direction, and mapping candidate retain their existing unapproved statuses.
