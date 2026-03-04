# Cloud AI Implementation (2026-03-01)

## Scope completed
- Added production-leaning backend under `backend/`:
  - FastAPI API (`backend/app/main.py`)
  - SQLAlchemy job + usage ledger models (`backend/app/models.py`)
  - Queue claim/process workflow (`backend/app/jobs.py`)
  - OpenAI moderation + image edit client (`backend/app/openai_client.py`)
  - Mode pipelines: `headshot`, `style`, `product`, `id_photo` (`backend/app/pipelines.py`)
  - Quota + cost controls (`backend/app/costs.py`)
  - Policy guards (`backend/app/policy.py`)
  - Worker loop (`backend/app/worker.py`)
- Added iOS cloud integration:
  - Cloud models (`Retouch/Models/CloudAIModels.swift`)
  - Cloud service client (`Retouch/Services/CloudAIService.swift`)
  - ViewModel orchestration (`Retouch/ViewModels/EditorViewModel.swift`)
  - AI panel cloud controls + settings fields (`Retouch/ContentView.swift`)

## Runtime flow
1. iOS uploads source image as base64 with mode/options to `POST /v1/jobs`.
2. Backend validates prompt/image + checks quota reserve.
3. Job is queued and optionally auto-processed in background.
4. Worker runs moderation then mode pipeline.
5. Result is stored and job is marked completed.
6. iOS polls `GET /v1/jobs/{id}?include_image=true` until terminal and swaps editor source to generated image.

## Verified locally
- iOS build: `xcodebuild ... build` succeeded.
- iOS tests: `xcodebuild ... -only-testing:RetouchTests test` succeeded.
- Backend syntax: `python3 -m py_compile backend/app/*.py` succeeded.
- Backend tests: `pytest -q` -> `7 passed`.
- Backend health smoke: `GET /v1/health` -> `200`.

## Stability hardening added
- Fixed background queue claim bug where claimed jobs could stay `processing` without execution.
- Added HTTP 400 conversion for prompt/image validation errors.
- Added queued cancel budget refund and blocked/failed budget refund logic.
- Enforced configurable API key header validation with constant-time key compare.
- Added regression tests for quota refund, policy guards, and API key verification.

## OpenAI API references used
- Responses API overview: https://platform.openai.com/docs/api-reference/responses/create
- Image API overview (generation/edit): https://platform.openai.com/docs/guides/image-generation
- Moderations API: https://platform.openai.com/docs/api-reference/moderations/create
