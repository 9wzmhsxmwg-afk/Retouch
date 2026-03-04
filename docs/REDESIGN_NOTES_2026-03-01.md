# Redesign Notes (2026-03-01)

## Goal
- Shift Retouch to a modern, global-first AI photo results workflow.
- Keep canvas large, controls floating, and materials highly transparent.

## External references checked
- Apple Human Interface Guidelines (Design): https://developer.apple.com/design/human-interface-guidelines/
- Apple Human Interface Guidelines (Materials): https://developer.apple.com/design/human-interface-guidelines/materials
- Apple Design resources overview: https://developer.apple.com/design/
- Existing benchmark already in repo: `docs/POPULAR_APP_FEATURE_BENCHMARK_2026-02-23.md`

## Applied decisions in app
- Home now leads with 4 intent modes: Headshot, Style, Product, ID Photo.
- Quick mode flow: select mode -> pick photo -> open editor with mode recipe pre-applied.
- Main cards and dock use lighter liquid-glass opacity for higher background visibility.
- Editor image bottom inset now follows real dock height so photo is not hidden by expanded tools.
- Scroll layout now locks to viewport width to avoid horizontal clipping/cutoff artifacts.

## Follow-up candidates
- Add Custom Product Page oriented labels/screenshots for each mode.
- Add mode-specific export defaults (e.g., ID photo ratio presets).
- Add mode-specific onboarding chips in editor top bar.
