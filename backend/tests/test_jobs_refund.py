import datetime as dt

from sqlalchemy import create_engine, select
from sqlalchemy.orm import Session

from app.db import Base
from app.jobs import _refund_estimated_generation_quota
from app.models import AIJob, UsageLedger


def test_refund_estimated_generation_quota() -> None:
    engine = create_engine("sqlite:///:memory:")
    Base.metadata.create_all(bind=engine)

    db = Session(bind=engine)
    ledger = UsageLedger(
        user_id="user-1",
        usage_date=dt.date.today(),
        jobs_count=3,
        consumed_image_tokens=3000,
        spent_usd=1.8,
    )
    job = AIJob(
        user_id="user-1",
        mode="headshot",
        status="failed",
        source_path="/tmp/input.jpg",
        options_json="{}",
        estimated_input_tokens=1000,
        estimated_output_tokens=2000,
        estimated_cost_usd=1.2,
    )
    db.add_all([ledger, job])
    db.commit()

    _refund_estimated_generation_quota(db, job)
    db.commit()

    refreshed = db.scalar(select(UsageLedger).where(UsageLedger.user_id == "user-1"))
    assert refreshed is not None
    assert refreshed.jobs_count == 3
    assert refreshed.consumed_image_tokens == 0
    assert refreshed.spent_usd == 0.6
