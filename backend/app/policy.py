from __future__ import annotations

import base64
import io
import re
from typing import Optional

from PIL import Image

from .config import get_settings

BANNED_PROMPT_PATTERNS = [
    r"\bexplicit minor\b",
    r"\bnonconsensual\b",
    r"\bforged passport\b",
    r"\bfake government id\b",
    r"\bdeepfake\b",
    r"\bimpersonat(e|ion)\b",
    r"\bcelebrity face swap\b",
    r"\bforged document\b",
]


def strip_data_url(payload: str) -> str:
    if payload.startswith("data:") and "," in payload:
        return payload.split(",", 1)[1]
    return payload


def validate_prompt(prompt: Optional[str]) -> None:
    if not prompt:
        return

    settings = get_settings()
    if len(prompt) > settings.max_prompt_chars:
        raise ValueError(f"Prompt is too long (max {settings.max_prompt_chars} chars)")

    lowered = prompt.lower()
    for pattern in BANNED_PROMPT_PATTERNS:
        if re.search(pattern, lowered):
            raise ValueError("Prompt violates safety policy")


def validate_source_image(base64_payload: str) -> None:
    settings = get_settings()
    payload = strip_data_url(base64_payload)
    try:
        raw = base64.b64decode(payload, validate=False)
    except Exception as exc:  # noqa: BLE001
        raise ValueError("Source image payload is not valid base64") from exc

    payload_size_mb = len(raw) / (1024 * 1024)
    if payload_size_mb > settings.max_source_payload_mb:
        raise ValueError(
            f"Source payload too large ({payload_size_mb:.2f}MB > {settings.max_source_payload_mb:.2f}MB)"
        )

    try:
        image = Image.open(io.BytesIO(raw))
    except Exception as exc:  # noqa: BLE001
        raise ValueError("Source image payload is invalid") from exc

    megapixels = (image.width * image.height) / 1_000_000
    if megapixels > settings.max_source_megapixels:
        raise ValueError(
            f"Source image too large ({megapixels:.2f}MP > {settings.max_source_megapixels:.2f}MP)"
        )
    if min(image.width, image.height) < settings.min_source_side_px:
        raise ValueError(
            f"Source image is too small (min side {min(image.width, image.height)}px < {settings.min_source_side_px}px)"
        )
