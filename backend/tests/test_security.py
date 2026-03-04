import pytest
from fastapi import HTTPException
from starlette.requests import Request

from app import security


class StubSettings:
    api_key_header_name = "x-custom-key"
    parsed_api_keys = {"valid-key"}


def _make_request(headers: list[tuple[str, str]]) -> Request:
    scope = {
        "type": "http",
        "headers": [(k.encode("utf-8"), v.encode("utf-8")) for k, v in headers],
    }
    return Request(scope)


def test_verify_api_key_accepts_configured_header(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(security, "get_settings", lambda: StubSettings())
    request = _make_request([("x-custom-key", "valid-key")])
    assert security.verify_api_key(request) == "valid-key"


def test_verify_api_key_rejects_invalid_key(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(security, "get_settings", lambda: StubSettings())
    request = _make_request([("x-custom-key", "wrong-key")])
    with pytest.raises(HTTPException) as exc:
        security.verify_api_key(request)
    assert exc.value.status_code == 401
