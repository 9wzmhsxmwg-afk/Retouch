from __future__ import annotations

import datetime as dt
import json
from typing import Optional

from sqlalchemy import select, update
from sqlalchemy.orm import Session

from .costs import adjust_usage, estimate_cost_usd, estimate_tokens
from .models import AIJob
from .openai_client import OpenAIClient
from .pipelines import ModePipeline
from .schemas import AIMode, AIJobOptions, JobStatus
from .storage import LocalStorage


def claim_next_job(db: Session) -> Optional[AIJob]:
    candidate = db.scalar(
        select(AIJob)
        .where(AIJob.status == JobStatus.queued.value)
        .order_by(AIJob.created_at.asc())
        .limit(1)
    )
    if candidate is None:
        return None

    claimed = db.execute(
        update(AIJob)
        .where(AIJob.id == candidate.id, AIJob.status == JobStatus.queued.value)
        .values(
            status=JobStatus.processing.value,
            started_at=dt.datetime.utcnow(),
            progress_message="Job claimed by worker",
            updated_at=dt.datetime.utcnow(),
        )
    )
    if claimed.rowcount == 0:
        return None

    db.commit()
    return db.get(AIJob, candidate.id)


async def process_job(db: Session, job: AIJob) -> None:
    storage = LocalStorage()
    openai = OpenAIClient()
    pipeline = ModePipeline(openai)

    try:
        db.execute(
            update(AIJob)
            .where(AIJob.id == job.id)
            .values(progress_message="Running moderation")
        )
        db.commit()

        source_bytes = storage.load_bytes(job.source_path)
        options = AIJobOptions(**json.loads(job.options_json))
        mode = AIMode(job.mode)

        moderation = await openai.moderate(prompt=job.prompt, image_base64=storage.load_base64(job.source_path))
        if moderation.flagged:
            db.execute(
                update(AIJob)
                .where(AIJob.id == job.id)
                .values(
                    status=JobStatus.blocked.value,
                    safety_block_reason=moderation.reason or "moderation_flagged",
                    progress_message="Blocked by policy",
                    actual_input_tokens=0,
                    actual_output_tokens=0,
                    actual_cost_usd=0.0,
                    finished_at=dt.datetime.utcnow(),
                    updated_at=dt.datetime.utcnow(),
                )
            )
            _refund_estimated_generation_quota(db, job)
            db.commit()
            return

        db.execute(
            update(AIJob)
            .where(AIJob.id == job.id)
            .values(progress_message="Generating image")
        )
        db.commit()

        result = await pipeline.run(
            mode=mode,
            source_bytes=source_bytes,
            prompt=job.prompt,
            options=options,
        )

        output_path = storage.save_output_bytes(result.output_bytes, suffix=result.output_suffix)

        actual_input = result.input_tokens
        actual_output = result.output_tokens
        if actual_input == 0 and actual_output == 0:
            fallback_in, fallback_out = estimate_tokens(mode, options.size, options.quality)
            actual_input, actual_output = fallback_in, fallback_out
        actual_cost = estimate_cost_usd(actual_input, actual_output)

        db.execute(
            update(AIJob)
            .where(AIJob.id == job.id)
            .values(
                status=JobStatus.completed.value,
                result_path=output_path,
                progress_message="Completed",
                actual_input_tokens=actual_input,
                actual_output_tokens=actual_output,
                actual_cost_usd=actual_cost,
                finished_at=dt.datetime.utcnow(),
                updated_at=dt.datetime.utcnow(),
            )
        )
        db.commit()

        # Delta correction against reserved estimates.
        delta_tokens = (actual_input + actual_output) - (job.estimated_input_tokens + job.estimated_output_tokens)
        delta_cost = actual_cost - job.estimated_cost_usd
        adjust_usage(db, user_id=job.user_id, token_delta=delta_tokens, cost_delta=delta_cost)
        db.commit()

    except Exception as exc:  # noqa: BLE001
        db.execute(
            update(AIJob)
            .where(AIJob.id == job.id)
            .values(
                status=JobStatus.failed.value,
                error_message=str(exc),
                progress_message="Failed",
                actual_input_tokens=0,
                actual_output_tokens=0,
                actual_cost_usd=0.0,
                finished_at=dt.datetime.utcnow(),
                updated_at=dt.datetime.utcnow(),
            )
        )
        _refund_estimated_generation_quota(db, job)
        db.commit()


def queue_depth(db: Session) -> int:
    try:
        return len(db.scalars(select(AIJob.id).where(AIJob.status == JobStatus.queued.value)).all())
    except Exception:  # noqa: BLE001
        return 0


def _refund_estimated_generation_quota(db: Session, job: AIJob) -> None:
    # Keep daily jobs_count as-is (attempt was still consumed), but refund reserved generation budget.
    adjust_usage(
        db,
        user_id=job.user_id,
        token_delta=-(job.estimated_input_tokens + job.estimated_output_tokens),
        cost_delta=-job.estimated_cost_usd,
    )
