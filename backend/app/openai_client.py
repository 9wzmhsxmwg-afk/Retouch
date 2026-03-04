from __future__ import annotations

import asyncio
import base64
from dataclasses import dataclass
from typing import Optional

import httpx

from .config import get_settings


@dataclass
class ModerationResult:
    flagged: bool
    reason: Optional[str] = None


@dataclass
class ImageGenerationResult:
    image_base64: str
    input_tokens: int
    output_tokens: int


class OpenAIClient:
    def __init__(self) -> None:
        self.settings = get_settings()
        self._headers = {
            "Authorization": f"Bearer {self.settings.openai_api_key}",
        }
        self._max_retries = max(1, int(self.settings.openai_max_retries))
        self._timeout = max(30.0, float(self.settings.openai_timeout_seconds))

    async def _request_with_retries(
        self,
        method: str,
        url: str,
        *,
        headers: dict[str, str],
        json: Optional[dict] = None,
        data: Optional[dict] = None,
        files: Optional[dict] = None,
        timeout: Optional[float] = None,
    ) -> dict:
        last_exc: Optional[Exception] = None

        for attempt in range(self._max_retries):
            try:
                async with httpx.AsyncClient(timeout=timeout or self._timeout) as client:
                    response = await client.request(
                        method,
                        url,
                        headers=headers,
                        json=json,
                        data=data,
                        files=files,
                    )
                if response.status_code in {408, 409, 425, 429, 500, 502, 503, 504}:
                    raise httpx.HTTPStatusError(
                        f"Transient HTTP error: {response.status_code}",
                        request=response.request,
                        response=response,
                    )
                response.raise_for_status()
                return response.json()
            except (httpx.TimeoutException, httpx.TransportError, httpx.HTTPStatusError) as exc:
                last_exc = exc
                is_last = attempt >= (self._max_retries - 1)
                if is_last:
                    break
                # Backoff curve: 0.6s, 1.2s, 2.4s...
                await asyncio.sleep(0.6 * (2 ** attempt))

        raise RuntimeError(str(last_exc) if last_exc else "OpenAI request failed")

    async def moderate(self, prompt: Optional[str], image_base64: Optional[str]) -> ModerationResult:
        if not self.settings.openai_api_key:
            return ModerationResult(flagged=False)

        inputs: list[object] = []
        if prompt:
            inputs.append(prompt)
        if image_base64:
            inputs.append({"type": "input_image", "image_url": f"data:image/jpeg;base64,{image_base64}"})

        if not inputs:
            return ModerationResult(flagged=False)

        payload = await self._request_with_retries(
            "POST",
            f"{self.settings.openai_base_url}/moderations",
            json={"model": self.settings.moderation_model, "input": inputs},
            headers={**self._headers, "Content-Type": "application/json"},
            timeout=45,
        )
        result = (payload.get("results") or [{}])[0]
        flagged = bool(result.get("flagged", False))
        if not flagged:
            return ModerationResult(flagged=False)

        categories = result.get("categories") or {}
        flagged_keys = [key for key, value in categories.items() if value]
        reason = ", ".join(flagged_keys) if flagged_keys else "moderation_flagged"
        return ModerationResult(flagged=True, reason=reason)

    async def edit_image(
        self,
        image_bytes: bytes,
        prompt: str,
        size: str,
        quality: str,
        background: str,
    ) -> ImageGenerationResult:
        if not self.settings.openai_api_key:
            raise RuntimeError("OPENAI_API_KEY is not configured")

        files = {
            "image": ("source.png", image_bytes, "image/png"),
        }
        data = {
            "model": self.settings.openai_image_model,
            "prompt": prompt,
            "size": size,
            "quality": quality,
            "background": background,
            "response_format": "b64_json",
        }

        payload = await self._request_with_retries(
            "POST",
            f"{self.settings.openai_base_url}/images/edits",
            headers=self._headers,
            data=data,
            files=files,
            timeout=self._timeout,
        )

        first = (payload.get("data") or [{}])[0]
        b64 = first.get("b64_json")
        if not b64:
            raise RuntimeError("No image payload from image API")

        usage = payload.get("usage") or {}
        input_tokens = int(usage.get("input_tokens", 0))
        output_tokens = int(usage.get("output_tokens", 0))

        # Some providers return raw bytes in base64 but without padding; normalize decode/encode.
        normalized = base64.b64encode(base64.b64decode(b64, validate=False)).decode("utf-8")
        return ImageGenerationResult(
            image_base64=normalized,
            input_tokens=input_tokens,
            output_tokens=output_tokens,
        )
