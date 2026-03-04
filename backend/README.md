# Retouch Cloud AI Backend

Production-leaning baseline backend for cloud image generation workflows:
- Job queue with worker claim/process lifecycle
- Safety checks (prompt policy + moderation API)
- Daily quota / cost budgeting controls
- Mode-specific pipelines: `headshot`, `style`, `product`, `id_photo`, `cleanup`

## Quick Start

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```

Worker (optional separate process):
```bash
source .venv/bin/activate
python -m app.worker
```

## Environment
Create `.env`:

```env
ENVIRONMENT=development
DATABASE_URL=sqlite:///./retouch_ai.db
OPENAI_API_KEY=YOUR_OPENAI_API_KEY
ALLOWED_API_KEYS=dev-local-key
AUTO_PROCESS_JOB_ON_SUBMIT=true
OPENAI_MAX_RETRIES=3
OPENAI_TIMEOUT_SECONDS=180
MAX_DAILY_JOBS_PER_USER=120
MAX_DAILY_IMAGE_TOKENS_PER_USER=250000
MAX_DAILY_SPEND_USD_PER_USER=40
```

## Main Endpoints
- `GET /v1/health`
- `GET /v1/presets`
- `POST /v1/jobs?user_id=demo` (requires `x-retouch-key`)
- `GET /v1/jobs/{job_id}`
- `GET /v1/jobs/{job_id}/result`
- `POST /v1/jobs/{job_id}/cancel`
- `POST /v1/admin/worker/run-once`

## Operational Behaviors
- `POST /v1/jobs` returns `400` for invalid prompt/image payloads and `429` for quota overflow.
- `POST /v1/jobs/{job_id}/cancel` supports queued jobs only (`processing` jobs return `409`).
- When a job is blocked/failed/canceled before completion, reserved token/cost quota is refunded.
- API key header name is configurable via `API_KEY_HEADER_NAME` (default: `x-retouch-key`).

## Security / Policy Notes
- API key gate for all mutation and read endpoints
- Prompt length + blocked phrase checks
- OpenAI moderation before generation
- Quota guardrails for jobs/tokens/spend

## iOS App Integration Keys
The iOS app reads these user defaults keys from Settings screen:
- `retouch.ai.backend.url` (example: `http://127.0.0.1:8000`)
- `retouch.ai.backend.apiKey` (example: `dev-local-key`)
