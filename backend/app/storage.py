from __future__ import annotations

import base64
import uuid
from pathlib import Path

from .config import get_settings


class LocalStorage:
    def __init__(self) -> None:
        self.settings = get_settings()
        self.incoming_dir = self.settings.storage_root / "incoming"
        self.outputs_dir = self.settings.storage_root / "outputs"
        self.incoming_dir.mkdir(parents=True, exist_ok=True)
        self.outputs_dir.mkdir(parents=True, exist_ok=True)

    def save_input_base64(self, b64_payload: str, suffix: str = ".jpg") -> str:
        raw = base64.b64decode(_strip_data_url_prefix(b64_payload), validate=False)
        filename = f"in-{uuid.uuid4()}{suffix}"
        target = self.incoming_dir / filename
        target.write_bytes(raw)
        return str(target)

    def save_output_bytes(self, content: bytes, suffix: str = ".png") -> str:
        filename = f"out-{uuid.uuid4()}{suffix}"
        target = self.outputs_dir / filename
        target.write_bytes(content)
        return str(target)

    def load_bytes(self, path: str) -> bytes:
        return Path(path).read_bytes()

    def load_base64(self, path: str) -> str:
        return base64.b64encode(self.load_bytes(path)).decode("utf-8")


def _strip_data_url_prefix(payload: str) -> str:
    if payload.startswith("data:") and "," in payload:
        return payload.split(",", 1)[1]
    return payload
