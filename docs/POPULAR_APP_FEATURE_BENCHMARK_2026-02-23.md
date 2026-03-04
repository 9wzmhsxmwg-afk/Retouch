# Popular iOS Photo App Feature Benchmark (2026-02-23)

This benchmark was used to prioritize practical feature parity for Retouch's modern, photo-first editing flow.

## Sources
- Snapseed (App Store): https://apps.apple.com/us/app/snapseed/id439438619
- Picsart AI Photo Editor (App Store): https://apps.apple.com/us/app/picsart-ai-photo-editor/id587366035
- Facetune AI Photo/Video Editor (App Store): https://apps.apple.com/us/app/facetune-ai-photo-video-editor/id606310581
- VSCO Features: https://www.vsco.co/features/photo-editor
- Lightroom Mobile (Adobe): https://www.adobe.com/products/photoshop-lightroom/mobile.html
- Lightroom Mobile FAQ (Adobe): https://www.adobe.com/products/photoshop-lightroom/lightroom-mobile-faq.html

## Common features repeatedly present
- Strong preset/filter library with preview thumbnails
- One-tap auto correction and AI enhancement options
- Portrait-focused retouch tools (skin smoothing, blemish cleanup, subject emphasis)
- Advanced controls beyond basics (vibrance, tint, local contrast/clarity, haze reduction)
- Mood/detail effects (bloom/glow, grain, vignette, film-style controls)
- Fast camera workflow and direct capture entry

## Retouch implementation updates aligned to this benchmark
- Added modern interface mode with photo-first layout, keeping XP-style UI as an optional mode.
- Expanded tab model to include dedicated `Retouch` and `Pro` workflows.
- Added advanced controls to render pipeline and project model:
  - `Vibrance`, `Tint`, `Black Point`, `Clarity`, `Dehaze`, `Bloom`, `Halation`
- Added portrait retouch one-tap presets:
  - `Natural Skin`, `Soft Glam`, `Clean Beauty`, `Portrait Depth`, `Studio Face`
- Improved camera capture UX:
  - tap-to-focus and tap-to-expose targeting directly on preview
- Kept and integrated existing capabilities into the same flow:
  - filter previews, AI one-tap tools, project save/reopen, export ratio presets, copy/paste adjustments

## 2026-02-23 web refresh (App Store + official product pages)
Additional live source checks were run on 2026-02-23 to avoid stale assumptions:
- Snapseed (App Store): [https://apps.apple.com/us/app/snapseed/id439438619](https://apps.apple.com/us/app/snapseed/id439438619)
- Picsart (App Store): [https://apps.apple.com/us/app/picsart-ai-photo-editor/id587366035](https://apps.apple.com/us/app/picsart-ai-photo-editor/id587366035)
- Facetune (App Store): [https://apps.apple.com/us/app/facetune-ai-photo-video-editor/id606310581](https://apps.apple.com/us/app/facetune-ai-photo-video-editor/id606310581)
- Lightroom (Adobe): [https://www.adobe.com/products/photoshop-lightroom/mobile.html](https://www.adobe.com/products/photoshop-lightroom/mobile.html)
- VSCO (official features): [https://www.vsco.co/features/photo-editor](https://www.vsco.co/features/photo-editor)

### Feature parity additions completed from this refresh
- Full edit history undo/redo now includes adjustment state (not only drawing objects).
- Saved custom look recipes (persistent local storage) with one-tap apply/delete.
- Favorite filters workflow added (mark/unmark and quick favorite section in filter panel).
- Global editor-header undo/redo controls added for faster direct access.

## Gap signals from existing apps and direct response
Observed user pain points from community/support sources:
- Over-edited and uncanny portrait results are frequently called out by users:
  - https://www.reddit.com/r/Instagramreality/comments/1nnri4h
  - https://www.reddit.com/r/Instagramreality/comments/1clat5z
- Mobile workflow friction (sync dependence/cloud constraints/limited bulk workflow):
  - https://www.reddit.com/r/Lightroom/comments/1nqamto/lightrooms_mobile_workflow_is_unusable/
- Locked/missing tools and tier confusion in subscription workflows:
  - https://support.vsco.co/hc/en-us/articles/360000051646-Why-are-my-presets-and-tools-locked-or-missing
  - https://www.reddit.com/r/vsco/comments/1jwvjbc

Retouch differentiators implemented to address those gaps:
- `Naturalness Insight` score with risk notes for over-smoothing/over-sharpening/over-saturation.
- Face-aware analysis (`Vision` face rectangles) to make portrait risk scoring stricter when a face is detected.
- `Natural Guard` one-tap safety action that clamps risky ranges while preserving style.
- `Smart Variants` (Natural Pro / Social Pop / Cinematic Film) with live preview thumbnails.
- Local `Saved Looks` and local history stack to keep workflow resilient without cloud lock-in.
- Batch apply workflow: apply one selected look to many photos and save all outputs to Photos in one run.

## Scope note
This benchmark targets high-usage editing features shared across mainstream apps, implemented with original UI/processing recipes (no third-party LUT cloning).
