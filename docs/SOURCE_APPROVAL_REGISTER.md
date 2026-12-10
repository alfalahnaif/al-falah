# Source Approval Register

**Rule:** No source may be bundled into a release until its status is `APPROVED` and the owner has explicitly approved it.

| Content | Candidate | Status | Required next action |
|---|---|---|---|
| Quran text | Tanzil Project | PROPOSED — NOT APPROVED | Owner review exact text type/version, terms, attribution, validation |
| Quran metadata | Tanzil metadata / other exact source | NOT SELECTED | Verify source and mapping license |
| Quran chapter metadata | QCF4 index.json; README credits Quran.com-derived data | LICENSE_REVIEW — NOT APPROVED | Identify exact upstream dataset/version and applicable original terms |
| Quran font | QCF4 repository fonts are a candidate, not selected | LICENSE_REVIEW — NOT APPROVED | Obtain original rights-holder permission for exact TTF/WOFF2 files and offline Android/iOS distribution |
| Quran page/layout JSON | QCF4 repository, pinned commit 5130511027e769f0a8f4eeb7f00f46bde3788d60 | LICENSE_REVIEW — NOT APPROVED | Verify original provenance, 1441H edition match, source rights, and independent review |
| Quran verse/page/line mapping | QCF4 verses.json, same pinned commit | LICENSE_REVIEW — NOT APPROVED | Verify underlying mapping rights, all boundaries, and page-spanning cases |
| QBSML font and ornaments | QCF4 repository candidate, not selected | LICENSE_REVIEW — NOT APPROVED | Obtain separate font/ornament rights and verify official edition placement |
| Official Mushaf page art | King Fahd Complex current Hafs Illustrator archive, official SHA-256 verified 2026-12-10 | LICENSE_REVIEW — NOT APPROVED | Confirm explicit 1441H print-edition match, owner-approved offline Android/iOS conversion/distribution and attribution plan, qualified page review, and separate hit-region source; see [Task 012 audit](research/TASK012_OFFICIAL_MUSHAF_ASSET_AUDIT.md) |
| Official page ornaments | Embedded in the same Complex Illustrator page artwork | LICENSE_REVIEW — NOT APPROVED | Preserve original complete page composition; verify edition and app-use plan with page artwork; do not substitute separate QBSML ornaments |
| Official page ayah hit regions | None in the official archive | NOT SELECTED | Locate licensed regions tied to exact official page coordinates and independently validate all ayah boundaries |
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
