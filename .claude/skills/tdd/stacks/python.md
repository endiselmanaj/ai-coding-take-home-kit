# Python — TDD Stack Guide

## Test stack

- **pytest** for the runner. Use `@pytest.mark` for categorization.
- **pytest-asyncio** for async test support (`@pytest.mark.asyncio`).
- Standard `assert` statements — pytest's introspection provides clear failure messages without a separate assertion library.
- **Fakes over mocks.** Write fake classes in a `tests/fakes.py` module. Use `unittest.mock` only at true external boundaries.
- **Testcontainers** (`testcontainers-python`) for integration tests needing a real database.
- **httpx.AsyncClient** with `ASGITransport` for FastAPI/Starlette integration tests.
- **respx** for mocking outbound HTTP calls (httpx-based).
- **moto** (`@mock_aws`) for AWS service mocking (S3, DynamoDB, SQS, etc.).

## Test structure example

```python
import pytest
from httpx import AsyncClient, ASGITransport
from app.main import app

@pytest.mark.asyncio
async def test_get_summary_no_items_returns_zeros(db, auth_cookie):
    client = AsyncClient(transport=ASGITransport(app=app), base_url="http://test")

    response = await client.get(
        "/api/customers/42/summary",
        cookies=auth_cookie,
    )

    assert response.status_code == 200
    data = response.json()
    assert data["total_items"] == 0
    assert data["total_spend"] == 0.0
    assert data["last_order_at"] is None
```

## The over-mocking anti-pattern (refuse to write this)

```python
# REFUSE — this test passes if the service is empty.
from unittest.mock import AsyncMock, MagicMock

mock_repo = AsyncMock()
mock_repo.get_by_customer.return_value = []
mock_mapper = MagicMock()
mock_mapper.to_summary.return_value = SummaryDto(total_spend=999)

sut = SummaryService(mock_repo, mock_mapper)
result = await sut.get_summary(42)

assert result.total_spend == 999  # proves nothing
```

If you find yourself patching internal services with `MagicMock` or `AsyncMock`, switch to an integration test with `httpx.AsyncClient` against the real app.

## The integration test pattern (use this instead)

```python
@pytest.mark.asyncio
async def test_summary_aggregates_correctly(client, db, auth_cookie, seed_orders):
    await seed_orders(
        customer_id=42,
        orders=[
            {"category": "TYRES", "total": 200.0},
            {"category": "TYRES", "total": 150.0},
            {"category": "BATTERY", "total": 800.0},
        ],
    )

    response = await client.get(
        "/api/customers/42/summary",
        cookies=auth_cookie,
    )

    assert response.status_code == 200
    data = response.json()
    assert data["top_category"] == "TYRES"
    assert data["total_spend"] == 1150.0
```

## Test naming

Use descriptive function names with the pattern `test_<action>_<scenario>_<expected>`:

```python
def test_get_summary_no_orders_returns_zeros(): ...        # good
def test_get_summary_cancelled_excluded_from_totals(): ... # good
def test_summary_1(): ...                                  # rejected
def test_it_works(): ...                                   # rejected
```

## Useful commands

```bash
pytest
pytest -x                              # stop on first failure
pytest -k "test_summary"               # run tests matching pattern
pytest -m "not integration"            # skip integration tests
pytest -m "integration"                # only integration tests
pytest --cov=app --cov-report=term     # with coverage
```

## Project layout conventions

```
tests/
├── conftest.py              # shared fixtures (client, db, auth, fakes)
├── fakes.py                 # fake implementations for external boundaries
├── test_summary.py          # endpoint/feature tests
├── test_auth.py
└── helpers/
    ├── db.py                # database seed helpers
    └── http.py              # HTTP test utilities
```

- Fixtures in `conftest.py` at the `tests/` root for shared infrastructure
- Mark integration tests with `@pytest.mark.integration`
- Test data helpers in `tests/helpers/`
- Fakes in `tests/fakes.py` — prefer extending fakes over `unittest.mock.patch`

## Mocking rules

### Forbidden

- `unittest.mock.patch("app.services...")` targeting internal modules
- `MagicMock` / `AsyncMock` standing in for an internal service or repository
- `monkeypatch.setattr` with string module paths to patch internal code
- `mock.assert_called_once_with(...)` as the primary assertion

### Allowed at true external boundaries

- `moto` `@mock_aws` for AWS services (S3, DynamoDB, SQS)
- `respx` for outbound HTTP calls
- `unittest.mock.patch` only for: `datetime.now`, `time.time`, `random`, `uuid.uuid4`
- Fake classes in `tests/fakes.py` (auto-injected via dependency overrides)

## Stack-specific hard rules

- Use `pytest` exclusively — not `unittest.TestCase`
- Standard `assert` statements — no third-party assertion libraries needed
- `@pytest.mark.asyncio` on all async tests
- Never mock the database — use Testcontainers or a real test database
- Use `conftest.py` fixtures for shared setup — not class-based setUp/tearDown
- Error injection via fake's `should_fail_on` dict, not `side_effect`
