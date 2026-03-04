from __future__ import annotations

from functools import lru_cache
from pathlib import Path

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    environment: str = "development"
    database_url: str = "sqlite:///./retouch_ai.db"
    storage_root: Path = Path("./storage")

    # Use a comma-separated value for multiple keys.
    allowed_api_keys: str = Field(default="dev-local-key")
    api_key_header_name: str = Field(default="x-retouch-key")

    openai_api_key: str = ""
    openai_base_url: str = "https://api.openai.com/v1"
    openai_image_model: str = "gpt-image-1"
    moderation_model: str = "omni-moderation-latest"
    openai_timeout_seconds: float = 180.0
    openai_max_retries: int = 3

    worker_poll_interval_seconds: float = 1.0
    auto_process_job_on_submit: bool = True

    max_prompt_chars: int = 800
    max_source_megapixels: float = 40.0
    max_source_payload_mb: float = 20.0
    min_source_side_px: int = 320
    max_daily_jobs_per_user: int = 120
    max_daily_image_tokens_per_user: int = 250_000
    max_daily_spend_usd_per_user: float = 40.0

    signed_result_ttl_seconds: int = 60 * 15

    @property
    def parsed_api_keys(self) -> set[str]:
        return {part.strip() for part in self.allowed_api_keys.split(",") if part.strip()}


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    return Settings()
