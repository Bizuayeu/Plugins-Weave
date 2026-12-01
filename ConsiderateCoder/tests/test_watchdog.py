"""scripts/watchdog.sh behaviour tests.

The watchdog runs under a Monitor, whose expiry (30 minutes) or TaskStop does not stop a Git Bash process tree on
Windows. So the script must end by itself within its lifetime, and a scan slower than the interval must be reported
(a watcher over a large tree otherwise keeps the disk busy without a word). Each test runs the real script with
bash on a temporary dir; skipped where bash is absent.
"""

import shutil
import subprocess
import time
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parent.parent / "scripts" / "watchdog.sh"
BASH = shutil.which("bash")

pytestmark = pytest.mark.skipif(BASH is None, reason="bash is not on PATH")


def run(
    args: list[str], timeout: float, env: dict[str, str] | None = None
) -> tuple[subprocess.CompletedProcess[str], float]:
    assert BASH is not None
    t0 = time.monotonic()
    p = subprocess.run(
        [BASH, SCRIPT.as_posix(), *args],
        capture_output=True,
        text=True,
        timeout=timeout,
        env=env,
        check=False,
    )
    return p, time.monotonic() - t0


def test_ends_by_itself_after_its_life(tmp_path: Path) -> None:
    p, took = run([tmp_path.as_posix(), "1000", "1", "3"], timeout=30)
    assert p.returncode == 0, p.stderr
    assert p.stdout.startswith("ENDED"), p.stdout
    assert took < 20


def test_reports_a_stall_once_and_exits(tmp_path: Path) -> None:
    p, _ = run([tmp_path.as_posix(), "2", "1", "60"], timeout=30)
    assert p.returncode == 0, p.stderr
    assert p.stdout.splitlines()[0].startswith("STALLED"), p.stdout
    assert len(p.stdout.splitlines()) == 1


def test_reports_a_scan_slower_than_the_interval_once(tmp_path: Path) -> None:
    assert BASH is not None
    real_find = subprocess.run(
        [BASH, "-c", "command -v find"], capture_output=True, text=True, check=True
    ).stdout.strip()
    stub = tmp_path / "bin"
    stub.mkdir()
    (stub / "find").write_text(
        f'#!/bin/bash\nsleep 2\nexec "{real_find}" "$@"\n',
        encoding="utf-8",
        newline="\n",
    )
    (stub / "find").chmod(0o755)
    watched = tmp_path / "watched"
    watched.mkdir()
    path = subprocess.run(
        [BASH, "-c", 'echo "$PATH"'], capture_output=True, text=True, check=True
    ).stdout.strip()
    env = {"PATH": f"{stub.as_posix()}:{path}"}
    p, _ = run([watched.as_posix(), "1000", "1", "6"], timeout=60, env=env)
    lines = p.stdout.splitlines()
    assert p.returncode == 0, p.stderr
    assert [ln for ln in lines if ln.startswith("SLOW_SCAN")] == lines[:1], p.stdout
    assert lines[-1].startswith("ENDED"), p.stdout


@pytest.mark.parametrize(
    "bad", [["x", "1", "3"], ["10", "1.5", "3"], ["10", "1", "-5"]]
)
def test_refuses_a_number_it_cannot_read(tmp_path: Path, bad: list[str]) -> None:
    p, _ = run([tmp_path.as_posix(), *bad], timeout=10)
    assert p.returncode == 2, (p.returncode, p.stdout)
    assert "watchdog.sh" in p.stderr
