**English** | [日本語](README_JP.md)

# HIKARI-K — Local LLM TUI / OpenAI-Compatible API

**Created by Nepiiru**

HIKARI-K is a local-first AI console that lets you manage and load local
llama.cpp models from a **terminal UI (TUI)**, monitor RAM/VRAM usage, edit the
system prompt, and serve an OpenAI-compatible API.

- **TUI**: model management, load/eject, resource monitoring, system prompt, API settings
- **Model management**: **`models.json`** at the project root is the single source of truth (no model catalog hard-coded in Python)
- **OpenAI-compatible API**: `http://127.0.0.1:8765/v1` (`/v1/models`, `/v1/chat/completions`, etc.)
- **Mouse support**: clicks, wheel scrolling, double-click, and clickable popup buttons

This package contains **only the TUI and its core (model management + OpenAI-compatible API sidecar)**.
Benchmark/evaluation scripts and standalone server-launch scripts are not included.

> This package does **not** include model weights (GGUF) or llama.cpp executables.
> Provide them via the setup script or manually, then download models from the TUI.

*(Some TUI labels remain in Japanese; this document uses English descriptions alongside the actual key names.)*

---

## 1. Requirements

| Item | Requirement |
|---|---|
| OS | Windows 10/11 x64 (primary target). Linux/macOS also work if Python + llama-server are available |
| Python | 3.10 or newer (3.12 recommended) |
| GPU | NVIDIA GPU (uses the CUDA 12.4 build of llama.cpp). 8GB VRAM or more recommended |
| Network | Ability to reach Hugging Face when downloading models |
| Disk | Free space depending on model size (e.g. Qwen3.5-4B Q4_K_M is about 2.7GB) |

For gated models, set the `HF_TOKEN` environment variable before downloading.

---

## 2. Setup (Windows)

### 2.1 Automatic setup

```powershell
cd HIKARI-K
powershell -ExecutionPolicy Bypass -File scripts\bootstrap.ps1
```

`scripts/bootstrap.ps1` does the following:

1. Creates `.venv` (uses `uv` if available, otherwise `py -3.12` / `py -3` / `python`)
2. Installs runtime dependencies from `requirements.txt`
3. Downloads the llama.cpp **b13435** Windows CUDA 12.4 build into `vendor\llama-b13435\`

If `scripts\tui.ps1` is run before setup (`.venv` or `llama-server.exe` is
missing), it automatically runs `scripts\bootstrap.ps1` first.

### 2.2 Manual setup

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

Extract the llama.cpp Windows CUDA 12.4 build and place
`llama-server.exe` at `vendor\llama-b13435\llama-server.exe`, or specify it
with an environment variable:

```powershell
$env:HIKARI_LLAMA_SERVER = "C:\path\to\llama-server.exe"
```

---

## 3. Launch

```powershell
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1
```

To change ports:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1 -Port 8780 -LlamaPort 8767 -OpenAiPort 8775
```

| Port | Default | Purpose |
|---|---:|---|
| OpenAI-compatible gateway | 8765 | API (`/v1/*`) for external clients |
| Internal llama-server | 8766 | Inference server started/stopped by the TUI |
| TUI control API (sidecar) | 8770 | Local API used by the TUI |

The TUI starts the sidecar automatically and stops the managed server and the
sidecar process tree on exit. Even if the terminal is forcefully closed, a
parent-process watchdog in the sidecar prevents orphaned processes.

---

## 4. Download and run your first model

Since this package does not bundle model files, download one from the
**Models** screen first.

1. Launch the TUI
2. Press `2` to open the **Models** screen (lists models from `models.json`)
3. Select a model with `↑` / `↓` (e.g. `Qwen3.5 4B`)
4. Press `Enter` to open the **Settings** screen
5. Select a quantization row (e.g. `Q4_K_M`, shown as not installed with its size) and press `Enter`
   - Confirm the download in the popup with `y` / `Enter`
   - Progress is shown as `DL xx%` in the header and in the Settings screen
6. After the download completes, press `Esc` to go back and `1` to return to Main
7. Select the model and press `Enter` to load it (`u` to eject)

If you press `Enter` on a missing quantization in the Main screen, a download
confirmation also appears.

### Choosing models and quantizations

- The Settings screen lists quantizations for the model, marked as local
  (`[ローカル]`) or missing with size (`[未導入 X GB]`).
- You can select, save, and download any quantization.
- Running "Re-fetch quantizations from Hugging Face" scans the repository's
  `.gguf` files and adds quantization candidates automatically.

---

## 5. TUI screens and controls

Header tabs switch between three persistent screens. Settings are split
between the Settings screen and centered popup windows (text input and
confirmation dialogs).

### 1 Main

- Model list, selected model configuration, RAM/VRAM/RSS, system prompt
- `↑↓`: select model / `Enter`: load / `u`: eject
- `t`: cycle quantization / `v`: vision ON/OFF (supported models only) / `o`: Qwen4 loop toggle
- `c` or click the context row: **context-length input popup**
- `s` / `m`: open the Settings screen for the selected model
- `p`: edit the system prompt (`Ctrl+S` save / `Esc` cancel)
- `2` / `Tab`: Models screen / `3`: API screen / `f`: favorite / `r`: refresh / `q`: quit
- `PgUp` / `PgDn` / `Home` / `End`: scroll long system prompts

### 2 Models (model management)

- Shows models that are downloaded locally, favorited, or listed in `models.json`, plus local GGUF files not in JSON
- `↑↓` / click: select, `Enter` / double-click: open Settings
- `a`: **add a model from a Hugging Face URL**
  - Example: `https://huggingface.co/unsloth/Qwen3.5-4B-GGUF`
  - Automatically detects `.gguf` quantizations and `mmproj` in the repository and adds them to `models.json`
  - If detection fails (offline, etc.), the URL entry is still saved and can be re-fetched later
- `f`: toggle favorite
- `d`: **delete local files** (selected quantization; deletes all shards of split GGUF; **keeps the JSON entry**)
- `x`: **delete model from JSON** (**keeps local files**; remaining files appear as local-only)
- `r`: refresh / `Esc`: back to Main

### Settings (model settings screen)

Open with `Enter` from `2 Models`, or `s` / `m` in Main.

- **Model ID**: text edit (saved to JSON; renaming updates the model ID)
- **Display name**: text edit
- **Context length**: **text input in a centered popup** for every model
  - Qwen4: 4,096 to max / others: 256 to max
- **Vision**: radio buttons `● ON / ○ OFF` for supported models (shows unsupported for others)
- **Loop count**: configurable for Qwen4 only
- **Favorite**: `● ON / ○ OFF`
- **HF URL**: text edit (used when re-fetching quantizations)
- **Quantization list**: selectable for every model; choosing a missing one prompts to download
- **Actions**:
  - Re-fetch quantizations from Hugging Face
  - Download the selected quantization
  - Delete local files for the selected quantization (JSON remains)
  - Delete this model from JSON (local files remain)
- `Esc`: back to the previous screen

### 3 API

- Shows the OpenAI-compatible API URL, status, and port
- `Enter` / click to edit the port as text (`1..65535`, applied and saved immediately)
- Shows sidecar API / internal llama ports, loaded model, `models.json` path,
  and available endpoints (`PgUp/PgDn` or mouse wheel to scroll)
- `r`: refresh / `Esc`: back to Main

### Mouse controls

- Model list, Settings rows, API port row, and modal buttons: click to operate
- Double-click model: load in Main, open Settings in Models
- Mouse wheel: move model selection, move settings rows, scroll prompt/API lists
- On Windows, clicks and wheel events are read via Raw Console Input
  (`ReadConsoleInputW`) with QuickEdit disabled. POSIX uses SGR mouse reporting.

---

## 6. models.json (model definitions / download sources)

`models.json` lives at the project root and stores the model list, Hugging Face
URLs, quantization files, destination sizes, favorites, context length, vision
ON/OFF, and selected quantizations. All changes from the TUI/API are saved to
this file.

- Change location: `HIKARI_MODELS_JSON` environment variable
- Add a model: TUI `2 Models` → `a` (recommended)
- Minimal manual entry (inside the `models` array):

```json
{
  "id": "my-model",
  "name": "My Model",
  "hf_url": "https://huggingface.co/owner/repo-GGUF",
  "favorite": false,
  "kind": "standard",
  "ctx": 131072,
  "ctx_max": 131072,
  "selected_quant": "",
  "vision_enabled": false,
  "supports_vision": false,
  "quantizations": [],
  "runtime": {}
}
```

After adding an entry, run "Re-fetch quantizations from Hugging Face" in the
Settings screen to detect quantization files and `mmproj` and populate
`quantizations`.

### Difference between deletions

| Action | Local files | `models.json` |
|---|---|---|
| Delete local files (`d` / Settings delete) | Deleted (shared Engram/mmproj kept) | **Kept** |
| Delete from JSON (`x`) | **Kept** (appears as local-only) | Deleted |

### Note: Qwen4 Looped engine

`models.json` also includes entries for Qwen4 35B-A3B, but those quantizations
require the research-native Looped-Qwen4 engine
(`vendor/llama-qwen4-loop/llama-server.exe`,
`vendor/looped-qwen4/looped-qwen4-loop.gguf`, shared Engram, etc.).
These are not included in this package. Start with models that run on standard
llama-server (such as Qwen3.5 4B, Ornith-1.5 9B, Gemma 4 in `models.json`).

---

## 7. OpenAI-compatible API

With a model loaded, connect to `http://127.0.0.1:8765/v1`.
When no model is loaded, `/v1/models` still returns 200 and inference requests
return 502 (`model_not_loaded`).

```powershell
# List models
Invoke-RestMethod http://127.0.0.1:8765/v1/models

# Chat completion (model must be an id from /v1/models; can be omitted)
$body = @{
  model = "qwen3.5-4b"
  messages = @(@{ role = "user"; content = "Hello!" })
} | ConvertTo-Json -Depth 5
Invoke-RestMethod -Uri http://127.0.0.1:8765/v1/chat/completions `
  -Method Post -ContentType "application/json" -Body $body
```

Python example:

```python
import requests
r = requests.post(
    "http://127.0.0.1:8765/v1/chat/completions",
    json={"model": "qwen3.5-4b", "messages": [{"role": "user", "content": "Hello!"}]},
    timeout=300,
)
print(r.json()["choices"][0]["message"]["content"])
```

- The system prompt configured in the TUI/API is automatically injected as a
  single leading system message for `/v1/chat/completions`.
- SSE streaming with `stream: true` is supported.
- Change the port with `-OpenAiPort` / `--openai-port`, the `HIKARI_OPENAI_PORT`
  environment variable, or the TUI's `3 API` screen.

### Model management API (TUI sidecar: default 8770)

| Method | Path | Description |
|---|---|---|
| GET | `/api/profiles` / `/api/models` | Model list (quantizations, status, settings) |
| GET | `/api/models/json` | Contents of `models.json` |
| POST | `/api/models/json/add` | `{"url": "https://huggingface.co/..."}` add model |
| POST | `/api/models/json/update` | `{"id", "new_id"?, "name"?, "hf_url"?, "favorite"?, "vision_enabled"?, "quant"?, "ctx"?}` |
| POST | `/api/models/json/delete` | `{"id"}` delete from JSON |
| POST | `/api/models/quantizations/refresh` | `{"id"}` re-fetch quantizations from Hugging Face |
| POST | `/api/models/download` | `{"profile": "<model-id>", "quant": "<quant>"}` |
| POST | `/api/models/delete` | `{"profile": "<model-id>", "quant": "<quant>"}` delete local files |
| POST | `/api/server/start` | `{"profile": "<model-id>", "ctx": 32768, "quant": "...", "vision": false}` |
| POST | `/api/server/stop` | Eject the loaded model |
| GET | `/api/status` | Server status, resources, download progress, settings |

---

## 8. Directory layout

```
HIKARI-K/
├─ README.md                 ← English README (this file)
├─ README_JP.md              ← Japanese README
├─ LICENSE                   ← MIT License (Created by Nepiiru)
├─ THIRD_PARTY_NOTICES.md    ← Third-party library / model licenses
├─ models.json               ← Model definitions, HF URLs, quantizations, favorites, etc.
├─ requirements.txt          ← Runtime dependencies
├─ pyproject.toml
├─ src/hikari/
│   ├─ tui.py                ← TUI implementation
│   ├─ gui.py                ← API sidecar / OpenAI-compatible gateway
│   ├─ model_registry.py     ← models.json I/O, HF quantization detection, CRUD
│   ├─ model_store.py        ← Download / local delete
│   ├─ profiles.py           ← Build runtime profiles from models.json
│   ├─ config.py / client.py / agent.py / sandbox.py ← Core / API support
│   └─ __init__.py
├─ scripts/
│   ├─ bootstrap.ps1         ← Setup (Python venv + llama.cpp download)
│   └─ tui.ps1               ← Launch TUI
└─ tests/                    ← Core pytest tests for TUI (no model files needed)
```

Generated at runtime (not included in the package):
`models/` (GGUF), `vendor/` (llama.cpp, etc.), `.venv/`, `logs/`.

---

## 9. Tests

```powershell
.\.venv\Scripts\python.exe -m pip install pytest
.\.venv\Scripts\python.exe -m pytest -q
```

Core tests for the TUI, model management, and API sidecar are included.
They run without model files (downloads are mocked).

### Performance highlights (best measured results only)

| Model | Best configuration | Best decode speed |
|---|---|---:|
| Qwen4 35B-A3B | IQ2_XXS · loop 1 · Vision ON, 65,536 ctx | **54.3 tok/s** (image) / **41.2 tok/s** (text) |
| Qwen4 35B-A3B | IQ2_XXS · loop 1 · Vision ON, 131,072 ctx | **46.6 tok/s** (image) / **30.6 tok/s** (text) |
| Qwen4 35B-A3B | IQ2_XXS · loop 1 · Text, 8,192 ctx | **52.9 tok/s** |
| Qwen3.5 4B | Q4_K_M, 65,536 ctx | **114.6 tok/s** |
| Ornith-1.5 9B | Q4_K_M, 65,536 ctx | **72.5 tok/s** |
| Gemma 4 12B QAT | Q4_0, 8,192 ctx | **21.2 tok/s** |
| Gemma 4 26B-A4B QAT | Q4_0, 8,192 ctx | **32.8 tok/s** |

Average per-token **decode** speed of the best warmed-up run on the test machine (RTX 2080 SUPER 8GB, i3-12100F, 16.9 GB RAM). Image encoding/prefill is excluded: in the vision test, images run after the text prompts (warm cache) and image encoding adds roughly 8–37 s per image, so vision runs take longer overall (e.g., at 131,072 ctx: 62.97 s with images vs 14.02 s text-only, for 5 prompts vs 3).
Full matrix and raw JSON: [TEST_RESULTS.md](TEST_RESULTS.md) ([Japanese](TEST_RESULTS_JP.md)) — 29 base configurations plus the Qwen4 IQ2_XXS loop 1 re-measurement.

---

## 10. Troubleshooting

- **`HIKARI-K sidecar を起動できません` (cannot start sidecar)**: Check
  `logs/tui_sidecar.err.log` and make sure ports 8770 / 8765 are not in use.
- **`llama-server.exe` not found / fails to start**: Place
  `llama-server.exe` at `vendor/llama-b13435/llama-server.exe` or set
  `HIKARI_LLAMA_SERVER`. On failure, the TUI footer shows the tail of the log.
- **`端末サイズが小さすぎます` (terminal too small)**: Enlarge the terminal to
  at least `76x22` (`80x24` or larger recommended). It redraws automatically
  when resized.
- **Model stays `missing`**: Select a quantization in Models → Settings and
  download it, or run "Re-fetch quantizations from Hugging Face".
- **Some models do not work**: Models exceeding 8GB VRAM cannot be loaded.
  Start with `Qwen3.5 4B` (Q4_K_M, about 2.7GB).
- **API `model` name**: If you renamed the model ID in TUI Settings, use the
  current ID shown by `/v1/models`.

---

## 11. License / Notes

- Code: **MIT License** — Created by Nepiiru / Copyright (c) 2026 Nepiiru (`LICENSE`)
- Main dependencies (see `THIRD_PARTY_NOTICES.md` for details):
  - `requests` — Apache-2.0
  - `rich` — MIT
  - `psutil` — BSD-3-Clause
  - `huggingface_hub` — Apache-2.0
  - `pytest` (tests only) — MIT
  - Python — PSF-2.0
  - llama.cpp (downloaded separately) — MIT
- Model weights have their own licenses (e.g. Qwen3.5-4B: Apache-2.0,
  Ornith 1.5 9B: MIT). Check each model's Hugging Face page.
- This package is intended for local use. The API binds only to `127.0.0.1`
  and has no authentication. Do not expose it externally.
- Inference runs one model / one slot (`--parallel 1`); concurrent requests are
  processed sequentially.

---

## 12. Project environment

- This project was developed on the following hardware:

| Component | Hardware | Notes |
|:-:|:-:|:-:|
| CPU | Intel(R) Core(TM) i3-12100F | - |
| MEMORY | Crucial 8GB DDR4-2400MT | - |
| SATA | SSD, HDD | 2.3TB |
| USB | USB Memory | 466GB |
| GPU 0 | NVIDIA GeForce RTX 2080 SUPER | 8GB |
| GPU 1 | NVIDIA GeForce GTX 1650 | 4GB |
| POWER | CORSAIR RM750 | 750W |
| OS | Windows 10 Pro | 22H2 |

- Tests were run under the following conditions:
  - Monitor connected to `GPU 1`
  - Other applications closed

---

[Japanese version](README_JP.md)
