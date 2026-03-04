from __future__ import annotations

import asyncio

from .config import get_settings
from .db import SessionLocal
from .jobs import claim_next_job, process_job


async def worker_loop() -> None:
    settings = get_settings()
    while True:
        db = SessionLocal()
        try:
            job = claim_next_job(db)
            if job is not None:
                await process_job(db, job)
            else:
                await asyncio.sleep(settings.worker_poll_interval_seconds)
        finally:
            db.close()


if __name__ == "__main__":
    asyncio.run(worker_loop())
