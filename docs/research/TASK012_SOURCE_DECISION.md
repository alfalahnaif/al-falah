# Task 012 — source decision for owner review

**Date:** 2026-12-10. **Decision status:** research recommendation, not owner approval.

## Recommendation

Use the [current King Fahd Complex Hafs Illustrator archive](https://qurancomplex.gov.sa/mushaf-printing) as the **authoritative page-artwork candidate** for the 1441H feasibility path. The official archive was downloaded from the page's own link and its 443,825,492 bytes match the published SHA-256 `C2FA8D93A7C4F689B58EB32756E1AE56CD1B7CE4826F63E09723BE8B092224FB`. It contains 604 numbered pages and eight inspected pages render with their original decorative composition. This is stronger provenance and visual fidelity evidence than the glyph or derivative SVG candidates. It does not select a canonical text dataset, font, or ayah map.

## Scope decisions

| Question | Decision |
|---|---|
| Private research use | **GO for the completed two-page isolated rendering probe** under the posted free computer-program usage terms. The probe passed its widget test, analyzer, and debug APK build. Keep temporary files outside production assets and do not distribute the experiment. |
| Distributed Android/iOS app | **NO-GO now.** The posted grant supports computer-program use of the described artwork, but the owner still must approve this exact archive, conversion, attribution and packaging interpretation; qualified review and complete content provenance remain missing. |
| Exact 1441H identity | **CONDITIONAL.** Filename and archive directory say `1441`, but the current official page says Hafs without an explicit year; obtain a publisher cross-reference to the printed edition and reconcile the historical `1441-AI-hafs.zip` (its official endpoint now returns 404, and a third party reports a different hash) with the current archive. |
| Interactive ayah selection | **BLOCKED.** The official ZIP has no ayah mapping or hit regions. Third-party polygons are a lead, not verified for these exact pages. No synthetic or approximate coordinates may be used. |
| Primary renderer adoption | **NO-GO until gates close.** A PDF/vector or faithful raster path is technically plausible, but Android memory, size, zoom, iOS and 604-page validation are unmeasured. |

## Required owner approvals and safe next task

The owner must approve the exact archive/version and edition evidence, documented redistribution/conversion/attribution terms, an independently sourced and licensed ayah map (or its reviewed creation process), qualified religious review plan, and any rendering dependency or build conversion pipeline before app integration. The [formal inquiry draft](TASK012_OFFICIAL_MUSHAF_ASSET_AUDIT.md) may be sent only after owner authorization.

**Safe next task:** obtain the Complex's written edition/app-use clarification and investigate a licensed ayah-region source against the official 604 page coordinate system. Keep all work in research; do not modify the production Quran reader.
