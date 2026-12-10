# Task 013 — geometry validation

**Scope:** reproducible, non-religious geometric diagnostics for pinned quran-ws commit `ad3dfc17a2853635e3ed566ebce9f6d3cad8d478` against the official current Hafs archive verified in [Task 012](TASK012_OFFICIAL_MUSHAF_ASSET_AUDIT.md). All outputs are temporary and outside the app. Automated alignment is not qualified content review.

## Coordinate systems and method

The pinned SVG declares a 345 × 550 viewBox. On pages 1–2 its origin is `(-53.3109,-198.4777)`; the six other sampled pages use `(0,0)`. JSON and root-level `ayahPolygon` paths share these SVG units. For a 690×1100 headless Edge raster, convert an SVG point `p=(x,y)` to pixels as `p_svg_px=2×(p−viewBox_origin)`. The official PDF-compatible Illustrator page has a 382.677 × 547.086 point MediaBox and was rasterized with Poppler to 700×1000 pixels. These displayed frame ratios differ; directly stretching polygons to the official full-page box would misplace them.

On each sample, SIFT features were detected on dark ink in both renders, 0.7-ratio matched, and a partial affine transform was fit with RANSAC (3-pixel inlier threshold). This estimate maps **SVG raster pixels → official raster pixels**. In the sampled fits, rotation is near zero and scale is 0.68511–0.68553; translation differs for opening/odd/even page layout. Example matrices, each row `[a,b,tx]`, `[c,d,ty]`:

| Page | Fit matrix, rounded | Good matches / inliers | Inlier median / p95 error |
|---:|---|---:|---:|
| 1 | `[[0.68511,-0.00023,113.69],[0.00023,0.68511,67.12]]` | 158 / 112 | 0.41 / 1.19 px |
| 2 | `[[0.68523,0.00040,113.12],[-0.00040,0.68523,67.26]]` | 199 / 155 | 0.33 / 1.45 px |
| 3 | `[[0.68553,-0.00005,75.33],[0.00005,0.68553,122.43]]` | 620 / 392 | 0.29 / 0.82 px |
| 100 | `[[0.68552,0.00002,157.53],[-0.00002,0.68552,122.44]]` | 604 / 369 | 0.29 / 0.77 px |
| 302 | `[[0.68539,0.00006,157.57],[-0.00006,0.68539,122.54]]` | 638 / 427 | 0.29 / 0.88 px |
| 303 | `[[0.68548,0.00002,75.32],[-0.00002,0.68548,122.48]]` | 518 / 320 | 0.27 / 0.75 px |
| 603 | `[[0.68542,0.00005,75.33],[-0.00005,0.68542,122.56]]` | 548 / 371 | 0.37 / 1.08 px |
| 604 | `[[0.68537,-0.00028,157.77],[0.00028,0.68537,122.42]]` | 458 / 262 | 0.35 / 1.41 px |

RANSAC excludes many matches on altered ornaments/markers and repeated text forms. The low **inlier** error is not an all-ink or all-ayah error bound; unmatched and outlier locations remain unverified. These matrices depend on the two raster resolutions and should never be hardcoded into a production reader. A later implementation must derive a reviewed per-page transform from stable source coordinate spaces and then apply the same fit/zoom/pan matrix to artwork and hit regions.

## Independent marker and polygon diagnostics

For a second check, transformed JSON `(x,y)` marker centers were compared to centers of green connected components detected in the current official raster. The candidate count equaled the green-marker count on each of the eight pages: 7, 5, 11, 6, 9, 14, 14, 15. All **81/81** centers were within 5 pixels, and the maximum measured separation was **1.25 pixels** (page 302). This independently supports the page-specific coordinate fit and end-marker placement, but it does not prove the marker's ayah label or full region boundary. The sample includes first/last pages, a page-border case, multi-line regions, and pages 302–303; it remains only 8/604 pages.

Polygon diagnostic masks were drawn on the **unaltered official page render** after the fit. Sample subpath counts show multiple line bands: page 3 has 24 subpaths for 11 ayahs; page 100 has 14 for 6; page 302 has 20 for 9; page 303 has 28 for 14. The opening pages use one hand-corrected staircase per ayah. All 81 marker centers fall inside their candidate masks. The overlays show plausible placement over text and mostly leave printed headings, Bismillah, frames, side ornaments, and page numbers outside. This visual observation does not establish a measured false-positive rate or exact text/ayah segmentation.

Raw raster masks report shared pixels at adjacent boundaries because both polygons include the same edge; after one 3×3 erosion per region, seven of eight sampled pages have zero overlapping interior pixels. **Page 2 remains an exception:** regions labeled `(2,4)` and `(2,5)` overlap in a thin strip of about 444 pixels at the 700×1000 official render (648 pixels in an independent 2×SVG-grid screen). The point-list source coordinates themselves overlap: one region reaches `y=160.15` while the next begins at `y=158.53`. The exact wrong-tap frequency is unmeasured, but any overlap violates unambiguous ayah selection. Do not select by source order or erase the overlap without qualified correction.

The diagnostic overlays were saved only at `%TEMP%/al-falah-task013-map/NNN-diagnostic.png`; they are **not** approved page assets. No overlay or map was committed. No Flutter tap-to-identify prototype was built because the source's region alignment is not proven; the Task 012 isolated reader remains a non-interactive rendering probe.

## Whole-Mushaf review protocol before production

1. Pin the official archive hash and mapping commit, preserve originals, and record every source/output file hash and transformation. Obtain publisher clarification on whether the current archive and historical source are the same print edition despite differing bytes.
2. For **each of 604 pages**, derive and review page-specific coordinate transforms; check the full printed page, all ayah markers, line bands, borders, headings, Bismillah, side ornaments and page number. Measure ink alignment over the whole text block, including corners and edge lines, not only RANSAC inliers.
3. Parse both point-list and multi-subpath encodings without joining separate bands. Check each polygon for valid winding/closure, nonzero area, bounds, interior overlaps, holes, coverage of its complete ayah, and exclusion of non-ayah elements. Require **zero ambiguous tappable overlap** and no unlabeled ayah ink; investigate every exception against the official page, without silent edits.
4. Independently validate every `(surah,ayah)` label, page transition, multi-line ayah, possible page-spanning ayah, first/last ayah, and marker association against an authoritative 1441H reference with a qualified reviewer. The candidate's 6,236 unique IDs and its generator's page-spanning claim need reconciliation.
5. Exercise taps across the inside and outside of every region, narrow boundaries, ornaments, headings, and Bismillah; test zoom, pan, RTL page turning, safe areas, orientation, screen sizes, pixel densities, and low/high accessibility text scale. Record false positives, wrong IDs, misses, and overlaps with zero unresolved wrong-ID cases.
6. Run Android device profiling for page decode memory, pan/zoom frame time, load latency and bundle size; verify future iOS rendering separately. Preserve an auditable validation report, reviewer identity/date, corrections log, and owner sign-off before source approval.
