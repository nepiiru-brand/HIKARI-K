English | [日本語](README_JP.md)

# HIKARI-K

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)
[![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11-0078D4?logo=windows&logoColor=white)](https://www.microsoft.com/windows/)
[![Runtime](https://img.shields.io/badge/Runtime-llama.cpp%20b13435-4B5563)](https://github.com/ggml-org/llama.cpp)
[![API](https://img.shields.io/badge/API-OpenAI--compatible-412991)](https://platform.openai.com/docs/api-reference)

**Created by Nepiiru**

HIKARI-K is a local-first AI console for Windows that combines a terminal UI (TUI) for managing and running local `llama.cpp` models, a local tuning system, and an OpenAI-compatible API gateway. It is built for modest PCs, including 8 GB VRAM systems, that need practical long-context and fast local inference.

- **TUI**: model management, load/eject, RAM/VRAM/RSS monitoring, system prompt editing, API settings, and full keyboard/mouse operation.
- **Local tuning**: start a named tuning run from the TUI, compare `light` / `medium` / `full` searches and optional context/quantization variants, and select saved tunings when loading a model.
- **OpenAI-compatible API**: `http://127.0.0.1:8765/v1` for external clients, with streaming and automatic system-prompt injection.
- **Model catalog**: `models.json` at the project root is the single source of truth for model definitions, Hugging Face sources, quantizations, and UI settings.

> This distribution contains **only the TUI and its Core**. It does **not** include model weights (GGUF) or `llama.cpp` executables. Prepare them with the setup script or manually, then download models from inside the TUI.
>
> Some labels in the TUI remain in Japanese. This document uses English descriptions together with the actual key names.

## Table of Contents

- [Features](#features)
- [Demo](#demo)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Usage](#usage)
- [Configuration](#configuration)
- [Directory Structure](#directory-structure)
- [Development & Testing](#development--testing)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [License](#license)
- [Author & Contact](#author--contact)

## Features

- **TUI dashboard**: three permanent tabs (`1 Main`, `2 Models`, `3 API`), centered popups for text input, confirmation, tuning options, and load-time tuning selection.
- **Model management**: add a model from a Hugging Face URL, refresh quantization candidates, download weight files, select any quantization, edit model ID/display name/context length, toggle Vision and favorites, and change Qwen4 loop settings.
- **File-aware deletion**: delete local model files while keeping the JSON entry, or delete the JSON entry while keeping local files visible as local-only models. Shared Engram and `mmproj` files are kept when deleting a quantization.
- **Resource monitoring**: live RAM, VRAM, and server RSS display; polling runs in the background so key input stays responsive.
- **System prompt**: edit and save a prompt that is injected into `/v1/chat/completions`; the default is `You are a helpful assistant. Answer in the user's language.` and an empty prompt disables injection.
- **OpenAI-compatible gateway**: `/v1/models`, `/v1/chat/completions`, SSE streaming, model aliases, and proxying of other `/v1/*` requests. `/v1/models` works even before a model is loaded; inference requests return `502` with `model_not_loaded` until one is loaded.
- **Local tuning system**: named tuning runs, automatic and manual profiles, hardware/artifact fingerprints, regression protection, isolated candidate launches, cancel support, and portable baselines.
- **Qwen4 support**: IQ2_XXS / IQ1_S quantizations, loop 1/2/3 selection, Vision input, context presets, and named tuning profiles such as memory-saving configurations. The experimental native Looped-Qwen4 engine is a separate component and is not bundled.
- **Mouse support**: clicks, wheel scrolling, double-clicks, and clickable modal buttons. Windows uses Raw Console Input; POSIX uses SGR mouse reporting.

## Demo

The best demonstration is the live TUI:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1
```

For a one-frame render without entering the interactive loop:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1 -Snapshot
```

### Latest v1 re-measurement (test machine)

The following values are local measurements from the 2026-12-31 v1 re-measurement on the test PC: RTX 2080 SUPER 8 GB + GTX 1650 4 GB, Core i3-12100F, 16.88 GB RAM, Windows native. See [docs/v1/all.md](docs/v1/all.md) for the full tables and per-prompt data.

| Model | Quantization | Loop / Context | Vision | Decode avg (min-max), tok/s | Load | Peak system RAM | Peak VRAM |
|---|---|---:|---|---:|---:|---:|---|
| Qwen4 35B-A3B | IQ2_XXS | loop 1 / 131,072 | ON | **63.75** (57.65-67.04) | 51.20 s | 15.66 GB | GPU0 7,665 / GPU1 2,202 MiB |
| Qwen4 35B-A3B | IQ2_XXS | loop 1 / 163,840 | ON | 36.30 (21.51-53.99) | 19.21 s | 15.63 GB | GPU0 7,053 / GPU1 969 MiB |
| Qwen4 35B-A3B | IQ1_S | loop 2 / 131,072 | ON | 36.12 (21.39-52.67) | 9.23 s | 13.49 GB | GPU0 7,665 / GPU1 960 MiB |
| Qwen3.5 4B | Q4_K_M | 262,144 | OFF | **112.45** (106.05-115.66) | 8.67 s | 6.51 GB | GPU0 6,203 / GPU1 960 MiB |
| Ornith-1.5 9B | Q4_K_M | 163,840 | OFF | **72.59** (72.38-72.83) | 10.31 s | 6.00 GB | GPU0 7,107 / GPU1 960 MiB |
| Gemma 4 12B QAT | Q4_0 | 65,536 | OFF | 16.27 (15.80-16.51) | 18.00 s | 7.96 GB | GPU0 6,153 / GPU1 960 MiB |
| Gemma 4 26B-A4B QAT | Q4_0 | 131,072 | OFF | 32.80 (31.71-33.62) | 34.59 s | 15.67 GB | GPU0 6,139 / GPU1 960 MiB |

Notes:

- The suite uses five short/medium prompts: three text prompts (max 96 tokens) and, for Vision ON, two image prompts (max 64 tokens), with `temperature=0` and thinking disabled. It is not a full-context prefill stress test.
- The Qwen4 IQ2_XXS loop 1 Vision 131k row used a local manual tuning profile on the test machine. Other rows used the portable baseline when no local profile matched. A fresh install without local tuning data can produce different numbers until you tune or save a profile.
- At the time of the v1 re-measurement, GPU1 was the display GPU (~960 MiB baseline) and models were loaded on GPU0; the Qwen4 IQ2_XXS / 131k / Vision ON row used a dual-GPU local profile with `mmproj` on GPU1. The single-GPU verification below disables GPU1 entirely.
- Qwen4 rows require the separate native Looped-Qwen4 engine files, which are not included in this distribution.
- `results/` and [TEST_RESULTS.md](TEST_RESULTS.md) contain the earlier full matrix results. The 2026-12-31 re-measurement above supersedes the README highlights.

### Memory-saving profile example (Qwen4 IQ2_XXS loop 1, 131k, Vision ON)

A named tuning can keep a fast profile and a memory-saving profile side by side. In local testing on the same PC, these two profiles produced:

| Local profile | Peak system RAM | Load | Decode avg (min-max), tok/s | Peak VRAM |
|---|---:|---:|---|---|
| Fast decode (manual profile) | 15.66 GB | 51.2 s | 63.75 (57.65-67.04) | GPU0 7,665 / GPU1 2,202 MiB |
| Memory-saving 8 GB (named tuning) | **7.35 GB** | 12.6 s | 32.28 (22.37-44.18) | GPU0 7,621 / GPU1 2,192 MiB |

The memory-saving profile adds `LLAMA_MOE_CACHE_MATERIALIZE=0` and `LLAMA_MOE_CACHE_DEVICE=0` to the fast configuration, uses continuous Working Set trimming above 500 MB, and disables warmup. It measured 7.02 GB during load and 7.35 GB during the five-prompt test, with a peak process RSS of 0.79 GB, starting from a 5.21 GB system baseline. The profile names are user-defined and the profiles are stored only in the local `tuning.json`; they are not bundled with this repository. System RAM varies with other applications and Windows state, so re-measure on your own machine. See the tuning section below for creating and selecting named tunings.

### True single-GPU 8 GB VRAM verification (64k / 128k)

On 2026-12-31 the test PC was switched to a single visible GPU: RTX 2080 SUPER 8 GB with the display attached (about 800 MiB baseline), while the GTX 1650 was not visible to `nvidia-smi` and was not used. All configurations used `CUDA_VISIBLE_DEVICES=0`, `--device CUDA0`, and only `CPU` or `CUDA0` for `mmproj`. GPU0 peaks below include the display baseline, so they represent **whole-card usage <= 8,192 MiB**.

| Local named tuning | Context | System RAM | Key settings | Decode avg (3-run mean / median) | 3-run range | GPU0 peak | System RAM peak | Load |
|---|---:|---|---|---:|---:|---:|---:|---:|
| `8GBVRAM_64k_高速` | 65,536 | Unrestricted | CPU mmproj, cache 4096, b4096/u2048, fast env | **65.86 / 65.94** tok/s | 65.59-66.06 | **7,819 MiB** | 16.08 GB | 20.13 s |
| `8GBVRAM_64k_省メモリ8GB` | 65,536 | **<= 8 GB** | CUDA0 mmproj, cache 2816, memory env, trim 500 MB | **30.99 / 33.31** tok/s | 25.88-33.77 | **7,621 MiB** | **5.84 GB** | 7.85 s |
| `8GBVRAM_131k_高速` | 131,072 | Unrestricted | CPU mmproj, cache 4096, b4096/u2048, fast env | **64.64 / 64.75** tok/s | 64.35-64.83 | **7,907 MiB** | 16.19 GB | 19.79 s |
| `8GBVRAM_131k_省メモリ8GB` | 131,072 | **<= 8 GB** | CUDA0 mmproj, cache 2816, memory env, trim 500 MB | **29.24 / 30.10** tok/s | 25.08-32.54 | **7,815 MiB** | **6.22 GB** | 9.51 s |

The Japanese suffixes in the local profile names mean "high-speed" and "memory-saving 8 GB".

- All four profiles keep total GPU0 usage at or below 8,192 MiB (minimum margin 285 MiB) and both memory-saving profiles stay below 8.00 GB system RAM (minimum margin 1.78 GB).
- High-speed profiles use CPU `mmproj` and cache 4096 to maximize decode speed. A CUDA0 `mmproj` profile with cache 2816 is a faster-image alternative: decode 61.65 tok/s (64k) / 60.41 tok/s (131k), with five-prompt total time about **10.3 s / 10.6 s** versus about 40.6 s / 40.7 s for CPU `mmproj`, because image prefill rises to about 280 / 270 tok/s. It is kept as a documented alternative rather than one of the four primary profiles.
- Memory-saving profiles add `LLAMA_MOE_CACHE_MATERIALIZE=0` and `LLAMA_MOE_CACHE_DEVICE=0`, use continuous Working Set trimming above 500 MB, and disable warmup. With warmup disabled, cold page-cache runs can be slower (the 3-run range includes about 25 tok/s runs); warm-state runs reach 32-34 tok/s. Enabling warmup raises decode to 38.27 / 35.54 tok/s at the cost of 56.1 / 67.8 s load time, with system RAM peaks of 5.97 / 6.64 GB.
- The earlier dual-GPU `高速decode` and `省メモリ8GB` profiles remain in the local `tuning.json`, but they require the GTX 1650. On the single-GPU setup, select one of the `8GBVRAM_*` profiles.
- Full tables, per-prompt results, threshold comparison, and caveats: [docs/39_QWEN4_SINGLE_GPU_8GB_VRAM.md](docs/39_QWEN4_SINGLE_GPU_8GB_VRAM.md). Aggregate data: [results/single_gpu_8gb_20261231/summary.json](results/single_gpu_8gb_20261231/summary.json).

### Single-GPU 131k Vision ON: 80 tok/s challenge (2027-01-01)

Same single visible RTX 2080 SUPER 8 GB (display attached, WDDM baseline about 530-610 MiB in these runs), GTX 1650 not used, Core i3-12100F, 16.88 GB RAM, Windows native. Five-prompt matrix (text 3 max 96 + images 2 max 64, temperature 0, thinking disabled). Local-only measurements; no Web search was used.

| Local named tuning | Quant | 3-run mean / median | 3-run range | Per-prompt mean (en / jp / code / shapes / screenshot) | GPU0 peak |
|---|---|---:|---:|---|---:|
| **`IQ1S_131k_DFlash80`** | IQ1_S | **87.24 / 87.55** tok/s | 86.20-87.96 | 68.70 / 73.02 / **109.04** / **101.52** / **83.91** | **7,952 MiB** |
| **`IQ1S_131k_高速安定`** | IQ1_S | **74.72 / 74.43** tok/s | 74.16-75.56 | 71.88 / 76.15 / 72.85 / 76.59 / 76.12 | **7,948 MiB** |
| **`8GBVRAM_131k_DFlash`** | IQ2_XXS | **70.67 / 71.15** tok/s | 67.34-73.53 | 60.45 / 58.53 / 88.81 / 85.50 / 60.07 | **7,963 MiB** |
| (reference) IQ2_XXS baseline | IQ2_XXS | 61.45 / 61.45 tok/s (2 runs) | 60.40-62.49 | 61.92 / 64.66 / 57.12 / 62.72 / 60.80 | 7,708 MiB |

- **80+ tok/s average** is reached with the lighter **IQ1_S** quantization plus a DFlash2 draft model and adaptive skip (`IQ1S_131k_DFlash80`): 87.24 tok/s mean (median 87.55, 3 runs 86.20-87.96), while code, image_shapes, and image_screenshot prompts reach 109 / 101.5 / 83.9 tok/s. Prose prompts stay near 69-73 tok/s.
- **70+ tok/s average** is also reached with the existing **IQ2_XXS** quantization plus DFlash2 (`8GBVRAM_131k_DFlash`): 70.67 tok/s mean, though prose prompts stay around 58-60 tok/s and variance is larger because VRAM headroom is small. 80 tok/s average on IQ2_XXS was not reached.
- `IQ1S_131k_高速安定` uses no draft model and keeps every prompt above 70 tok/s (74.72 tok/s mean).
- The IQ1_S profiles use `kv_resident=0` (KV cache fully in VRAM) so all 40 layers' host experts (7,056 MiB) fit the pinned-host registration budget and use device lookup; IQ2_XXS host experts (8,880 MiB) exceed that budget.
- DFlash2 profiles require the draft file `models/qwen4-35b-a3b/mtp/MTP/dflash-Qwen4-35B-A3B-Q4_K_M.gguf` (240,357,440 bytes, SHA-256 `6105d5449d575c797247cd624b72fe8c36f5507d371285ce1036a902edb8b4ca`) and the native engine rebuilt with `patches/qwen4-dflash2-adaptive-skip.patch` (adaptive skip to `n=0` when the measured acceptance per round is low). Env flags: `LLAMA_DFLASH2_HEAD_VIEW=1`, `LLAMA_DFLASH2_CONV_FUSE=1`, `LLAMA_DFLASH2_ADAPT_SKIP=1`, `LLAMA_DFLASH2_ADAPT_MIN_ACC=1.0`, `LLAMA_DFLASH2_ADAPT_DWELL=4`.
- All runs stay at or below 8,192 MiB total GPU0 usage (max 7,963 MiB). The signal is tight: around 7,950 MiB the engine can fall back and decode collapses. For more headroom use `cache_mib=3328` with the IQ1_S hybrid (one run: 85.01 tok/s, GPU0 peak 7,710 MiB).
- Full details: [docs/40_QWEN4_SINGLE_GPU_80TPS.md](docs/40_QWEN4_SINGLE_GPU_80TPS.md). Aggregate data: [results/single_gpu_8gb_20270101/summary.json](results/single_gpu_8gb_20270101/summary.json).

### Single-GPU 131k Vision ON: UD-IQ4_XS (2027-01-02)

Same RTX 2080 SUPER 8 GB (display attached), GTX 1650 not used, 16.88 GB RAM. Target 50 tok/s on the five-prompt matrix; **50 tok/s was not reached**.

| Local named tuning | Quant | 3-run mean / median | 3-run range | Per-prompt mean (en / jp / code / shapes / screenshot) | GPU0 peak |
|---|---|---:|---:|---|---:|
| **`IQ4XS_131k_最適化`** | UD-IQ4_XS | **26.16 / 26.44** tok/s | 25.53-26.52 | 30.63 / 35.64 / 25.80 / 27.14 / 11.60 | **7,945 MiB** |

- IQ4_XS experts are 16,640 MiB (256 experts x top-8 x 40 layers, 1.624 MiB/expert) plus ~2.33 GiB dense; the 20.5 GB model does not fit in RAM or VRAM. The engine patch `patches/qwen4-moe-cache-iq4xs-partial-materialize.patch` adds partial host materialization (`LLAMA_MOE_CACHE_MATERIALIZE_MB`, `..._PIN_MB`, `..._ORDER`, `..._RESERVE_MB`), pure LRU selection (`LLAMA_MOE_CACHE_LRU=1`) and timing/trace diagnostics. Final config: cache 4224 MiB, batch 2048/ubatch 1024, materialize 9216 MiB (6144 pinned), layer order tuned from the cache trace.
- Text-only average is 30.69 tok/s. `image_screenshot` decode varies strongly between runs (4.4-21.6 tok/s observed); the final 3 runs had 11.3-12.2 tok/s. Same-config earlier run reached 27.76 tok/s mean with screenshot 19.96 tok/s.
- Measured lower bound without uploads is 68.3 tok/s (14.7 ms/token); VRAM cache holds only 25% of experts (hit 85.61%), so each token still needs ~40 expert uploads (disk direct I/O ~1.7 GB/s + RAM H2D 6-12 GB/s). 50 tok/s needs ~4x less upload time, which is not possible with 8 GB VRAM + 16.88 GB RAM without a larger memory tier or architecture change. DFlash2, CPU share, larger cache and multi-disk mirrors were tested and not beneficial.
- Full details: [docs/41_QWEN4_SINGLE_GPU_IQ4_XS.md](docs/41_QWEN4_SINGLE_GPU_IQ4_XS.md). Aggregate data: [results/single_gpu_8gb_20270102/summary.json](results/single_gpu_8gb_20270102/summary.json).

### Single-GPU 131k Vision ON: UD-IQ2_XXS DFlash2 (2027-01-02)

Same single RTX 2080 SUPER 8 GB (display attached), GTX 1650 not used, 16.88 GB RAM. Assumed target for the five-prompt matrix was a 3-run mean of 88+ tok/s with every prompt at 75+ and max 100+; **not reached**.

| Local named tuning | Quant | Result | Per-prompt (en / jp / code / shapes / screenshot) | GPU0 peak |
|---|---|---:|---|---:|
| **`IQ2XXS_131k_DFlash2_Q4KS`** (clean single run) | UD-IQ2_XXS | **83.78 tok/s** avg (min 68.17 / max 108.44) | 68.17 / 71.40 / 98.16 / 108.44 / 72.71 | **7,933 MiB** |
| same config, 3 repeats under remote-desktop GPU contention | UD-IQ2_XXS | 64.60 / 69.86 / 73.83 (mean **69.43**) | 55.87 / 57.71 / 82.63 / 92.28 / 58.66 | 7,943 MiB |
| (reference) prior Q4_K_M draft, clean | UD-IQ2_XXS | 83.29 tok/s | 68.71 / 70.83 / 97.05 / 107.95 / 71.90 | 7,949 MiB |

- Config: MoE cache 4480 MiB, batch 1024/ubatch 512, kv_resident 8192, DFlash2 `n_max=2`, `p_min=0.40`, `n_ubatch=8`, draft `dflash-Qwen4-35B-A3B-Q4_K_S.gguf` (233,861,184 bytes, SHA-256 `9b5785789f19ab5fb33f12704f0ebe3bc064df4a3b8d336d6c830808949f9881`; requantized from Q4_K_M with `llama-quantize --allow-requantize ... Q4_K_S`). No new engine patch was needed beyond the existing three patches.
- In the contended state the Q4_K_M draft forward took 9.16 ms/round (it contains Q6_K tensors) while Q4_K_S took 1.44 ms; text-only average rose 61.33 → 79.41 tok/s (+29%). In the clean state both drafts were ~1.4-1.5 ms and equal (79.15 vs 79.41).
- `n=4` reaches 115.25 tok/s on text_code (vs 98.16 at n=2) but drops prose/shapes/screenshot (e.g. text_en 55.95, screenshot 52.45); adaptive switching (score-based, start-4/floor-2, promote-on-perfect) all scored below fixed n=2. Cache above 4480 MiB collapses (4608 → 52.28, 4800 → 32.35); CPU expert pool (72-74), kv_resident=0 (76.1), n3, p_min 0.5-0.9 were all slower.
- Remaining gap: avg 88 needs +4.2, min 75 needs +6.8 on text_en (+10%). 16 of 40 layers still use host-lookup (8,880 MiB host experts exceed the WDDM pinned-host limit); each extra verified token costs ~8.6 ms (host lookup sync, MoE miss H2D copies, delta-net rollback). Run-to-run variance (83.78 → 64.60) tracked idle remote-desktop GPU capture (`remoting_desktop` ~11% GPU) and memory pressure.
- Full details: [docs/42_QWEN4_SINGLE_GPU_IQ2_XXS.md](docs/42_QWEN4_SINGLE_GPU_IQ2_XXS.md). Aggregate data: [results/single_gpu_8gb_20270102_iq2xxs/summary.json](results/single_gpu_8gb_20270102_iq2xxs/summary.json).

All performance numbers above are local measurements; no Web search was used to produce them.

## Prerequisites

| Item | Requirement |
|---|---|
| OS | Windows 10/11 x64 (macOS and Linux have not been tested) |
| Python | 3.10 or later (3.12 recommended) |
| GPU | NVIDIA GPU (a CUDA 12.4 build of `llama.cpp` is expected); 8 GB VRAM or more recommended |
| Network | Access to Hugging Face when adding or downloading models |
| Disk | Free space for the selected model files (for example, Qwen3.5-4B Q4_K_M is about 2.7 GB) |
| Terminal | At least 76x22; 80x24 or larger recommended |

Set `HF_TOKEN` before downloading gated models. Model weights and `llama.cpp` executables are not included in this repository.

## Installation

### Automatic setup (Windows)

```powershell
cd HIKARI-K
powershell -ExecutionPolicy Bypass -File scripts\bootstrap.ps1
```

`scripts/bootstrap.ps1` creates `.venv` (using `uv` when available, otherwise `py -3.12` / `py -3` / `python`), installs `requirements.txt`, and downloads the Windows CUDA 12.4 build of `llama.cpp` **b13435** to `vendor\llama-b13435\`.

If you run `scripts\tui.ps1` before setup and `.venv` or `llama-server.exe` is missing, it runs `scripts\bootstrap.ps1` automatically before launching the TUI.

### Manual setup

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

Extract a Windows CUDA 12.4 build of `llama.cpp` and place `llama-server.exe` at `vendor\llama-b13435\llama-server.exe`, or point `HIKARI_LLAMA_SERVER` to an existing executable:

```powershell
$env:HIKARI_LLAMA_SERVER = "C:\path\to\llama-server.exe"
```

### First model

1. Launch the TUI (`scripts\tui.ps1`).
2. Press `2` to open **Models** and select a model, for example `Qwen3.5 4B`.
3. Press `Enter` to open **Settings**, select an uninstalled quantization row, and press `Enter`.
4. Confirm the download with `y` or `Enter`; progress appears in the header and on the Settings screen.
5. Press `Esc` to go back, then `1` to return to **Main**.
6. Select the model and press `Enter` to load it; press `u` to unload.

Pressing `Enter` on an uninstalled quantization from Main also opens the download confirmation.

## Usage

### Quick start

```powershell
# Launch the TUI (defaults: OpenAI 8765, internal llama-server 8766, TUI sidecar 8770)
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1

# Use custom ports (TUI sidecar / internal llama-server / OpenAI gateway)
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1 -Port 8780 -LlamaPort 8767 -OpenAiPort 8775
```

| Port | Default | Purpose |
|---|---:|---|
| OpenAI-compatible gateway | 8765 | External API (`/v1/*`) |
| Internal `llama-server` | 8766 | Inference server started and stopped by the TUI |
| TUI control API (sidecar) | 8770 | Local management API used by the TUI |

The TUI starts the sidecar automatically and stops both the managed server and the sidecar process tree on exit. If the terminal is force-closed, parent-process monitoring in the sidecar prevents orphaned processes.

### TUI screens and controls

#### 1 Main

- Model list, selected model configuration, RAM/VRAM/RSS usage, and the system prompt.
- `Up` / `Down`: select a model.
- `Enter`: load the selected model. If compatible named tunings exist for that model, a **Load Model** menu opens with the current configuration, saved named tunings, and **+ New tuning**. Only tunings whose target matches the current quantization, loop, Vision, and context are listed.
- `u`: unload the active model.
- `n`: start a new tuning run (name input, then options).
- `t`: switch quantization. `v`: toggle Vision ON/OFF for supported models. `o`: switch Qwen4 loop count.
- `c` or clicking the context row: open the context-length input popup.
- `s` or `m`: open **Settings** for the selected model.
- `p`: edit the system prompt (`Ctrl+S` save, `Esc` cancel).
- `2` or `Tab`: **Models** screen. `3`: **API** screen. `f`: toggle favorite. `r`: refresh. `q`: quit.
- `PgUp` / `PgDn` / `Home` / `End`: scroll long system prompts.

#### 2 Models

- Shows locally downloaded models, favorites, models defined in `models.json`, and local GGUF files outside `models.json`.
- `Up` / `Down` or click: select. `Enter` or double-click: open **Settings**.
- `a`: add a model from a Hugging Face URL. The TUI detects `.gguf` quantizations and `mmproj` files and adds them to `models.json`; if detection fails (for example, offline), the URL entry is still saved.
- `f`: toggle favorite.
- `d`: delete local files for the selected quantization (all shards for split GGUF). The JSON definition is kept.
- `x`: delete the model from `models.json`. Local files are kept and remain visible as local-only.
- `r`: refresh. `Esc`: return to Main.

#### Settings

Open from `2 Models` with `Enter`, or from Main with `s` / `m`.

- Edit model ID, display name, context length, Vision ON/OFF, Qwen4 loop count, favorite flag, and Hugging Face URL.
- Context length uses a centered text-input popup for all models (Qwen4: 4,096 to maximum; others: 256 to maximum).
- Quantization list for all models; selecting an uninstalled quantization starts the download confirmation.
- Actions: refresh quantizations from Hugging Face, download the selected quantization, delete local files (keeps JSON), and delete the model from JSON (keeps local files).
- `Esc`: return to the previous screen.

#### 3 API

- Shows the OpenAI-compatible URL, running state, and port.
- `Enter` or click the port row to edit the port (`1..65535`); the change is applied and saved immediately.
- Shows sidecar/internal ports, the loaded model, the `models.json` path, and available endpoints. Scroll with `PgUp` / `PgDn` or the mouse wheel.
- `r`: refresh. `Esc`: return to Main.

#### Mouse controls

- Model list, Settings rows, API port row, tuning options, load-time tuning menu, and modal buttons are clickable.
- Double-click a model to load it on Main or open Settings on Models.
- The wheel scrolls models, settings, prompts, API information, and tuning menus.
- Windows captures click/wheel events through Raw Console Input (`ReadConsoleInputW`) with QuickEdit disabled; POSIX uses SGR mouse reporting.

### Local tuning

Tuning data lives in the local `tuning.json` at the project root (gitignored by default). Set `HIKARI_TUNING_JSON` to use another path. Writes are atomic, keep `tuning.json.bak`, and attempt recovery from `.bak` when the main file is corrupt.

Profile resolution order for model launch:

1. Explicit named tuning (`tuning_name`): saved target and configuration are applied as-is.
2. Manual profile: takes priority over automatic profiles; applies with a warning when created on different hardware.
3. Automatic profile: applies only when hardware, model/engine artifact fingerprint, and context match.
4. Portable baseline: built into the code so a fresh machine can run without local tuning data.

Starting a tuning run from the TUI:

1. On Main, press `n` and enter a name (up to 80 characters).
2. Choose a level: `light`, `medium`, or `full` (default `medium`). Use `1`/`2`/`3`, arrow keys, or click; toggle `Search context and quantization too (speed first)` with `v`, `t`, or Space.
3. Press `Enter` to start. If a model is loaded, confirm stopping it first.
4. The header shows tuning progress and `n` asks for confirmation to cancel. Completed runs are saved to `named_tunings`.
5. When loading a model that has named tunings, select a saved tuning from the load menu, or choose **+ New tuning** (`a` / `+`) to start a new run.

Search levels are bounded as follows:

| Level | Candidate limit (Qwen4 / standard) | Finalists |
|---|---:|---:|
| `light` | 4 / 4 | 2 |
| `medium` | 8 / 8 | 3 |
| `full` | 36 / 28 | 4 |

`Search context and quantization too` compares the current quantization/context with available alternatives and prioritizes speed, so it can choose a smaller context or a different quantization. Leave it off when you need a fixed long context. Each candidate runs on an isolated localhost port; failed or OOM candidates are skipped, and finalists are re-measured on fresh launches. Automatic profiles are not overwritten by worse results on matching hardware/artifacts.

CLI equivalent (`scripts/tune.py`):

```powershell
# List tuning targets and show the resolved profile
.\.venv\Scripts\python.exe scripts\tune.py list
.\.venv\Scripts\python.exe scripts\tune.py show --preset 1

# Start a tuning run (local process, or through a running TUI sidecar)
.\.venv\Scripts\python.exe scripts\tune.py start --preset 1 --mode light
.\.venv\Scripts\python.exe scripts\tune.py start --preset 1 --mode medium --search-variants --name "My Fast Tune"
.\.venv\Scripts\python.exe scripts\tune.py start --preset 1 --mode light --api http://127.0.0.1:8770 --yes

# Save or reset manual profiles, check status, inspect the last run
.\.venv\Scripts\python.exe scripts\tune.py manual --preset 1 --set cache_mib=4608 --set ubatch=2048
.\.venv\Scripts\python.exe scripts\tune.py reset --preset 1 --which manual
.\.venv\Scripts\python.exe scripts\tune.py status
.\.venv\Scripts\python.exe scripts\tune.py last
.\.venv\Scripts\python.exe scripts\tune.py cancel
```

`start` accepts `--mode light|medium|full` (`quick` is a compatibility alias for `medium`), `--search-variants` (alias `--find-ctx-quant`), and `--name NAME` to save the result as a named tuning. Manual profiles can be saved with `--set key=value` or `--config FILE`; reset with `reset --which manual|auto|all`.

### Model loading and named tunings

Selecting a named tuning at load time sends its target (quantization, loop, Vision, context) and configuration directly to the server launcher. The TUI load menu lists only named tunings compatible with the current configuration (same quantization, loop, Vision, and context); if none match, the model loads directly with the current settings. The API applies a named tuning's saved target and configuration as before:

```json
POST /api/server/start
{
  "profile": "qwen4-35b-a3b",
  "ctx": 131072,
  "quant": "IQ2_XXS",
  "vision": true,
  "loop": 1,
  "tuning_name": "My Fast Tune"
}
```

If `tuning_name` is given, the saved target values override the request's quantization/loop/Vision/context and the saved configuration is applied explicitly. An unknown name returns `named tuning not found: <name>`. Without `tuning_name`, normal resolution (manual -> matching auto -> portable baseline) is used.

### OpenAI-compatible API

With a model loaded, connect to `http://127.0.0.1:8765/v1`. Even when no model is loaded, `/v1/models` returns `200`; inference requests return `502` (`model_not_loaded`).

```powershell
# List models
Invoke-RestMethod http://127.0.0.1:8765/v1/models

# Chat completion
$body = @{
  model = "qwen3.5-4b"
  messages = @(@{ role = "user"; content = "Hello!" })
} | ConvertTo-Json -Depth 5
Invoke-RestMethod -Uri http://127.0.0.1:8765/v1/chat/completions `
  -Method Post -ContentType "application/json" -Body $body
```

```python
import requests

r = requests.post(
    "http://127.0.0.1:8765/v1/chat/completions",
    json={
        "model": "qwen3.5-4b",
        "messages": [{"role": "user", "content": "Hello!"}],
    },
    timeout=300,
)
print(r.json()["choices"][0]["message"]["content"])
```

- The system prompt configured in the TUI (or `POST /api/settings/system_prompt`) is injected into `/v1/chat/completions` as a single leading `system` message. If the configured prompt is empty, it is not injected.
- `stream: true` uses server-sent events.
- The `model` field may use an ID from `/v1/models`, a GGUF filename, or the filename without extension; omitting it routes to the loaded model. A mismatched model returns `502`.
- Change the OpenAI port with `-OpenAiPort`, `--openai-port`, `HIKARI_OPENAI_PORT`, or the `3 API` screen.
- The gateway binds to `127.0.0.1` only and has no authentication. Do not expose it publicly.
- Inference uses one model and one slot (`--parallel 1`); concurrent requests are processed sequentially.

### Management and tuning API (TUI sidecar, default port 8770)

| Method | Path | Description |
|---|---|---|
| GET | `/api/profiles`, `/api/models` | List models with quantizations, status, and settings |
| GET | `/api/models/json` | Read `models.json` |
| POST | `/api/models/json/add` | `{"url": "https://huggingface.co/..."}` add a model |
| POST | `/api/models/json/update` | Update ID, name, HF URL, favorite, Vision, quantization, or context |
| POST | `/api/models/json/delete` | `{"id"}` delete from JSON |
| POST | `/api/models/quantizations/refresh` | `{"id"}` refresh quantizations from Hugging Face |
| POST | `/api/models/download` | `{"profile": "<model-id>", "quant": "<quant>"}` |
| POST | `/api/models/delete` | Delete local files for a quantization |
| GET | `/api/tuning` | Targets, named tunings, entries, hardware, and status |
| GET | `/api/tuning/status` | Tuning job status |
| POST | `/api/tuning/start` | `{target \| key \| profile, mode, search_variants?, confirm_stop?, name?}` |
| POST | `/api/tuning/cancel` | Cancel the running tuning job |
| POST | `/api/tuning/manual` | `{key \| target, config, metrics?}` save a manual profile |
| POST | `/api/tuning/reset` | Reset manual/auto profiles (`which`, optional `all: true` for all auto) |
| POST | `/api/server/start` | Load a model; accepts `tuning_name` |
| POST | `/api/server/stop` | Unload the active model |
| GET | `/api/status` | Server state, resources, download progress, settings, and tuning state |
| GET | `/api/settings` | Current API/TUI settings and default system prompt |

## Configuration

### `models.json`

`models.json` at the project root stores model definitions, Hugging Face URLs, quantization files and sizes, favorites, context lengths, Vision flags, loop options, and selected quantizations. Changes made through the TUI or API are saved to this file. Use `HIKARI_MODELS_JSON` to point to another file.

Minimal manual entry example (inside the `models` array):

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

After adding an entry, run `Refresh quantizations from Hugging Face` in Settings to populate `quantizations` and `mmproj` information.

The bundled catalog defines five primary model families: Qwen3.5 4B, Ornith-1.5 9B, Qwen4 35B-A3B, Gemma 4 12B QAT, and Gemma 4 26B-A4B QAT. Qwen4 entries require the experimental native Looped-Qwen4 engine (`vendor/llama-qwen4-loop/llama-server.exe`, `vendor/looped-qwen4/looped-qwen4-loop.gguf`, shared Engram, and `mmproj`), which is not included; start with standard `llama-server` models such as Qwen3.5 4B, Ornith-1.5 9B, or Gemma 4.

### Delete behavior

| Action | Local files | `models.json` |
|---|---|---|
| Delete local (`d` or Settings delete) | Deleted (shared Engram / `mmproj` kept) | **Kept** |
| Delete from JSON (`x` or Settings delete) | **Kept** (remains visible as local-only) | Deleted |

### `tuning.json`

Local tuning state is stored in `tuning.json` at the project root and is ignored by Git. It contains `profiles` (`manual` / `auto`) and `named_tunings`. Override the location with `HIKARI_TUNING_JSON`. Named tunings are saved with name, model ID, target, config, metrics, mode, job ID, creation time, and hardware fingerprint; saving the same model ID and name replaces that entry. Named tunings are portable data, but their settings may not suit another machine.

### Environment variables

| Variable | Required | Default | Description |
|---|---|---|---|
| `HIKARI_ROOT` | Optional | Project root | Override the project root used for models, logs, and relative paths |
| `HIKARI_MODELS_JSON` | Optional | `<root>/models.json` | Path to the model catalog |
| `HIKARI_TUNING_JSON` | Optional | `<root>/tuning.json` | Path to local tuning data |
| `HIKARI_LLAMA_SERVER` | Optional | `vendor/llama-b13435/llama-server.exe` | Path to `llama-server.exe` |
| `HIKARI_GUI_PORT` | Optional | `8770` | TUI sidecar port |
| `HIKARI_OPENAI_PORT` | Optional | `8765` | OpenAI-compatible gateway port; also the default client base URL port |
| `HIKARI_LLAMA_PORT` | Optional | `8766` | Internal `llama-server` port |
| `HF_TOKEN` | Optional | - | Hugging Face token for gated models |

## Directory Structure

```text
HIKARI-K/
├─ README.md                  English README
├─ README_JP.md               Japanese README
├─ LICENSE                    MIT License
├─ THIRD_PARTY_NOTICES.md     Licenses for dependencies and models
├─ models.json                Model definitions, HF URLs, quantizations, favorites, etc.
├─ requirements.txt           Runtime dependencies
├─ pyproject.toml             Project metadata and pytest settings
├─ docs/
│  ├─ 39_QWEN4_SINGLE_GPU_8GB_VRAM.md   Single-GPU 8 GB VRAM verification (64k / 128k)
│  └─ v1/                     Latest v1 re-measurement tables (2026-12-31)
├─ results/
│  ├─ single_gpu_8gb_20261231/ Summary and 46 raw JSON files for the single-GPU run
│  └─ v1_20261231/            Raw JSON for the v1 re-measurement
├─ scripts/
│  ├─ bootstrap.ps1           Setup (venv + llama.cpp download)
│  ├─ tui.ps1                 Launch the TUI
│  └─ tune.py                 Local tuning CLI
├─ src/hikari/
│  ├─ tui.py                  TUI application, popups, mouse/keyboard input
│  ├─ gui.py                  API sidecar / OpenAI-compatible gateway / server manager
│  ├─ launch.py               Portable baselines and launch argument construction
│  ├─ tuning.py               Tuning store, hardware/artifact fingerprints, resolution
│  ├─ tuner.py                Isolated candidate runs and automatic tuning jobs
│  ├─ qwen4_tuning.py         Generic Qwen4 warmup prompts
│  ├─ model_registry.py       models.json I/O, HF quantization detection, CRUD
│  ├─ model_store.py          Downloads and local deletion
│  ├─ profiles.py             Runtime profiles generated from models.json
│  ├─ config.py / client.py / agent.py / sandbox.py
│  └─ __init__.py
├─ test-results/              Earlier matrix test artifacts
├─ tests/                     pytest suite (models and llama.cpp not required)
└─ tests/fixtures/            Portable test fixtures
```

Generated at runtime and not distributed: `models/` (GGUF), `vendor/` (`llama.cpp`, etc.), `.venv/`, `logs/`, and `tuning.json`.

## Development & Testing

```powershell
# Install test dependency (runtime dependencies come from requirements.txt)
.\.venv\Scripts\python.exe -m pip install pytest

# Run the full test suite
.\.venv\Scripts\python.exe -m pytest -q
```

Current result on the test environment: **124 passed**. Tests cover the TUI, model registry and store, API gateway, Qwen4 configuration, local tuning store/resolver, automatic tuner, tuning HTTP API, tuning CLI, and named tuning selection at load time. They run without real model weights or `llama.cpp`; file-existence checks use empty placeholders created and removed by the test fixture, and tuning state is isolated with temporary files.

Validation reference:

- `pytest -q`: 124 passed
- Python: 3.12 (project requires 3.10+)
- Runtime: Windows 10 Pro 22H2, `llama.cpp` b13435 CUDA 12.4
- No Web search was used for code or test validation.

## Roadmap

- [x] TUI model management, loading, resource monitoring, and system prompt editing
- [x] OpenAI-compatible API gateway with streaming
- [x] Local tuning storage, manual/auto resolution, isolated automatic tuning jobs
- [x] Named tuning selection at model load and `n` new-tuning flow
- [x] Qwen4 Vision/loop configuration and memory-saving tuning support
- [x] v1 re-measurement tables and raw result JSON
- [ ] Validate automatic tuning end-to-end on more hardware configurations
- [ ] Expand public documentation and examples for custom model catalogs
- [ ] Further packaging and setup automation

Known limitations: Qwen4 looped-engine files are separate and not bundled; prompt benchmarks are short/medium and not full-context stress tests; system RAM and speed vary with hardware, caches, and background applications.

## Contributing

Bug reports, feature requests, and pull requests are welcome.

1. Fork this repository.
2. Create a feature branch (`git checkout -b feature/amazing-feature`).
3. Commit your changes (`git commit -m 'Add some amazing feature'`).
4. Push the branch (`git push origin feature/amazing-feature`).
5. Open a pull request.

Please include reproduction steps, hardware/software details, and whether a change affects the TUI, API, tuning, or model catalog. See [Issues](https://github.com/nepiiru-brand/HIKARI-K/issues) for open issues and feature requests.

## License

This project is licensed under the **MIT License**.

- **Full License Text (in this repository)**: [LICENSE](./LICENSE)
- **LICENSE file on GitHub**: `https://github.com/nepiiru-brand/HIKARI-K/blob/main/LICENSE`
- **About MIT License (Open Source Initiative)**: <https://opensource.org/licenses/MIT>

```text
MIT License

Copyright (c) 2026 Nepiiru

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

Third-party dependencies and model weights have their own licenses. See [THIRD_PARTY_NOTICES.md](./THIRD_PARTY_NOTICES.md) and the Hugging Face model card for each model you download.

## Author & Contact

- **Author**: Nepiiru
- **GitHub**: [@nepiiru-brand](https://github.com/nepiiru-brand)
- **Repository**: [nepiiru-brand/HIKARI-K](https://github.com/nepiiru-brand/HIKARI-K)
- **Issues**: [GitHub Issues](https://github.com/nepiiru-brand/HIKARI-K/issues)

[日本語版](README_JP.md)
