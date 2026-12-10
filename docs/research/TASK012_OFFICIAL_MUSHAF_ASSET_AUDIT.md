# Task 012 — official Mushaf asset audit

**Research date:** 2026-12-10 (Asia/Riyadh). **Status:** research evidence only; no source is approved for production. Target: the owner's 1441H Madinah Mushaf, Hafs, 604 complete printed pages, offline from installation, with ayah selection.

## Executive findings

The [King Fahd Complex's current download page](https://qurancomplex.gov.sa/mushaf-printing) offers a Hafs Illustrator vector archive at [its official download URL](https://qurancomplex.gov.sa/files/downloads/1441-mushaf-hafs-ai.zip). It publishes a 423.3 MB size and SHA-256 `C2FA8D93A7C4F689B58EB32756E1AE56CD1B7CE4826F63E09723BE8B092224FB`. The downloaded 443,825,492-byte ZIP matches that hash exactly. It contains 604 numbered `.ai` page files and one directory entry. This is strong official provenance for the **current archive bytes**. The page does not explicitly name the 1441H print edition; the URL, archive directory, and file names contain `1441`, while representative embedded PDF metadata dates from 2020. An exact print-edition cross-reference and qualified page review remain open.

The official [usage terms on that same page](https://qurancomplex.gov.sa/mushaf-printing) allow free use of the described Illustrator copy in computer programs, websites, media, desktop publishing, and other contexts inside and outside Saudi Arabia. Its footnote restricts printing physical Mushafs inside Saudi Arabia outside the Complex and importing them for commercial sale. This is useful evidence for offline app packaging of the **official page artwork**, but the owner must approve the specific packaging, attribution, conversion, and distribution plan. The grant is not a license for unrelated QCF4 fonts, text datasets, or hit-region maps.

**Ayah interaction is blocked:** the ZIP supplies page artwork, not an identified, licensed ayah-region dataset. A printed page image or page number cannot identify a tapped ayah. No production reader or content import is justified yet.

## Acquisition and integrity

| Item | Observation |
|---|---|
| Publisher | King Fahd Glorious Quran Printing Complex, Al-Madinah; the [official project description](https://qurancomplex.gov.sa/mushaf-printing) says its vector pages were reviewed against printed pages under the Complex's supervision. |
| Current official source | `https://qurancomplex.gov.sa/files/downloads/1441-mushaf-hafs-ai.zip` linked by the official page on 2026-12-10. HTTP HEAD: 200, `application/zip`, `Content-Length: 443825492`, `Accept-Ranges: bytes`, `Last-Modified: 2026-11-16 12:10:36 GMT`. |
| Download | Completed 2026-12-10 into `%TEMP%/al-falah-task012-official/`, outside the repository and app assets. |
| SHA-256 | Local archive: `C2FA8D93A7C4F689B58EB32756E1AE56CD1B7CE4826F63E09723BE8B092224FB`; exactly matches the official page. No signed manifest was found on the page. |
| Internal inventory | One directory `1441-mushaf-hafs-ai/` and 604 files `001___Hafs39__DM.ai` through `604___Hafs39__DM.ai`; all 604 numeric names are unique and contiguous. No font, map, text, or separate license files in ZIP. |
| Historical package | The `1441-AI-hafs.zip` name appears in a [2020 quran_android issue](https://github.com/quran/quran_android/issues/1244) with historical official URL `https://dm.qurancomplex.gov.sa/Download/1441-AI-hafs.zip`. A direct HEAD on 2026-12-10 returned HTTP **404**; it is **not** the downloaded archive. A [third-party provenance record](https://github.com/quran-ws/quran-svg/blob/main/docs/PROVENANCE.md) reports a different size (466,430,736 bytes) and SHA-256 (`280c5d71ca16aaeeb3a343be1b92c76fa6df71d0671e202c026fde12402d9eef`) for that historical package. Its bytes were not independently verified here. Do not treat the two ZIPs as byte-identical or interchangeable. No mirror was used. |

## Representative file checks

The eight files below were extracted only to the temporary research directory. Their SHA-256 values identify the inspected bytes, not a religious validation. `pdfinfo` identifies a single PDF 1.5 page inside each `.ai` file, produced by Adobe Illustrator CC 23.1 / Adobe PDF library 15.00, with MediaBox 382.677 × 547.086 points, portrait, rotation 0, and no encryption. `pypdf` found zero PDF font resource records and zero image XObjects in these eight files; visible lettering appears to be vector outlines, though a full object-graph audit is still needed. No external font was required to rasterize the sample with Poppler.

| Page | Uncompressed bytes | SHA-256 |
|---:|---:|---|
| 1 | 393,966 | `78AA4F5DCFAB4FCF4B4B8FA8814990233320BCA72520DC0982F92034CDAAF58F` |
| 2 | 469,559 | `C48BA58F26F34E964DDE19A2C49A53DBB9C380FC66D063E23E9F8E9DA8544450` |
| 3 | 1,214,516 | `375B1FC9284E724029D9DA86DCB3779F4E6AFDEC9CA117DBA9CB58A2D9575182` |
| 100 | 908,892 | `5376494C848E00AA0D90099D5D34674D5C2BD03D2FD01512F83264124C940A97` |
| 302 | 877,856 | `FC73277D7DE10D071422B751232A1C9EEB3BD4824861C6E7628140BE1F6F7330` |
| 303 | 1,391,255 | `6683BE75BB9D737A1CEAC88911FC10C5D3418E6524FEE3E0CCBBCF727055805B` |
| 603 | 881,657 | `3228078865BF5121C03DD97D82C2DEDC91C64127A363148CD3D61DCEC626454D` |
| 604 | 790,241 | `511A9B427240A56777D2D5DDAE71ED4AF31BE5E6FA80A9BE3B7CEA807CE22437` |

Poppler rendered all eight to PNG for visual inspection. Pages 1–2 show the green opening composition; pages 3, 100, 302–303, and 603–604 visibly include text, green verse markers and borders, running headings where applicable, and printed page numbers. Page 100 also shows a side marker; pages 603–604 show multiple surah headings and Bismillah treatments. These are observations of the official files, **not** a verified comparison with a separately authenticated 1441H print copy or certification of all 604 pages. No text was transcribed, corrected, normalized, or changed.

## Rendering and interaction

The PDF-compatible vector representation can be rendered without the Illustrator application by Poppler for a private experiment. Android Flutter does not natively display PDF/AI pages as widgets; an offline production path needs either a vetted PDF renderer dependency or an approved, lossless-in-content conversion to raster/vector app assets. Conversion must preserve full page bounds, color, ornaments, and page number, with source and output hashes and visual review. A 604-page raster bundle may be large; decoded RGBA memory is roughly width × height × 4 bytes per page, so page caching must be bounded. Actual Android memory, frame time, full-production APK size, zoom clarity, and iOS behavior are **not yet measured**.

### Isolated Flutter probe

An uncommitted Flutter project at `%TEMP%/al-falah-task012-flutter-probe/` uses two private 2000-pixel-high PNG renders from official pages 1 and 3 (deliberately nonconsecutive samples). Its asset hashes are `20A547FBC02DBA055A20DD25B0CC2B282F10C53A333A5CAD94BC539DB04315AA` and `CC6BDA201ED63BC4E0CE00E34AED76BA899651C9AD18E4E229A1CF977CA9018B`. The prototype preserves the PDF MediaBox aspect ratio, displays one full page per screen, and uses `InteractiveViewer` for pinch zoom/pan. A rightward single-finger swipe at base scale advances an RTL page controller; the widget test verified the page switch. Zoomed panning is isolated from page turning. No ayah selection was implemented.

Flutter 3.50.0: `flutter pub get --offline`, `dart format lib test`, `flutter analyze` (no issues), `flutter test` (1 pass), and `flutter build apk --debug` passed for the final probe. The debug APK is 173,605,829 bytes; it is a generated debug build containing only two sample pages and is **not** a 604-page release-size estimate. No Android emulator/physical device was available for memory, frame-time, visual-legibility, or gesture testing, and no iOS build was run. At 2000 pixels high, zooming past source resolution loses sharpness, so this raster setting is not a production choice. The probe, PNGs, archive, and APK are outside the repository and production asset bundle. Poppler was a research conversion tool only; a production toolchain/dependency needs separate license and compatibility review.

The official ZIP has no page-to-ayah, line-to-ayah, word-to-ayah, glyph position, bounding box/polygon, or bidi mapping file. It has visually printed Bismillah and ornaments, but no machine-readable exclusion/interaction semantics for them. A valid layer would bind source-edition page coordinates to canonical surah/ayah IDs, support multiline and page-spanning ayahs, exclude ornaments, and transform hit regions with the exact fit/zoom/pan matrix. Candidate third-party polygons require independent origin, license, edition alignment, and every-page validation; guessed rectangles are unacceptable.

## Rights and source separation

| Component | Current evidence | Status |
|---|---|---|
| Official page artwork, including printed ornaments | [Complex publication and terms](https://qurancomplex.gov.sa/mushaf-printing), verified archive hash | `LICENSE_REVIEW — NOT APPROVED`; owner to confirm app conversion/distribution and attribution plan, edition, reviewer. |
| Canonical searchable Quran text | Not supplied by ZIP | Existing `PROPOSED — NOT APPROVED` candidate only; separate source and review required. |
| Fonts | No standalone font in ZIP; vector outlines in sampled pages | QCF4 fonts remain separately blocked by [their explicit exclusion](https://github.com/MohamadHajjRabee/quran-qcf4/blob/5130511027e769f0a8f4eeb7f00f46bde3788d60/LICENSE.md). |
| Page layout | Page composition is embedded in the official artwork | Artwork permission applies to the official copy; no machine-readable layout grant inferred. |
| Ayah mapping | None in official ZIP | `NOT SELECTED`; origin, permission, coordinate and semantic validation required. |
| Conversion/rendering tools | Poppler used locally for inspection; not bundled | Toolchain license/maintenance review required before app or build-pipeline adoption. |

The [Quran Foundation developer terms](https://api-docs.quran.com/legal/developer-terms/) conditionally permit integrated bundling of its own font/image assets with an active Developer Console account and credit, but restrict prepackaged text/data and require Content Sync for eligible offline resources. They do not authorize use of third-party QCF4 fonts or solve this app's edition and interaction requirements.

## Next gates and formal inquiry draft

1. Ask the Complex to confirm that the current SHA-256 archive is specifically the **1441H Hafs printed edition**, and identify any changes relative to historical `1441-AI-hafs.zip`.
2. Request written confirmation that distributing unmodified full-page renderings derived from these `.ai` files inside offline Android APK/AAB and future iOS IPA is within the posted computer-program grant, with any attribution/conversion conditions. Retain their reply in provenance records.
3. Obtain an authorized ayah-region dataset for these exact page bytes or a reviewed method to create one; validate all 604 pages and all verse boundaries with qualified reviewers.
4. Only then propose an app integration and asset-size/performance plan for owner approval. No production files were changed in this task.

**Draft, not sent:** “For Al-Falah, can you confirm that the archive currently linked from your Mushaf printing page (SHA-256 `C2FA8D93…2224FB`) is the 1441 AH Madinah Mushaf, Hafs edition? May we include unmodified full-page renderings of its Illustrator files inside an offline Android app and future iOS app distributed through app stores, including free or paid distribution? Are raster/PDF conversions permitted if page composition and text are unchanged? What attribution, version, update, or review conditions apply, and do you publish an official page-to-ayah region mapping for these files?” Contact listed on [the official page](https://qurancomplex.gov.sa/mushaf-printing): `info@qurancomplex.gov.sa`. Owner authorization is required before sending.
