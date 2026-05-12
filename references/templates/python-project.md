# Python 프로젝트 골격 상세

## 첫 push CI 통과를 위한 최소 코드

빈 골격은 mypy/pytest가 실패한다. 다음 최소 코드 필수:

### `src/<snake_name>/__init__.py`
```python
"""<Project description>."""

__version__ = "0.1.0"
```

### `src/<snake_name>/domain/__init__.py`
```python
"""Domain layer - pure business logic, no framework dependencies."""
```

### `src/<snake_name>/domain/health.py`
```python
"""Health check domain object - serves as smoke test target."""

from dataclasses import dataclass


@dataclass(frozen=True)
class HealthStatus:
    """System health snapshot."""

    is_healthy: bool
    version: str

    def to_dict(self) -> dict[str, bool | str]:
        """Serialize to dict for API response."""
        return {"healthy": self.is_healthy, "version": self.version}
```

### `tests/__init__.py`
빈 파일

### `tests/test_health.py`
```python
"""Smoke test - ensures harness is operational."""

from <snake_name> import __version__
from <snake_name>.domain.health import HealthStatus


def test_version_is_set() -> None:
    """Version must be defined and non-empty."""
    assert __version__
    assert isinstance(__version__, str)


def test_health_status_serializes() -> None:
    """Domain object must round-trip to dict."""
    status = HealthStatus(is_healthy=True, version=__version__)
    result = status.to_dict()
    assert result["healthy"] is True
    assert result["version"] == __version__
```

이렇게 하면:
- pytest: 2 passed
- coverage: 100% (작은 코드라 쉽게 70% 충족)
- mypy --strict: pass (모든 타입 명시)
- ruff: pass (S101 assert는 tests에서 허용)
- import-linter: pass (도메인이 외부 의존 0)

## pyproject.toml 핵심 설정

ci-harness-template의 pyproject.toml을 그대로 사용. 변수 치환만:
- `your-project-name` → 실제 프로젝트명 (kebab-case)
- `your_project_name` → snake_case 버전

## .importlinter 헥사고날 contracts

```ini
[importlinter]
root_package = <snake_name>
include_external_packages = True

[importlinter:contract:1]
name = Layered architecture
type = layers
layers =
    <snake_name>.api
    <snake_name>.application
    <snake_name>.domain
    <snake_name>.infrastructure

[importlinter:contract:2]
name = Domain pure - no framework
type = forbidden
source_modules =
    <snake_name>.domain
forbidden_modules =
    fastapi
    sqlalchemy
    httpx
    redis
    pydantic

[importlinter:contract:3]
name = Infrastructure modules independent
type = independence
modules =
    <snake_name>.infrastructure
```

⚠️ **함정 주의** (메모리 검증):
- `root_package` 단수 (s 없음)
- `include_external_packages = True` 필수
- contract 3개가 검증된 표준 조합

## 의존성 fallback

```yaml
# CI workflow에서
- run: pip install -e ".[dev]" || pip install ruff mypy import-linter pytest pytest-cov pip-audit
```

`pyproject.toml`이 잘못 설정돼도 핵심 도구는 설치되도록 fallback.
