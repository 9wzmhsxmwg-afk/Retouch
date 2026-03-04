from __future__ import annotations

import datetime as dt

from sqlalchemy import select
from sqlalchemy.orm import Session

from .config import get_settings
from .models import UsageLedger
from .schemas import AIMode


SIZE_TOKEN_BASE = {
    "1024x1024": 1300,
    "1024x1536": 1700,
    "1536x1024": 1700,
}
QUALITY_MULTIPLIER = {
    "low": 0.65,
    "medium": 1.0,
    "high": 1.65,
}
MODE_OUTPUT_MULTIPLIER = {
    AIMode.headshot: 1.35,
    AIMode.style: 1.20,
    AIMode.product: 1.55,
    AIMode.id_photo: 0.80,
    AIMode.cleanup: 1.42,
}


def estimate_tokens(mode: AIMode, size: str, quality: str) -> tuple[int, int]:
    size_base = SIZE_TOKEN_BASE.get(size, 1300)
    q = QUALITY_MULTIPLIER.get(quality, 1.0)
    input_tokens = int(size_base * 0.45)
    output_tokens = int(size_base * q * MODE_OUTPUT_MULTIPLIER.get(mode, 1.0))
    return input_tokens, output_tokens


def estimate_cost_usd(input_tokens: int, output_tokens: int) -> float:
    # Conservative blended estimate for image workflow budgeting only.
    return round((input_tokens * 0.000003) + (output_tokens * 0.000012), 6)


def ensure_quota(db: Session, user_id: str, add_jobs: int, add_tokens: int, add_cost_usd: float) -> UsageLedger:
    settings = get_settings()
    today = dt.date.today()

    ledger = db.scalar(
        select(UsageLedger).where(UsageLedger.user_id == user_id, UsageLedger.usage_date == today)
    )
    if ledger is None:
        ledger = UsageLedger(user_id=user_id, usage_date=today)
        db.add(ledger)
        db.flush()

    if (ledger.jobs_count + add_jobs) > settings.max_daily_jobs_per_user:
        raise ValueError("Daily job quota exceeded")
    if (ledger.consumed_image_tokens + add_tokens) > settings.max_daily_image_tokens_per_user:
        raise ValueError("Daily image token quota exceeded")
    if (ledger.spent_usd + add_cost_usd) > settings.max_daily_spend_usd_per_user:
        raise ValueError("Daily spend quota exceeded")

    return ledger


def reserve_quota(db: Session, ledger: UsageLedger, add_jobs: int, add_tokens: int, add_cost_usd: float) -> None:
    ledger.jobs_count += add_jobs
    ledger.consumed_image_tokens += add_tokens
    ledger.spent_usd = round(ledger.spent_usd + add_cost_usd, 6)


def adjust_usage(db: Session, user_id: str, token_delta: int, cost_delta: float) -> None:
    today = dt.date.today()
    ledger = db.scalar(
        select(UsageLedger).where(UsageLedger.user_id == user_id, UsageLedger.usage_date == today)
    )
    if ledger is None:
        ledger = UsageLedger(user_id=user_id, usage_date=today)
        db.add(ledger)

    ledger.consumed_image_tokens = max(0, ledger.consumed_image_tokens + token_delta)
    ledger.spent_usd = max(0.0, round(ledger.spent_usd + cost_delta, 6))
