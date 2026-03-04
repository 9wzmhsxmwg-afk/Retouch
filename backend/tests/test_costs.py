from app.costs import estimate_cost_usd, estimate_tokens
from app.schemas import AIMode


def test_estimate_tokens_increases_with_quality() -> None:
    low = estimate_tokens(AIMode.headshot, "1024x1024", "low")
    high = estimate_tokens(AIMode.headshot, "1024x1024", "high")
    assert high[1] > low[1]


def test_estimate_cost_positive() -> None:
    assert estimate_cost_usd(100, 200) > 0


def test_estimate_tokens_supports_cleanup_mode() -> None:
    cleanup = estimate_tokens(AIMode.cleanup, "1536x1024", "high")
    assert cleanup[0] > 0
    assert cleanup[1] > 0
