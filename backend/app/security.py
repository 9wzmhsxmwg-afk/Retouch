from __future__ import annotations

import secrets

from fastapi import HTTPException, Request, status

from .config import get_settings


def verify_api_key(request: Request) -> str:
    settings = get_settings()
    candidate = request.headers.get(settings.api_key_header_name)
    if not candidate:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid API key")

    for key in settings.parsed_api_keys:
        if secrets.compare_digest(candidate, key):
            return candidate

    raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid API key")
