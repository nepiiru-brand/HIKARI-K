**English** | [日本語](TEST_RESULTS_JP.md)

# HIKARI-K — TUI / API Test Results (2026-12-27)

**Created by Nepiiru**

> Latest re-measurement (2026-12-31): [docs/v1/all.md](docs/v1/all.md). The matrix below is retained as the earlier 2026-12-27 full-matrix record.

Full matrix test of the real HIKARI-K TUI sidecar + OpenAI-compatible gateway: every requested model, quantization, context size, and Qwen4 vision mode, using the same `/api/server/start` path as the TUI.

---

## 1. Environment

| Item | Value |
|---|---|
| Date | 2026-12-27 15:42:30 |
| OS | Windows-10-10.0.19045-SP0 |
| CPU | 12th Gen Intel(R) Core(TM) i3-12100F (4C / 8T) |
| RAM | 16.88 GB |
| GPUs | GPU0: NVIDIA GeForce RTX 2080 SUPER (8,192 MiB), GPU1: NVIDIA GeForce GTX 1650 (4,096 MiB) |
| GPU usage | Models are loaded on GPU0 (`CUDA0`) only; GPU1 is the display GPU and only contributes baseline usage |
| Disk P: | 218.61 / 259.69 GB used (41.08 GB free) |
| Disk C: | 363.65 / 465.02 GB used (101.37 GB free) |
| Runtime | HIKARI-K TUI sidecar / OpenAI gateway + llama.cpp b13435 (Qwen4: native loop engine) |

---

## 2. Test method

- **Load / metrics**: each configuration starts from the ejected state (2s cooldown). Load time is measured from `POST /api/server/start` to the first `GET /health == 200` (first request excluded, model load only).
- **Before / After load**: CPU/RAM/GPU/disk snapshots are taken before load and immediately after load; background samplers (CPU/RAM every 0.25s, GPU0/1 every 0.5s) record average and peak values during load and during the test phase.
- **Inference**: requests are sent to the OpenAI-compatible gateway `/v1/chat/completions` (`temperature=0`, `stream=false`, thinking disabled when supported). `decode tok/s` and `prefill tok/s` come from llama.cpp `timings`; `Text/Image time` and `Total test time` are wall-clock durations **excluding load**.
- **Text prompts** (3): `text_en` (max 96 tokens): Describe the three main advantages of running LLMs locally. Answer in three concise bullet points.; `text_jp` (max 96 tokens): ローカルLLMを8GBのGPUで動かす際の注意点を3つ、簡潔に箇条書きで説明してください。; `text_code` (max 96 tokens): Write a Python function `fib(n)` that returns the n-th Fibonacci number iteratively. Output only the code.
- **Image prompts** (2, vision configurations only): `image_shapes` = `tests\tui_test_image.png` (max 64 tokens): What colors, shapes, and text are visible in this image? Be concise.; `image_screenshot` = `docs\gui.png` (max 64 tokens): Briefly describe what this screenshot shows.
- **Context**: the requested `--ctx-size` is allocated at load time; prompts are short/medium length (the test measures configured-context behavior, not full-context prefill stress).
- **Qwen4 loop settings**: the matrix used the `models.json` default loop for each quantization: IQ2_XXS = loop 3, IQ1_S = loop 2. IQ2_XXS loop 1 (optimized for long vision contexts) was measured separately; see the loop 1 re-measurement after Section 3.

---

## 3. Performance summary

| Model | Quant | Ctx | Mode | Load (s) | Text time (s) | Text decode tok/s | Image time (s) | Image decode tok/s | Total test (s) | Status |
|---|---|---:|---|---:|---:|---:|---:|---:|---:|---|
| Qwen4 35B-A3B | IQ2_XXS | 163,840 | Text | 11.42 | 23.18 | 20.14 | — | — | 23.18 | OK |
| Qwen4 35B-A3B | IQ2_XXS | 163,840 | Vision | 10.38 | 23.23 | 20.03 | 54.68 | 20.96 | 77.91 | OK |
| Qwen4 35B-A3B | IQ2_XXS | 131,072 | Text | 9.11 | 22.98 | 20.31 | — | — | 22.98 | OK |
| Qwen4 35B-A3B | IQ2_XXS | 131,072 | Vision | 10.47 | 23.27 | 20.16 | 55.39 | 21.16 | 78.66 | OK |
| Qwen4 35B-A3B | IQ2_XXS | 65,536 | Text | 8.00 | 22.97 | 20.38 | — | — | 22.97 | OK |
| Qwen4 35B-A3B | IQ2_XXS | 65,536 | Vision | 7.72 | 23.27 | 20.04 | 54.94 | 21.29 | 78.21 | OK |
| Qwen4 35B-A3B | IQ2_XXS | 8,192 | Text | 6.81 | 22.86 | 20.51 | — | — | 22.86 | OK |
| Qwen4 35B-A3B | IQ2_XXS | 8,192 | Vision | 6.68 | 32.58 | 12.95 | 31.62 | 13.59 | 64.20 | OK |
| Qwen4 35B-A3B | IQ1_S | 163,840 | Text | 8.99 | 13.00 | 31.86 | — | — | 13.00 | OK |
| Qwen4 35B-A3B | IQ1_S | 163,840 | Vision | 7.58 | 11.67 | 35.09 | 43.90 | 38.69 | 55.57 | OK |
| Qwen4 35B-A3B | IQ1_S | 131,072 | Text | 6.68 | 12.86 | 32.34 | — | — | 12.86 | OK |
| Qwen4 35B-A3B | IQ1_S | 131,072 | Vision | 7.26 | 11.60 | 35.08 | 43.53 | 39.09 | 55.13 | OK |
| Qwen4 35B-A3B | IQ1_S | 65,536 | Text | 7.33 | 20.78 | 21.59 | — | — | 20.78 | OK |
| Qwen4 35B-A3B | IQ1_S | 65,536 | Vision | 11.43 | 21.08 | 21.68 | 42.01 | 48.16 | 63.09 | OK |
| Qwen4 35B-A3B | IQ1_S | 8,192 | Text | 9.19 | 18.69 | 24.30 | — | — | 18.69 | OK |
| Qwen4 35B-A3B | IQ1_S | 8,192 | Vision | 12.96 | 22.33 | 20.57 | 12.18 | 38.95 | 34.51 | OK |
| Qwen3.5 4B | Q4_K_M | 262,144 | Text | 7.69 | 3.00 | 113.27 | — | — | 3.00 | OK |
| Qwen3.5 4B | Q4_K_M | 131,072 | Text | 4.07 | 2.69 | 114.53 | — | — | 2.69 | OK |
| Qwen3.5 4B | Q4_K_M | 65,536 | Text | 3.96 | 2.67 | 114.57 | — | — | 2.67 | OK |
| Qwen3.5 4B | Q4_K_M | 8,192 | Text | 3.90 | 2.69 | 114.17 | — | — | 2.69 | OK |
| Ornith-1.5 9B | Q4_K_M | 131,072 | Text | 9.94 | 3.92 | 72.40 | — | — | 3.92 | OK |
| Ornith-1.5 9B | Q4_K_M | 65,536 | Text | 4.45 | 3.89 | 72.51 | — | — | 3.89 | OK |
| Ornith-1.5 9B | Q4_K_M | 8,192 | Text | 4.54 | 3.91 | 72.40 | — | — | 3.91 | OK |
| Gemma 4 12B QAT | Q4_0 | 131,072 | Text | 18.71 | 20.68 | 13.58 | — | — | 20.68 | OK |
| Gemma 4 12B QAT | Q4_0 | 65,536 | Text | 8.44 | 17.20 | 16.36 | — | — | 17.20 | OK |
| Gemma 4 12B QAT | Q4_0 | 8,192 | Text | 7.54 | 13.29 | 21.16 | — | — | 13.29 | OK |
| Gemma 4 26B-A4B QAT | Q4_0 | 131,072 | Text | 35.83 | 11.19 | 31.29 | — | — | 11.19 | OK |
| Gemma 4 26B-A4B QAT | Q4_0 | 65,536 | Text | 34.77 | 10.90 | 31.85 | — | — | 10.90 | OK |
| Gemma 4 26B-A4B QAT | Q4_0 | 8,192 | Text | 34.08 | 10.68 | 32.80 | — | — | 10.68 | OK |

Note: `Total test` = Text time + Image time (load excluded). Text tok/s is the average decode speed of the 3 text prompts; image tok/s is the average of the 2 image prompts. Per-prompt numbers are in Section 6 and in the JSON results.

### Qwen4 IQ2_XXS loop 1 re-measurement (8 configurations, 17 runs)

Re-run of the same harness with `loop=1` for Qwen4 35B-A3B IQ2_XXS (the configuration used with opencode). For long vision contexts, `vision_long` applies MoE cache 4,608 MiB, batch 8,192, `LLAMA_LM_HOST_FAST=1`, and `GGML_CUDA_HC_PROMPT_FUSE=1`. Each configuration was measured at least twice; first passes after a fresh load were sometimes 20–35% slower (cold caches / background system load), so the table below shows the **best observed run** per configuration (all passes: `test-results/2026-12-27-loop1/` and `repeats/`).

| Context | Mode | Text decode tok/s (best) | Image decode tok/s (best) | Total test (s) | Load (s) |
|---:|---|---:|---:|---:|---:|
| 163,840 | Text | 34.84 | — | 12.04 | 14.75 |
| 163,840 | Vision | 27.17 | 48.09 | 62.12 | 19.86 |
| 131,072 | Text | 31.36 | — | 14.02 | 16.61 |
| 131,072 | Vision | 30.58 | 46.61 | 62.97 | 19.31 |
| 65,536 | Text | 46.99 | — | 9.26 | 18.24 |
| 65,536 | Vision | 41.16 | 54.32 | 54.82 | 21.68 |
| 8,192 | Text | 52.86 | — | 7.84 | 18.01 |
| 8,192 | Vision | 40.56 | 43.78 | 17.57 | 22.09 |

- **loop 1 vs loop 3 (the `models.json` default)**: at 131,072 Vision, image decode average improved from 21.16 to 45.49–46.61 tok/s (three runs: 36.72 / 45.49 / 46.61) and text average from 20.16 to 30.17–30.58 tok/s (first cold pass 22.46). At 163,840 Vision, image average improved from 20.96 (loop 3) to 48.09; at 65,536 Vision, from 21.29 to 54.32; at 8,192 Vision, from 13.59 to 43.78.
- **Matches real opencode usage**: live opencode traffic through the TUI gateway at 131,072 Vision ON (`IQ2_XXS`, loop 1, active context ~11–13k tokens) recorded steady-state decode **37.7–44.7 tok/s** (364 tokens at 44.68, 255 at 40.81, 113 at 37.68; `tg_3s` up to 45.98 tok/s), with first requests after load at 16.9–17.7 tok/s.
- **Variance**: single-run measurements can shift with cold caches, OS page cache, background RAM usage, and CPU load. Repeated runs at identical settings reached 45–54 tok/s. The long-context + image reference at 150k tokens (development docs) is 26.73 tok/s decode.
- **Image vs text decode speeds (not "images are faster")**: within a Vision run, the 3 text prompts run first (the first one is cold: 24.98 tok/s) and the 2 image prompts run last after the MoE cache / CUDA graphs are warm (46.72 / 46.50 tok/s in the best 131,072 run). `Image decode tok/s` excludes image encoding/prefill: at 131,072 the prompt prefill took 8.2 s for the synthetic image and 36.8 s for the screenshot (decode itself was only 1.2–1.4 s). Long-context Vision ON also selects the faster `vision_long` settings (cache 4,608 MiB, batch 8,192, `LLAMA_LM_HOST_FAST`, `GGML_CUDA_HC_PROMPT_FUSE`) whereas text-only uses cache 3,584 MiB / batch 4,096. Total test time: 62.97 s with images vs 14.02 s text-only at 131,072. Warmed-up text prompts decode at the same 40–54 tok/s (e.g., 8,192 text mode 52.86 tok/s; opencode steady text 44.68 tok/s).

---

## 4. Load-time resources — Before → After load

GPU totals: GPU0 = 8,192 MiB (RTX 2080 SUPER), GPU1 = 4,096 MiB (GTX 1650, display baseline). `Core avg/max` is GPU utilization during the load phase; CPU is the load-phase average/max. Disk P:/C: is the snapshot before load (usage is effectively unchanged by model load).

| Model | Quant | Ctx | Mode | Load (s) | RAM used % Before→After | GPU0 VRAM MiB Before→After | GPU0 Core avg/max % | GPU1 VRAM MiB Before→After | GPU1 Core avg/max % | CPU avg/max % (load) | P:\ used (free) | C:\ used (free) |
|---|---|---:|---|---:|---|---|---|---|---|---:|---|---|
| Qwen4 35B-A3B | IQ2_XXS | 163,840 | Text | 11.42 | 42.1% → 70.5% | 0 → 7,773 | 7.8 / 40 | 840 → 840 | 7.7 / 8 | 16.4 / 42.1 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ2_XXS | 163,840 | Vision | 10.38 | 40.8% → 75.3% | 0 → 7,773 | 8.1 / 25 | 840 → 840 | 7.7 / 8 | 13.8 / 23.9 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ2_XXS | 131,072 | Text | 9.11 | 40.9% → 67.9% | 0 → 7,691 | 7.1 / 27 | 840 → 840 | 8.0 / 8 | 13.6 / 26.3 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ2_XXS | 131,072 | Vision | 10.47 | 40.8% → 72.6% | 0 → 7,691 | 9.1 / 34 | 840 → 840 | 7.4 / 8 | 14.5 / 34.8 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ2_XXS | 65,536 | Text | 8.00 | 41.0% → 63.9% | 0 → 7,461 | 4.7 / 15 | 840 → 840 | 7.8 / 8 | 13.0 / 25.6 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ2_XXS | 65,536 | Vision | 7.72 | 40.9% → 69.1% | 0 → 7,461 | 6.1 / 19 | 840 → 840 | 7.8 / 8 | 13.8 / 25.4 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ2_XXS | 8,192 | Text | 6.81 | 40.6% → 59.4% | 0 → 7,113 | 4.7 / 19 | 840 → 840 | 7.8 / 8 | 12.1 / 23.7 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ2_XXS | 8,192 | Vision | 6.68 | 40.6% → 59.4% | 0 → 6,429 | 7.0 / 19 | 840 → 840 | 7.8 / 8 | 13.1 / 27.9 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ1_S | 163,840 | Text | 8.99 | 41.5% → 65.5% | 0 → 7,113 | 6.8 / 25 | 840 → 840 | 7.7 / 8 | 12.5 / 26.4 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ1_S | 163,840 | Vision | 7.58 | 41.4% → 70.7% | 0 → 7,625 | 9.4 / 23 | 840 → 840 | 7.7 / 8 | 14.6 / 26.4 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ1_S | 131,072 | Text | 6.68 | 41.5% → 63.8% | 0 → 7,049 | 6.2 / 20 | 840 → 840 | 8.0 / 8 | 15.4 / 32.0 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ1_S | 131,072 | Vision | 7.26 | 41.2% → 68.9% | 0 → 7,561 | 8.6 / 21 | 840 → 840 | 7.8 / 8 | 13.4 / 23.5 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ1_S | 65,536 | Text | 7.33 | 41.5% → 62.9% | 0 → 6,901 | 5.8 / 16 | 840 → 840 | 7.8 / 8 | 18.7 / 60.2 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ1_S | 65,536 | Vision | 11.43 | 41.1% → 67.9% | 0 → 7,413 | 5.3 / 27 | 840 → 840 | 7.8 / 8 | 12.5 / 35.6 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ1_S | 8,192 | Text | 9.19 | 38.4% → 56.4% | 0 → 6,629 | 4.1 / 13 | 840 → 840 | 7.7 / 8 | 11.1 / 34.8 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen4 35B-A3B | IQ1_S | 8,192 | Vision | 12.96 | 38.8% → 56.9% | 0 → 5,945 | 4.8 / 10 | 840 → 840 | 7.6 / 8 | 17.2 / 56.1 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen3.5 4B | Q4_K_M | 262,144 | Text | 7.69 | 39.1% → 46.1% | 0 → 6,191 | 4.5 / 9 | 840 → 840 | 7.6 / 8 | 11.3 / 24.3 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen3.5 4B | Q4_K_M | 131,072 | Text | 4.07 | 39.0% → 46.2% | 0 → 4,495 | 2.0 / 7 | 840 → 840 | 8.0 / 8 | 12.3 / 24.3 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen3.5 4B | Q4_K_M | 65,536 | Text | 3.96 | 39.0% → 46.1% | 0 → 3,647 | 3.4 / 12 | 840 → 840 | 8.0 / 8 | 13.4 / 28.2 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Qwen3.5 4B | Q4_K_M | 8,192 | Text | 3.90 | 38.9% → 45.6% | 0 → 2,905 | 4.6 / 16 | 840 → 840 | 7.7 / 8 | 12.9 / 26.2 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Ornith-1.5 9B | Q4_K_M | 131,072 | Text | 9.94 | 39.0% → 47.6% | 0 → 6,685 | 5.7 / 14 | 840 → 840 | 7.8 / 8 | 12.7 / 32.8 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Ornith-1.5 9B | Q4_K_M | 65,536 | Text | 4.45 | 38.9% → 45.7% | 0 → 5,845 | 6.9 / 23 | 840 → 840 | 7.7 / 8 | 12.1 / 27.7 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Ornith-1.5 9B | Q4_K_M | 8,192 | Text | 4.54 | 39.1% → 46.6% | 0 → 5,109 | 9.8 / 38 | 840 → 840 | 7.8 / 8 | 15.0 / 41.8 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Gemma 4 12B QAT | Q4_0 | 131,072 | Text | 18.71 | 39.1% → 57.9% | 0 → 6,217 | 8.2 / 25 | 840 → 840 | 7.7 / 8 | 15.1 / 52.1 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Gemma 4 12B QAT | Q4_0 | 65,536 | Text | 8.44 | 38.3% → 55.0% | 0 → 6,111 | 6.9 / 35 | 840 → 840 | 8.0 / 8 | 16.8 / 39.4 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Gemma 4 12B QAT | Q4_0 | 8,192 | Text | 7.54 | 38.2% → 53.1% | 0 → 6,127 | 10.3 / 44 | 840 → 840 | 8.0 / 8 | 18.4 / 54.6 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Gemma 4 26B-A4B QAT | Q4_0 | 131,072 | Text | 35.83 | 38.2% → 95.1% | 0 → 6,103 | 4.6 / 24 | 840 → 847 | 7.9 / 11 | 18.1 / 67.4 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Gemma 4 26B-A4B QAT | Q4_0 | 65,536 | Text | 34.77 | 31.8% → 91.8% | 0 → 6,031 | 5.0 / 25 | 847 → 847 | 7.6 / 8 | 15.8 / 59.0 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |
| Gemma 4 26B-A4B QAT | Q4_0 | 8,192 | Text | 34.08 | 30.7% → 87.0% | 0 → 6,121 | 5.5 / 27 | 847 → 847 | 7.8 / 8 | 19.0 / 61.6 | 84.2% (41.1 GB free) | 78.2% (101.4 GB free) |

---

## 5. Test-phase resources (load excluded)

| Model | Quant | Ctx | Mode | Test time (s) | GPU0 VRAM avg/peak MiB | GPU0 Core avg/peak % | GPU1 VRAM avg/peak MiB | GPU1 Core avg/peak % | RAM avg/peak % | CPU avg/peak % |
|---|---|---:|---|---:|---|---|---|---|---|---|
| Qwen4 35B-A3B | IQ2_XXS | 163,840 | Text | 23.18 | 7,873 / 7,881 | 35.1 / 61 | 840 / 840 | 7.8 / 8 | 71.5 / 71.8 | 14.2 / 23.5 |
| Qwen4 35B-A3B | IQ2_XXS | 163,840 | Vision | 77.91 | 7,879 / 7,883 | 21.0 / 61 | 840 / 840 | 6.7 / 8 | 77.3 / 78.6 | 38.2 / 100.0 |
| Qwen4 35B-A3B | IQ2_XXS | 131,072 | Text | 22.98 | 7,791 / 7,799 | 34.9 / 62 | 840 / 840 | 7.7 / 8 | 69.1 / 69.4 | 12.3 / 21.2 |
| Qwen4 35B-A3B | IQ2_XXS | 131,072 | Vision | 78.66 | 7,797 / 7,801 | 21.8 / 62 | 840 / 840 | 6.6 / 8 | 74.9 / 76.9 | 38.9 / 100.0 |
| Qwen4 35B-A3B | IQ2_XXS | 65,536 | Text | 22.97 | 7,561 / 7,569 | 34.5 / 63 | 840 / 840 | 7.8 / 8 | 65.1 / 65.3 | 13.6 / 26.2 |
| Qwen4 35B-A3B | IQ2_XXS | 65,536 | Vision | 78.21 | 7,567 / 7,571 | 21.2 / 64 | 840 / 840 | 6.5 / 8 | 71.1 / 72.5 | 38.1 / 100.0 |
| Qwen4 35B-A3B | IQ2_XXS | 8,192 | Text | 22.86 | 7,213 / 7,221 | 34.1 / 64 | 840 / 840 | 7.7 / 8 | 60.6 / 60.9 | 12.4 / 21.1 |
| Qwen4 35B-A3B | IQ2_XXS | 8,192 | Vision | 64.20 | 6,555 / 6,609 | 30.3 / 52 | 840 / 840 | 7.6 / 8 | 61.7 / 62.6 | 12.8 / 54.7 |
| Qwen4 35B-A3B | IQ1_S | 163,840 | Text | 13.00 | 7,208 / 7,217 | 36.4 / 62 | 840 / 840 | 7.8 / 8 | 66.5 / 66.8 | 14.2 / 26.3 |
| Qwen4 35B-A3B | IQ1_S | 163,840 | Vision | 55.57 | 7,727 / 7,729 | 17.7 / 68 | 840 / 840 | 6.1 / 8 | 73.1 / 74.0 | 53.3 / 100.0 |
| Qwen4 35B-A3B | IQ1_S | 131,072 | Text | 12.86 | 7,144 / 7,153 | 36.1 / 63 | 840 / 840 | 7.7 / 8 | 64.8 / 65.0 | 14.0 / 27.5 |
| Qwen4 35B-A3B | IQ1_S | 131,072 | Vision | 55.13 | 7,663 / 7,665 | 18.6 / 66 | 840 / 840 | 6.2 / 8 | 71.0 / 72.1 | 52.0 / 100.0 |
| Qwen4 35B-A3B | IQ1_S | 65,536 | Text | 20.78 | 6,994 / 7,005 | 25.9 / 44 | 840 / 840 | 7.8 / 8 | 68.5 / 77.3 | 13.7 / 42.7 |
| Qwen4 35B-A3B | IQ1_S | 65,536 | Vision | 63.09 | 7,513 / 7,517 | 18.5 / 77 | 840 / 840 | 6.4 / 8 | 72.7 / 88.0 | 47.8 / 100.0 |
| Qwen4 35B-A3B | IQ1_S | 8,192 | Text | 18.69 | 6,721 / 6,731 | 32.5 / 53 | 840 / 840 | 7.5 / 8 | 62.9 / 71.7 | 20.7 / 49.6 |
| Qwen4 35B-A3B | IQ1_S | 8,192 | Vision | 34.51 | 6,056 / 6,119 | 34.5 / 84 | 840 / 840 | 7.7 / 8 | 68.7 / 81.9 | 16.4 / 44.6 |
| Qwen3.5 4B | Q4_K_M | 262,144 | Text | 3.00 | 6,192 / 6,193 | 43.8 / 69 | 840 / 840 | 8.0 / 8 | 46.4 / 46.5 | 13.5 / 20.8 |
| Qwen3.5 4B | Q4_K_M | 131,072 | Text | 2.69 | 4,496 / 4,497 | 44.6 / 69 | 840 / 840 | 8.0 / 8 | 46.1 / 46.3 | 15.3 / 22.1 |
| Qwen3.5 4B | Q4_K_M | 65,536 | Text | 2.67 | 3,648 / 3,649 | 46.2 / 70 | 840 / 840 | 8.0 / 8 | 45.9 / 46.1 | 16.6 / 27.2 |
| Qwen3.5 4B | Q4_K_M | 8,192 | Text | 2.69 | 2,906 / 2,907 | 50.4 / 68 | 840 / 840 | 8.0 / 8 | 45.8 / 45.9 | 16.1 / 24.2 |
| Ornith-1.5 9B | Q4_K_M | 131,072 | Text | 3.92 | 6,687 / 6,687 | 59.4 / 79 | 840 / 840 | 7.7 / 8 | 46.2 / 46.3 | 14.8 / 22.1 |
| Ornith-1.5 9B | Q4_K_M | 65,536 | Text | 3.89 | 5,847 / 5,847 | 60.9 / 96 | 840 / 840 | 8.0 / 8 | 46.0 / 46.2 | 15.1 / 26.7 |
| Ornith-1.5 9B | Q4_K_M | 8,192 | Text | 3.91 | 5,111 / 5,111 | 61.0 / 95 | 840 / 840 | 8.0 / 8 | 46.2 / 46.4 | 15.6 / 25.3 |
| Gemma 4 12B QAT | Q4_0 | 131,072 | Text | 20.68 | 6,219 / 6,219 | 31.3 / 39 | 840 / 840 | 7.9 / 8 | 58.0 / 58.2 | 55.6 / 74.1 |
| Gemma 4 12B QAT | Q4_0 | 65,536 | Text | 17.20 | 6,113 / 6,113 | 30.4 / 37 | 840 / 840 | 7.6 / 8 | 55.3 / 55.5 | 54.9 / 69.4 |
| Gemma 4 12B QAT | Q4_0 | 8,192 | Text | 13.29 | 6,129 / 6,129 | 34.4 / 38 | 840 / 840 | 8.0 / 8 | 52.8 / 52.9 | 54.6 / 65.0 |
| Gemma 4 26B-A4B QAT | Q4_0 | 131,072 | Text | 11.19 | 6,120 / 6,121 | 34.7 / 59 | 847 / 847 | 7.8 / 8 | 95.6 / 95.7 | 48.4 / 69.8 |
| Gemma 4 26B-A4B QAT | Q4_0 | 65,536 | Text | 10.90 | 6,048 / 6,049 | 32.2 / 58 | 847 / 847 | 7.7 / 8 | 92.2 / 92.4 | 51.2 / 69.5 |
| Gemma 4 26B-A4B QAT | Q4_0 | 8,192 | Text | 10.68 | 6,138 / 6,139 | 34.3 / 57 | 847 / 847 | 7.7 / 8 | 87.4 / 87.5 | 51.9 / 69.4 |

---

## 6. Per-prompt results — decode tok/s (elapsed time)

| Model | Quant | Ctx | Mode | text_en | text_jp | text_code | image_shapes | image_screenshot |
|---|---|---:|---|---|---|---|---|---|
| Qwen4 35B-A3B | IQ2_XXS | 163,840 | Text | 21.9 (8.7s) | 23.6 (7.0s) | 14.9 (7.5s) | — | — |
| Qwen4 35B-A3B | IQ2_XXS | 163,840 | Vision | 21.4 (8.7s) | 23.7 (7.0s) | 15.0 (7.5s) | 20.5 (14.3s) | 21.5 (40.4s) |
| Qwen4 35B-A3B | IQ2_XXS | 131,072 | Text | 22.2 (8.5s) | 23.8 (7.0s) | 15.0 (7.5s) | — | — |
| Qwen4 35B-A3B | IQ2_XXS | 131,072 | Vision | 22.0 (8.7s) | 23.5 (7.0s) | 15.0 (7.5s) | 20.6 (14.4s) | 21.7 (41.0s) |
| Qwen4 35B-A3B | IQ2_XXS | 65,536 | Text | 22.2 (8.5s) | 23.8 (6.9s) | 15.1 (7.5s) | — | — |
| Qwen4 35B-A3B | IQ2_XXS | 65,536 | Vision | 21.4 (8.8s) | 23.7 (7.0s) | 15.0 (7.5s) | 20.5 (14.5s) | 22.1 (40.4s) |
| Qwen4 35B-A3B | IQ2_XXS | 8,192 | Text | 22.5 (8.5s) | 24.0 (6.9s) | 15.0 (7.5s) | — | — |
| Qwen4 35B-A3B | IQ2_XXS | 8,192 | Vision | 14.9 (11.1s) | 14.3 (10.7s) | 9.7 (10.8s) | 14.0 (14.9s) | 13.1 (16.7s) |
| Qwen4 35B-A3B | IQ1_S | 163,840 | Text | 32.5 (5.4s) | 38.7 (3.9s) | 24.3 (3.7s) | — | — |
| Qwen4 35B-A3B | IQ1_S | 163,840 | Vision | 33.2 (5.3s) | 43.0 (3.3s) | 29.0 (3.1s) | 38.4 (9.2s) | 38.9 (34.7s) |
| Qwen4 35B-A3B | IQ1_S | 131,072 | Text | 33.4 (5.3s) | 39.0 (3.9s) | 24.5 (3.6s) | — | — |
| Qwen4 35B-A3B | IQ1_S | 131,072 | Vision | 34.0 (5.1s) | 43.4 (3.3s) | 27.9 (3.1s) | 38.6 (9.1s) | 39.6 (34.4s) |
| Qwen4 35B-A3B | IQ1_S | 65,536 | Text | 18.4 (11.5s) | 28.5 (4.9s) | 17.9 (4.4s) | — | — |
| Qwen4 35B-A3B | IQ1_S | 65,536 | Vision | 18.0 (12.2s) | 28.9 (4.7s) | 18.2 (4.2s) | 45.4 (9.2s) | 50.9 (32.8s) |
| Qwen4 35B-A3B | IQ1_S | 8,192 | Text | 25.0 (10.0s) | 31.1 (4.2s) | 16.8 (4.5s) | — | — |
| Qwen4 35B-A3B | IQ1_S | 8,192 | Vision | 16.5 (12.7s) | 26.9 (5.2s) | 18.3 (4.4s) | 36.1 (6.1s) | 41.8 (6.0s) |
| Qwen3.5 4B | Q4_K_M | 262,144 | Text | 110.0 (1.3s) | 114.6 (0.9s) | 115.2 (0.7s) | — | — |
| Qwen3.5 4B | Q4_K_M | 131,072 | Text | 114.0 (1.0s) | 115.0 (0.9s) | 114.6 (0.8s) | — | — |
| Qwen3.5 4B | Q4_K_M | 65,536 | Text | 114.1 (1.0s) | 114.6 (0.9s) | 115.0 (0.7s) | — | — |
| Qwen3.5 4B | Q4_K_M | 8,192 | Text | 113.4 (1.0s) | 114.5 (0.9s) | 114.5 (0.7s) | — | — |
| Ornith-1.5 9B | Q4_K_M | 131,072 | Text | 71.8 (1.1s) | 72.5 (1.4s) | 72.8 (1.4s) | — | — |
| Ornith-1.5 9B | Q4_K_M | 65,536 | Text | 72.4 (1.1s) | 72.5 (1.4s) | 72.6 (1.4s) | — | — |
| Ornith-1.5 9B | Q4_K_M | 8,192 | Text | 72.1 (1.1s) | 72.5 (1.4s) | 72.5 (1.4s) | — | — |
| Gemma 4 12B QAT | Q4_0 | 131,072 | Text | 13.6 (7.4s) | 13.6 (7.2s) | 13.6 (6.0s) | — | — |
| Gemma 4 12B QAT | Q4_0 | 65,536 | Text | 16.4 (6.1s) | 16.1 (6.2s) | 16.6 (5.0s) | — | — |
| Gemma 4 12B QAT | Q4_0 | 8,192 | Text | 21.2 (4.7s) | 21.1 (4.7s) | 21.1 (3.9s) | — | — |
| Gemma 4 26B-A4B QAT | Q4_0 | 131,072 | Text | 29.7 (4.3s) | 31.8 (3.7s) | 32.4 (3.1s) | — | — |
| Gemma 4 26B-A4B QAT | Q4_0 | 65,536 | Text | 30.4 (4.1s) | 32.2 (3.7s) | 33.0 (3.1s) | — | — |
| Gemma 4 26B-A4B QAT | Q4_0 | 8,192 | Text | 31.9 (4.1s) | 32.6 (3.6s) | 33.9 (3.0s) | — | — |

`—` = not run (non-vision configuration). `ERR` = request failed. Detailed token counts, prefill/decode tok/s, response previews, and full resource snapshots are in `test-results/2026-12-27/` (and `summary.json`).

---

## 7. Artifacts / reproduction

- Harness (development workspace): `scripts/tui_test_matrix.py` (uses the TUI sidecar on ports 8787/8788/8789).
- Raw results: `test-results/2026-12-27/summary.json` and one JSON per run (copied in this repository).
- Qwen4 IQ2_XXS loop 1 re-measurement: `test-results/2026-12-27-loop1/summary.json`, one JSON per configuration, and repeat runs in `test-results/2026-12-27-loop1/repeats/`.
- Test images: `test-results/assets/tui_test_image.png` (synthetic shapes/text) and `test-results/assets/gui.png` (screenshot).
- Re-run (development workspace): `.venv\Scripts\python.exe scripts\tui_test_matrix.py`

---

## 8. Observations

- **All 29 configurations succeeded** (load + 3 text prompts × 96 tokens; Qwen4 vision configurations also ran 2 image prompts × 64 tokens). No OOM or failed request occurred.
- **Fastest overall: Qwen3.5 4B (Q4_K_M)** — 113–115 decode tok/s at every context from 8,192 to 262,144; 3 text prompts took 2.7–3.0 s total; load 3.9–7.7 s; GPU0 VRAM 2.9–6.2 GiB.
- **Ornith-1.5 9B (Q4_K_M)** — stable 72.4–72.5 decode tok/s across 8,192 / 65,536 / 131,072; 3.9 s total text time; load 4.4–9.9 s; GPU0 VRAM 5.0–6.5 GiB.
- **Qwen4 35B-A3B** (GPU0 VRAM peak 7,517–7,883 MiB, 92–96% of 8 GiB):
  - **IQ2_XXS (loop 3)**: 3 text prompts 20.0–20.5 tok/s average (22.9–23.3 s total). Vision image average 21.0 tok/s at long contexts and 13.6 tok/s in the short 8,192 GPU-mmproj mode; image tests took 54.7–55.4 s at 64k–163k and 31.6 s at 8k.
  - **IQ1_S (loop 2)**: 3 text prompts 21.6–35.1 tok/s average (13.0–20.8 s total; fastest at 131k/163k). Vision image average 38.7–48.2 tok/s at long contexts and 39.0 tok/s at 8k; image tests took 42.0–43.9 s at 64k–163k and 12.2 s at 8k.
  - Adding vision slows text decode only slightly at long contexts (e.g. IQ2 20.1–20.5 → 20.0–20.2 tok/s; IQ1 32.3/31.9 → 35.1 tok/s at 131k/163k) but increases test time and CPU usage because of image encoding; at 8,192 the short-vision GPU-mmproj mode lowers text decode speed while making images much faster to encode.
  - Synthetic image recognition worked in every Qwen4 vision configuration (blue/red/green/black/white, square/circle/triangle, text “HIKARI 42”); the screenshot was recognized as the HIKARI-K local AI interface.
- **Gemma 4 12B QAT (Q4_0)** — 21.2 tok/s at 8k, 16.4 at 64k, 13.6 at 131k; load 7.5 / 8.4 / 18.7 s; GPU0 VRAM ~6.1–6.2 GiB; CPU average ~55% during tests.
- **Gemma 4 26B-A4B QAT (Q4_0)** — 31.3–32.8 tok/s; load 34.1–35.8 s; GPU0 VRAM ~6.0–6.1 GiB; system RAM became very tight after load: 87.0–95.1% used (95.6–95.7% peak during tests), so 131k is close to the 16.9 GB system RAM limit.
- **Before → After model load**: RAM and VRAM rise as expected with context size and quantization. Qwen4 uses 6,429–7,773 MiB GPU0 VRAM after load (8,192-context vision mode is the lowest); Gemma 26B raises system RAM from ~31–38% before to 87–95% after load. Load-phase GPU0 core averages are mostly ~4–10% with short spikes (up to 44%); test-phase core averages are ~18–61% depending on model.
- **GPU1 (GTX 1650, display GPU)**: remained at its display baseline (~840–847 MiB VRAM, ~7.5–8% core utilization) in every run. Models are loaded exclusively on GPU0 (`CUDA0`); no inference was offloaded to GPU1.
- **Disk usage**: P:\ was 84.2% used (41.1 GB free) and C:\ was 78.2% used (101.4 GB free) at test time; usage did not change during inference runs.
- **Caveats**: prompts are short/medium and thinking is disabled (`chat_template_kwargs.enable_thinking=false`) to measure raw decode/prefill performance at the configured context size — these are not full-context (e.g. 262k-token) prefill stress tests. Each configuration was run once; OS disk cache/thermal state and the sidecar’s Qwen4 working-set trim can affect run-to-run load/decode times slightly. `Before` = immediately before load (ejected, 2 s cooldown); `After` = immediately after `/health` first returns 200; load time excludes the first inference request.

