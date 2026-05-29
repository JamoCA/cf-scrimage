# Cross-Engine Compatibility Status

## Summary

All three engines pass the full test suite with identical results: **167 PASS, 0 FAIL, 1 PENDING**.

The 1 PENDING is the `formatsExtra` happy-path test (requires 7 additional TwelveMonkeys codec JARs not yet included in lib/).

| Engine | Version | Result | Notes |
|--------|---------|--------|-------|
| Adobe ColdFusion | 2021 (port 8790) | 167 PASS, 0 FAIL, 1 PENDING | Baseline. JARs loaded via this.javaSettings.loadPaths |
| Lucee | 5.4.8.2 (port 8791) | 167 PASS, 0 FAIL, 1 PENDING | JARs placed in WEB-INF/lib; see lucee-notes.md |
| BoxLang | 1.13.0+54 (port 8792) | 167 PASS, 0 FAIL, 1 PENDING | JARs placed in boxlang-home/lib; see boxlang-notes.md |

## Test Files Used

Server profiles: server.json (ACF), server-lucee.json (Lucee), server-boxlang.json (BoxLang).

Tests run via: `http://localhost:<port>/tests/index.cfm`

## Verification Date

2026-05-23
