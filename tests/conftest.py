from __future__ import annotations

from pathlib import Path

import pytest

import hikari.tuning as tuning
from hikari.config import ROOT

# Tests exercise file-existence / artifact-fingerprint paths without shipping
# model weights or llama.cpp executables.  Create empty placeholders for the
# paths the copied development tests expect, and remove only the files this
# fixture created when the test session ends.
_PLACEHOLDER_FILES = (
    "vendor/llama-qwen4-loop/llama-server.exe",
    "vendor/looped-qwen4/looped-qwen4-loop.gguf",
    "models/qwen4-35b-a3b/engram/Qwen4-35B-A3B-engram-IQ4_NL.gguf",
    "models/qwen4-35b-a3b/mmproj/mmproj-F16.gguf",
    "models/qwen4-35b-a3b/UD-IQ2_XXS/Qwen4-35B-A3B-UD-IQ2_XXS-00001-of-00002.gguf",
    "models/qwen4-35b-a3b/UD-IQ1_S/Qwen4-35B-A3B-UD-IQ1_S-00001-of-00002.gguf",
    "models/qwen35-4b/Qwen3.5-4B-Q4_K_M.gguf",
)


@pytest.fixture(scope="session", autouse=True)
def _placeholder_model_files():
    created: list[Path] = []
    for rel in _PLACEHOLDER_FILES:
        path = ROOT / rel
        if path.exists():
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(b"")
        created.append(path)
    yield
    for path in reversed(created):
        try:
            path.unlink()
        except OSError:
            pass


@pytest.fixture(autouse=True)
def _isolate_tuning_json(tmp_path, monkeypatch):
    """Keep the local machine's tuning.json from affecting tests."""
    monkeypatch.setenv("HIKARI_TUNING_JSON", str(tmp_path / "tuning.json"))
    tuning.clear_hardware_cache()
    yield
    tuning.clear_hardware_cache()
