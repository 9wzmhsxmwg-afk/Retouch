from __future__ import annotations

import asyncio
import datetime as dt
from typing import Optional

from fastapi import BackgroundTasks, Depends, FastAPI, HTTPException, Query
from fastapi.responses import Response
from sqlalchemy import select
from sqlalchemy.orm import Session

from .config import get_settings
from .costs import adjust_usage, ensure_quota, estimate_cost_usd, estimate_tokens, reserve_quota
from .db import Base, SessionLocal, engine, get_db
from .jobs import claim_next_job, process_job, queue_depth
from .models import AIJob
from .policy import validate_prompt, validate_source_image
from .schemas import (
    AIJobCreateRequest,
    AIJobCreateResponse,
    AIJobResponse,
    AIMode,
    HealthResponse,
    IDTemplatePreset,
    JobStatus,
    PresetsResponse,
)
from .security import verify_api_key
from .storage import LocalStorage

app = FastAPI(title="Retouch Cloud AI API", version="1.0.0")
settings = get_settings()
storage = LocalStorage()


@app.on_event("startup")
def on_startup() -> None:
    Base.metadata.create_all(bind=engine)


async def _process_one_job_background(job_id: str) -> None:
    db = SessionLocal()
    try:
        job = db.get(AIJob, job_id)
        if job is None:
            return
        if job.status == JobStatus.queued.value:
            # Claim explicitly to enforce one worker behavior.
            claimed = claim_next_job(db)
            if claimed:
                await process_job(db, claimed)
    finally:
        db.close()


@app.get("/v1/health", response_model=HealthResponse)
def health(db: Session = Depends(get_db)) -> HealthResponse:
    return HealthResponse(ok=True, environment=settings.environment, queue_depth=queue_depth(db))


@app.get("/v1/presets", response_model=PresetsResponse)
def presets() -> PresetsResponse:
    templates = [
        IDTemplatePreset(id="KR_ID_35x45", title="Korea ID 35x45", width_px=1050, height_px=1350, background="white"),
        IDTemplatePreset(id="US_PASSPORT_2x2", title="US Passport 2x2", width_px=1200, height_px=1200, background="white"),
        IDTemplatePreset(id="EU_PASSPORT_35x45", title="EU Passport 35x45", width_px=1050, height_px=1350, background="white"),
        IDTemplatePreset(id="JP_ID_30x40", title="Japan ID 30x40", width_px=900, height_px=1200, background="white"),
        IDTemplatePreset(id="IN_PASSPORT_35x45", title="India Passport 35x45", width_px=1050, height_px=1350, background="white"),
        IDTemplatePreset(id="BR_PASSPORT_50x70", title="Brazil Passport 50x70", width_px=1500, height_px=2100, background="white"),
    ]
    return PresetsResponse(id_photo_templates=templates)


@app.post("/v1/jobs", response_model=AIJobCreateResponse)
def create_job(
    request: AIJobCreateRequest,
    background_tasks: BackgroundTasks,
    _: str = Depends(verify_api_key),
    db: Session = Depends(get_db),
    user_id: str = Query(default="anonymous", min_length=1, max_length=128),
) -> AIJobCreateResponse:
    try:
        validate_prompt(request.prompt)
        validate_source_image(request.source_image_base64)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc

    input_tokens, output_tokens = estimate_tokens(
        request.mode,
        request.options.size,
        request.options.quality,
    )
    est_cost = estimate_cost_usd(input_tokens, output_tokens)

    try:
        ledger = ensure_quota(
            db,
            user_id=user_id,
            add_jobs=1,
            add_tokens=input_tokens + output_tokens,
            add_cost_usd=est_cost,
        )
    except ValueError as exc:
        raise HTTPException(status_code=429, detail=str(exc)) from exc

    try:
        source_path = storage.save_input_base64(request.source_image_base64, suffix=".jpg")
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=400, detail="Invalid source image payload") from exc
    job = AIJob(
        user_id=user_id,
        mode=request.mode.value,
        status=JobStatus.queued.value,
        source_path=source_path,
        result_path=None,
        prompt=request.prompt,
        options_json=request.options.model_dump_json(),
        estimated_input_tokens=input_tokens,
        estimated_output_tokens=output_tokens,
        estimated_cost_usd=est_cost,
        progress_message="Queued",
    )
    db.add(job)

    reserve_quota(db, ledger, add_jobs=1, add_tokens=input_tokens + output_tokens, add_cost_usd=est_cost)
    db.commit()
    db.refresh(job)

    if settings.auto_process_job_on_submit:
        background_tasks.add_task(_process_one_job_background, job.id)

    return AIJobCreateResponse(
        job_id=job.id,
        status=JobStatus.queued,
        estimated_input_tokens=input_tokens,
        estimated_output_tokens=output_tokens,
        estimated_cost_usd=est_cost,
    )


@app.get("/v1/jobs/{job_id}", response_model=AIJobResponse)
def get_job(
    job_id: str,
    include_image: bool = Query(default=False),
    _: str = Depends(verify_api_key),
    db: Session = Depends(get_db),
) -> AIJobResponse:
    job = db.scalar(select(AIJob).where(AIJob.id == job_id))
    if job is None:
        raise HTTPException(status_code=404, detail="Job not found")

    result_b64: Optional[str] = None
    if include_image and job.status == JobStatus.completed.value and job.result_path:
        result_b64 = storage.load_base64(job.result_path)

    return AIJobResponse(
        job_id=job.id,
        mode=AIMode(job.mode),
        status=JobStatus(job.status),
        progress_message=job.progress_message,
        error_message=job.error_message,
        safety_block_reason=job.safety_block_reason,
        result_image_base64=result_b64,
        created_at=job.created_at,
        updated_at=job.updated_at,
    )


@app.get("/v1/jobs/{job_id}/result")
def get_job_result(
    job_id: str,
    _: str = Depends(verify_api_key),
    db: Session = Depends(get_db),
) -> Response:
    job = db.scalar(select(AIJob).where(AIJob.id == job_id))
    if job is None:
        raise HTTPException(status_code=404, detail="Job not found")
    if job.status != JobStatus.completed.value or not job.result_path:
        raise HTTPException(status_code=409, detail="Result is not ready")

    content = storage.load_bytes(job.result_path)
    media_type = "image/png" if job.result_path.endswith(".png") else "image/jpeg"
    return Response(content=content, media_type=media_type)


@app.post("/v1/jobs/{job_id}/cancel", response_model=AIJobResponse)
def cancel_job(
    job_id: str,
    _: str = Depends(verify_api_key),
    db: Session = Depends(get_db),
) -> AIJobResponse:
    job = db.scalar(select(AIJob).where(AIJob.id == job_id))
    if job is None:
        raise HTTPException(status_code=404, detail="Job not found")

    if job.status in {JobStatus.completed.value, JobStatus.failed.value, JobStatus.blocked.value, JobStatus.canceled.value}:
        raise HTTPException(status_code=409, detail="Job already terminal")
    if job.status == JobStatus.processing.value:
        raise HTTPException(status_code=409, detail="Cannot cancel a processing job")

    job.status = JobStatus.canceled.value
    job.progress_message = "Canceled"
    job.finished_at = dt.datetime.utcnow()
    job.updated_at = dt.datetime.utcnow()
    adjust_usage(
        db,
        user_id=job.user_id,
        token_delta=-(job.estimated_input_tokens + job.estimated_output_tokens),
        cost_delta=-job.estimated_cost_usd,
    )
    db.commit()
    db.refresh(job)

    return AIJobResponse(
        job_id=job.id,
        mode=AIMode(job.mode),
        status=JobStatus(job.status),
        progress_message=job.progress_message,
        error_message=job.error_message,
        safety_block_reason=job.safety_block_reason,
        result_image_base64=None,
        created_at=job.created_at,
        updated_at=job.updated_at,
    )


@app.post("/v1/admin/worker/run-once")
async def run_worker_once(
    _: str = Depends(verify_api_key),
    db: Session = Depends(get_db),
) -> dict[str, str]:
    job = claim_next_job(db)
    if job is None:
        return {"status": "idle"}
    await process_job(db, job)
    return {"status": "processed", "job_id": job.id}


@app.post("/v1/admin/worker/run-until-empty")
async def run_worker_until_empty(
    _: str = Depends(verify_api_key),
) -> dict[str, int]:
    processed = 0
    while True:
        db = SessionLocal()
        try:
            job = claim_next_job(db)
            if job is None:
                break
            await process_job(db, job)
            processed += 1
        finally:
            db.close()
        await asyncio.sleep(0)
    return {"processed": processed}
