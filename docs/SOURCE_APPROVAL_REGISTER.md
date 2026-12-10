# Source Approval Register

**Rule:** No source may be bundled into a release until its status is `APPROVED` and the owner has explicitly approved it.

| Content | Candidate | Status | Required next action |
|---|---|---|---|
| Quran text | Tanzil Uthmani text — owner-selected direction | PROPOSED / OWNER_SELECTED / VALIDATION_PENDING — NOT APPROVED | Verify exact type/version, source hash, terms, edition match, attribution, and qualified review before import |
| Quran metadata | Tanzil metadata / other exact source | NOT SELECTED | Verify source and mapping license |
| Quran chapter metadata | QCF4 index.json; README credits Quran.com-derived data | LICENSE_REVIEW — NOT APPROVED | Identify exact upstream dataset/version and applicable original terms |
| Quran font | QCF4 repository fonts are a candidate, not selected | LICENSE_REVIEW — NOT APPROVED | Obtain original rights-holder permission for exact TTF/WOFF2 files and offline Android/iOS distribution |
| Quran page/layout JSON | QCF4 repository, pinned commit 5130511027e769f0a8f4eeb7f00f46bde3788d60 | LICENSE_REVIEW — NOT APPROVED | Verify original provenance, 1441H edition match, source rights, and independent review |
| Quran verse/page/line mapping | QCF4 verses.json, same pinned commit | LICENSE_REVIEW — NOT APPROVED | Verify underlying mapping rights, all boundaries, and page-spanning cases |
| QBSML font and ornaments | QCF4 repository candidate, not selected | LICENSE_REVIEW — NOT APPROVED | Obtain separate font/ornament rights and verify official edition placement |
| Official Mushaf page art | King Fahd Complex current Hafs Illustrator archive — owner-selected direction; official SHA-256 verified 2026-12-10 | LICENSE_REVIEW / OWNER_SELECTED / VALIDATION_PENDING — NOT APPROVED | Confirm explicit 1441H print-edition match, owner-approved offline Android/iOS conversion/distribution and attribution plan, qualified page review, and separate hit-region source; see [Task 012 audit](research/TASK012_OFFICIAL_MUSHAF_ASSET_AUDIT.md) |
| Official page ornaments | Embedded in the same Complex Illustrator page artwork | LICENSE_REVIEW — NOT APPROVED | Preserve original complete page composition; verify edition and app-use plan with page artwork; do not substitute separate QBSML ornaments |
| Official page ayah hit regions | None in the official archive | NOT SELECTED | Locate licensed regions tied to exact official page coordinates and independently validate all ayah boundaries |
| Candidate ayah polygons | quran-ws/quran-svg Hafs/KFQC at `ad3dfc17a2853635e3ed566ebce9f6d3cad8d478` | LICENSE_REVIEW / VALIDATION_PENDING — NOT APPROVED | Resolve page 2 polygon overlap and historical/current archive relation; validate every page, ID, boundary, and app packaging rights; see [Task 013 audit](research/TASK013_AYAH_MAPPING_AUDIT.md) |
| Translation | QuranEnc candidate | PROPOSED — NOT APPROVED | Select exact translator/version and review terms |
| Tafsir | None | NOT SELECTED | Identify exact edition, rights, qualified review |
| Adhkar | None | NOT SELECTED | Identify source edition, references, rights, review |
| Hadith | None | NOT SELECTED | Identify collection/edition, grading references, rights, review |
| Audio recitations | None | NOT SELECTED | Identify rights holder and offline redistribution permission |

## Tanzil candidate notes
Official terms: https://tanzil.net/docs/Text_License  
Download: https://tanzil.net/download/

Published terms allow verbatim distribution, prohibit changing the text, require clear source attribution and a link to Tanzil, and require the copyright notice in copies and substantial derived files. The download page identifies Version 1.1 (February 2021); check the official page for updates before release.

This is a candidate only. It is not owner-approved for this project yet.

## QCF4 and official-art candidate notes (researched 2026-11-21)

The [pinned QCF4 README](https://github.com/MohamadHajjRabee/quran-qcf4/blob/5130511027e769f0a8f4eeb7f00f46bde3788d60/README.md) claims a 1441H Hafs package. A [Git tree metadata check](https://api.github.com/repos/MohamadHajjRabee/quran-qcf4/git/trees/5130511027e769f0a8f4eeb7f00f46bde3788d60?recursive=1) found 604 numbered page JSON paths. This establishes file inventory only, not edition accuracy, Quran text correctness, or permission. The [repository license](https://github.com/MohamadHajjRabee/quran-qcf4/blob/5130511027e769f0a8f4eeb7f00f46bde3788d60/LICENSE.md) names the JSON/schema files under MIT and explicitly excludes all font files from that grant.

The [King Fahd Complex's vector-page project](https://qurancomplex.gov.sa/mushaf-printing) publishes computer-use terms for its own digital page product. Its relationship to the GitHub QCF4 package remains unverified. See [Task 002 audit](research/QURAN_1441_SOURCE_AUDIT.md) and [licensing matrix](research/LICENSING_MATRIX.md). No candidate is approved or bundled.

## Task 012 official archive update (2026-12-10)

The [current official download page](https://qurancomplex.gov.sa/mushaf-printing) links `1441-mushaf-hafs-ai.zip` (443,825,492 bytes) and publishes SHA-256 `C2FA8D93A7C4F689B58EB32756E1AE56CD1B7CE4826F63E09723BE8B092224FB`. A temporary download matched this hash; its ZIP has 604 `.ai` pages. The page grants free use of the described Illustrator copy in computer programs and other stated uses, but it does not explicitly print the edition year or supply ayah hit regions. The historical `1441-AI-hafs.zip` endpoint returned HTTP 404 and its reported size/hash differ from the current archive; its bytes were not acquired. See the [asset audit](research/TASK012_OFFICIAL_MUSHAF_ASSET_AUDIT.md), [renderer comparison](research/TASK012_RENDERER_COMPARISON.md), and [source decision](research/TASK012_SOURCE_DECISION.md). Existing Quran text, font, mapping, and owner approval restrictions remain in force.

## Task 013 mapping update (2026-12-10)

The owner selected the current official artwork and Tanzil Uthmani text as source directions, with validation still pending. The [pinned quran-ws mapping](https://github.com/quran-ws/quran-svg/tree/ad3dfc17a2853635e3ed566ebce9f6d3cad8d478) has CC BY 4.0 author-created metadata under its [LICENSE](https://github.com/quran-ws/quran-svg/blob/ad3dfc17a2853635e3ed566ebce9f6d3cad8d478/LICENSE), separate from publisher artwork. Eight sample pages showed promising geometric alignment with official ink and markers, but page 2 has overlapping candidate ayah regions. Its historical source archive differs in size/hash from the current official archive. The mapping remains unapproved for interaction; see [audit](research/TASK013_AYAH_MAPPING_AUDIT.md), [geometry validation](research/TASK013_GEOMETRY_VALIDATION.md), and [decision](research/TASK013_INTERACTIVE_READER_DECISION.md). `OWNER_SELECTED` records direction only and does not override the content policy's `PROPOSED` or `LICENSE_REVIEW` approval gates.

## Task 013.1 geometry exception update (2026-12-10)

The [read-only follow-up audit](research/TASK013_1_POLYGON_OVERLAP_INVESTIGATION.md) of all 604 pinned Hafs mapping files found an exact **262.8936 square SVG-unit** positive-area intersection between the source regions labeled `2:4` and `2:5` on page 2. It also detected self-intersecting source rings at page 1 `1:6` and page 2 `2:2`. These are geometric defects or ambiguities, **not** independently verified religious-content errors. The historical source archive remains unavailable for a byte/geometry comparison with the current official archive. Keep the polygon source `LICENSE_REVIEW / VALIDATION_PENDING — NOT APPROVED`; do not enable ayah selection or modify the source polygons pending qualified review and owner decision.
