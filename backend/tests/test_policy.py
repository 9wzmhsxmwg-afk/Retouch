import base64
import io

import pytest
from PIL import Image

from app import policy


class StubSettings:
    max_prompt_chars = 10
    max_source_megapixels = 1.0
    max_source_payload_mb = 1.0
    min_source_side_px = 320


def test_validate_prompt_rejects_banned_pattern() -> None:
    with pytest.raises(ValueError):
        policy.validate_prompt("this implies fake government id request")


def test_validate_prompt_rejects_too_long(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(policy, "get_settings", lambda: StubSettings())
    with pytest.raises(ValueError):
        policy.validate_prompt("01234567890")


def test_validate_source_image_rejects_too_small_side(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(policy, "get_settings", lambda: StubSettings())

    image = Image.new("RGB", (200, 200), color="white")
    buffer = io.BytesIO()
    image.save(buffer, format="JPEG")
    payload = base64.b64encode(buffer.getvalue()).decode("utf-8")

    with pytest.raises(ValueError):
        policy.validate_source_image(payload)
