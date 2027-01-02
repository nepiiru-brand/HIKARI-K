[English](README.md) | 日本語

# HIKARI-K

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)
[![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11-0078D4?logo=windows&logoColor=white)](https://www.microsoft.com/windows/)
[![Runtime](https://img.shields.io/badge/Runtime-llama.cpp%20b13435-4B5563)](https://github.com/ggml-org/llama.cpp)
[![API](https://img.shields.io/badge/API-OpenAI--compatible-412991)](https://platform.openai.com/docs/api-reference)

**Created by Nepiiru**

HIKARI-K は、ローカルの `llama.cpp` モデルを管理・実行するためのターミナル UI（TUI）、ローカルチューニング、OpenAI 互換 API ゲートウェイをまとめた、Windows 向けのローカル完結型 AI コンソールです。8 GB VRAM のような限られた構成でも、実用的な長文コンテキストと高速なローカル推論を扱えることを目指しています。

- **TUI**: モデル管理、ロード・取り外し、RAM/VRAM/RSS 監視、システムプロンプト編集、API 設定、キーボードとマウスの両方に対応。
- **ローカルチューニング**: TUI から名前付きチューニングを開始し、`light` / `medium` / `full` の探索や任意のコンテキスト・量子化比較を行い、保存したチューニングをモデルロード時に選択可能。
- **OpenAI 互換 API**: `http://127.0.0.1:8765/v1` を外部クライアントへ提供。ストリーミングとシステムプロンプトの自動注入に対応。
- **モデルカタログ**: プロジェクト直下の `models.json` が、モデル定義・Hugging Face の取得元・量子化・UI 設定の唯一の情報源です。

> この配布物には **TUI とその Core のみ** を収録しています。**モデルの重み（GGUF）と `llama.cpp` の実行ファイルは含まれていません**。セットアップスクリプトまたは手動で用意し、モデルは TUI からダウンロードしてください。

## 目次 (Table of Contents)

- [特徴 (Features)](#特徴-features)
- [デモ (Demo)](#デモ-demo)
- [動作環境 / 前提条件 (Prerequisites)](#動作環境--前提条件-prerequisites)
- [インストール (Installation)](#インストール-installation)
- [使い方 (Usage)](#使い方-usage)
- [設定 / 環境変数 (Configuration)](#設定--環境変数-configuration)
- [ディレクトリ構成 (Directory Structure)](#ディレクトリ構成-directory-structure)
- [開発・テスト (Development & Testing)](#開発テスト-development--testing)
- [ロードマップ (Roadmap)](#ロードマップ-roadmap)
- [コントリビュート (Contributing)](#コントリビュート-contributing)
- [ライセンス (License)](#ライセンス-license)
- [作者 / 連絡先 (Author & Contact)](#作者--連絡先-author--contact)

## 特徴 (Features)

- **TUI ダッシュボード**: 常設タブは `1 Main` / `2 Models` / `3 API` の 3 つ。テキスト入力、確認、チューニングオプション、ロード時のチューニング選択は中央のポップアップで表示します。
- **モデル管理**: Hugging Face URL からのモデル追加、量子化候補の再取得、重みのダウンロード、量子化の選択、モデル ID・表示名・コンテキスト長の編集、Vision とお気に入りの切り替え、Qwen4 の loop 設定変更に対応。
- **削除の分離**: ローカルファイルだけを削除して JSON 定義を残す操作と、JSON 定義だけを削除してローカルファイルを local-only として残す操作を分けています。量子化削除時も共有 Engram / `mmproj` は残します。
- **リソース監視**: RAM、VRAM、サーバー RSS をライブ表示。ポーリングはバックグラウンドで動くため、キー入力が固まりません。
- **システムプロンプト**: 編集・保存したプロンプトを `/v1/chat/completions` に自動注入します。既定は `You are a helpful assistant. Answer in the user's language.` で、空にすると注入を無効化します。
- **OpenAI 互換ゲートウェイ**: `/v1/models`、`/v1/chat/completions`、SSE ストリーミング、モデル名エイリアス、その他の `/v1/*` プロキシに対応。モデル未ロードでも `/v1/models` は応答し、推論リクエストは `model_not_loaded` の `502` を返します。
- **ローカルチューニング**: 名前付きチューニング、自動・手動プロファイル、ハードウェア／成果物指紋、回帰防止、隔離ポートでの候補実行、キャンセル、ポータブル基準値に対応。
- **Qwen4 対応**: IQ2_XXS / IQ1_S、loop 1/2/3、Vision 入力、コンテキスト設定、省メモリ構成の名前付きチューニングに対応。研究用のネイティブ Looped-Qwen4 エンジンは別コンポーネントであり、この配布物には含まれません。
- **マウス操作**: クリック、ホイール、ダブルクリック、モーダルのボタンクリックに対応。Windows は Raw Console Input、POSIX は SGR マウスレポートを使用します。

## デモ (Demo)

実際の動作は TUI で確認できます。

```powershell
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1
```

対話ループに入らず 1 画面だけ描画する場合:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1 -Snapshot
```

### 最新の v1 再計測（テスト環境）

以下は 2026-12-31 にテスト PC で行った v1 再計測のローカル実測値です。環境は RTX 2080 SUPER 8 GB + GTX 1650 4 GB、Core i3-12100F、RAM 16.88 GB、Windows native。詳細とプロンプト別データは [docs/v1/all.md](docs/v1/all.md) を参照してください。

| モデル | 量子化 | loop / コンテキスト | Vision | decode 平均（最小-最大）tok/s | ロード | システムRAMピーク | VRAMピーク |
|---|---|---:|---|---:|---:|---:|---|
| Qwen4 35B-A3B | IQ2_XXS | loop 1 / 131,072 | ON | **63.75** (57.65-67.04) | 51.20 s | 15.66 GB | GPU0 7,665 / GPU1 2,202 MiB |
| Qwen4 35B-A3B | IQ2_XXS | loop 1 / 163,840 | ON | 36.30 (21.51-53.99) | 19.21 s | 15.63 GB | GPU0 7,053 / GPU1 969 MiB |
| Qwen4 35B-A3B | IQ1_S | loop 2 / 131,072 | ON | 36.12 (21.39-52.67) | 9.23 s | 13.49 GB | GPU0 7,665 / GPU1 960 MiB |
| Qwen3.5 4B | Q4_K_M | 262,144 | OFF | **112.45** (106.05-115.66) | 8.67 s | 6.51 GB | GPU0 6,203 / GPU1 960 MiB |
| Ornith-1.5 9B | Q4_K_M | 163,840 | OFF | **72.59** (72.38-72.83) | 10.31 s | 6.00 GB | GPU0 7,107 / GPU1 960 MiB |
| Gemma 4 12B QAT | Q4_0 | 65,536 | OFF | 16.27 (15.80-16.51) | 18.00 s | 7.96 GB | GPU0 6,153 / GPU1 960 MiB |
| Gemma 4 26B-A4B QAT | Q4_0 | 131,072 | OFF | 32.80 (31.71-33.62) | 34.59 s | 15.67 GB | GPU0 6,139 / GPU1 960 MiB |

注意:

- 5 本の短〜中程度のプロンプト（テキスト 3 本、最大 96 tokens。Vision ON では画像 2 本、最大 64 tokens）を `temperature=0`、思考無効で計測したものです。長文を満杯に詰めた prefill の stress test ではありません。
- Qwen4 IQ2_XXS loop 1 Vision 131k の行は、テスト PC のローカルな手動チューニングプロファイルを適用した値です。それ以外の行は、一致するローカルプロファイルがない場合はポータブル基準値を使用しました。ローカルのチューニングデータがない新規環境では、チューニングまたはプロファイル保存を行うまで値が変わる可能性があります。
- v1 再計測当時は GPU1 がディスプレイ用（約 960 MiB）で、モデルは GPU0 にロードしていました。Qwen4 IQ2_XXS / 131k / Vision ON の行は GPU1 に `mmproj` を置くデュアルGPU用ローカルプロファイルを使用しています。後述の単一GPU検証では GPU1 を完全に使いません。
- Qwen4 の行には別途入手が必要なネイティブ Looped-Qwen4 エンジンが必要で、この配布物には含まれていません。
- 以前の全構成マトリクスは `results/` と [TEST_RESULTS_JP.md](TEST_RESULTS_JP.md) にあります。README のハイライトは上記の 2026-12-31 再計測を優先しています。

### 省メモリプロファイルの例（Qwen4 IQ2_XXS loop 1 / 131k / Vision ON）

名前付きチューニングを使うと、高速プロファイルと省メモリプロファイルを並べて保持できます。同じ PC でのローカル検証では、次の 2 プロファイルを計測しました。

| ローカルプロファイル | システムRAMピーク | ロード | decode 平均（最小-最大）tok/s | VRAMピーク |
|---|---:|---:|---|---|
| 高速decode（手動プロファイル） | 15.66 GB | 51.2 s | 63.75 (57.65-67.04) | GPU0 7,665 / GPU1 2,202 MiB |
| **省メモリ8GB（名前付きチューニング）** | **7.35 GB** | 12.6 s | 32.28 (22.37-44.18) | GPU0 7,621 / GPU1 2,192 MiB |

省メモリプロファイルは、高速設定に `LLAMA_MOE_CACHE_MATERIALIZE=0` と `LLAMA_MOE_CACHE_DEVICE=0` を追加し、Working Set を 500 MB 超で連続トリムし、ウォームアップを無効化した構成です。システムRAM使用量（Windows 全体の used）は、計測前 5.21 GB に対して、ロード中ピーク 7.02 GB、5 プロンプトテスト中ピーク 7.35 GB、プロセス RSS ピーク 0.79 GB でした。プロファイル名は任意に付けられるもので、設定はローカルの `tuning.json` にのみ保存され、このリポジトリには同梱されません。システムRAM使用量は他アプリや Windows の状態で変動するため、自分の PC で再計測してください。作成・選択方法は以下のチューニング節を参照してください。

### 正真正銘の単一GPU 8GB VRAM 検証（64k / 128k、2026-12-31）

テスト PC を単一 GPU 構成に切り替えて検証しました。表示は RTX 2080 SUPER 8 GB（GPU0）に接続され、デスクトップ表示用に約 800 MiB を使用しています。GTX 1650 は `nvidia-smi -L` に表示されず、モデル用途には使っていません。全構成で `CUDA_VISIBLE_DEVICES=0`、`--device CUDA0`、`mmproj` は `CPU` または `CUDA0` のみです。以下の GPU0 ピークは表示用使用量を含む **カード全体の使用量 ≤ 8,192 MiB** を表します。

| ローカル名前付きチューニング | ctx | System RAM | 主な設定 | decode 平均（3回平均 / 中央値） | 3回の範囲 | GPU0 ピーク | System RAM ピーク | load |
|---|---:|---|---|---:|---:|---:|---:|---:|
| `8GBVRAM_64k_高速` | 65,536 | 無制限 | CPU mmproj, cache4096, b4096/u2048, fast env | **65.86 / 65.94** tok/s | 65.59–66.06 | **7,819 MiB** | 16.08 GB | 20.13 s |
| `8GBVRAM_64k_省メモリ8GB` | 65,536 | **8GB以下** | CUDA0 mmproj, cache2816, memory env, trim500 | **30.99 / 33.31** tok/s | 25.88–33.77 | **7,621 MiB** | **5.84 GB** | 7.85 s |
| `8GBVRAM_131k_高速` | 131,072 | 無制限 | CPU mmproj, cache4096, b4096/u2048, fast env | **64.64 / 64.75** tok/s | 64.35–64.83 | **7,907 MiB** | 16.19 GB | 19.79 s |
| `8GBVRAM_131k_省メモリ8GB` | 131,072 | **8GB以下** | CUDA0 mmproj, cache2816, memory env, trim500 | **29.24 / 30.10** tok/s | 25.08–32.54 | **7,815 MiB** | **6.22 GB** | 9.51 s |

- 4 プロファイルすべて GPU0 ピーク ≤ 8,192 MiB（最小余裕 285 MiB）、省メモリ2プロファイルとも System RAM ≤ 8.00GB（最小余裕 1.78GB）を達成。
- 「高速」は decode 平均を最大化するため CPU mmproj + cache4096 を採用。GPU0 mmproj + cache2816 の代替構成は decode 61.65 tok/s（64k）/ 60.41 tok/s（131k）だが、画像 prefill が約 280 / 270 tok/s と速く、5プロンプト合計が約 **10.3 / 10.6秒**（CPU mmproj は約 40.6 / 40.7秒）になる。最終4プロファイルには含めず、参考結果として保存している。
- 省メモリ構成は `LLAMA_MOE_CACHE_MATERIALIZE=0` + `LLAMA_MOE_CACHE_DEVICE=0`、500 MB 超の連続 Working Set トリム、warmup 無効。warmup 無効では OS ページキャッシュが冷えた回に遅くなることがあり、3回の範囲には約25 tok/sの回が含まれる（温まった回は32〜34 tok/s）。warmup を有効にすると 38.27 / 35.54 tok/s に上がるが、load は 56.1 / 67.8秒、System RAM ピークは 5.97 / 6.64GB になる。
- 既存の `高速decode` / `省メモリ8GB` は GTX 1650 を含む CUDA0,CUDA1 設定のため、単一GPU環境では新しい `8GBVRAM_*` を選択してください（既存プロファイルはローカル `tuning.json` に残しています）。
- 詳細とプロンプト別結果・注意点: [docs/39_QWEN4_SINGLE_GPU_8GB_VRAM.md](docs/39_QWEN4_SINGLE_GPU_8GB_VRAM.md)、集計: [results/single_gpu_8gb_20261231/summary.json](results/single_gpu_8gb_20261231/summary.json)。

### 単一GPU 131k Vision ON：80 tok/s 挑戦（2027-01-01）

単一表示の RTX 2080 SUPER 8 GB（display 込み、今回の WDDM ベースライン約 530〜610 MiB）、GTX 1650 未使用、Core i3-12100F、RAM 16.88GB、Windows native。5プロンプト（テキスト3本 max96 + 画像2本 max64、temperature 0、thinking 無効）。ローカル実測のみ、Web検索は不使用。

| ローカル名前付きチューニング | quant | 3回平均 / 中央値 | 3回の範囲 | プロンプト別平均 (en / jp / code / shapes / screenshot) | GPU0 ピーク |
|---|---|---:|---:|---|---:|
| **`IQ1S_131k_DFlash80`** | IQ1_S | **87.24 / 87.55** tok/s | 86.20–87.96 | 68.70 / 73.02 / **109.04** / **101.52** / **83.91** | **7,952 MiB** |
| **`IQ1S_131k_高速安定`** | IQ1_S | **74.72 / 74.43** tok/s | 74.16–75.56 | 71.88 / 76.15 / 72.85 / 76.59 / 76.12 | **7,948 MiB** |
| **`8GBVRAM_131k_DFlash`** | IQ2_XXS | **70.67 / 71.15** tok/s | 67.34–73.53 | 60.45 / 58.53 / 88.81 / 85.50 / 60.07 | **7,963 MiB** |
| （参考）IQ2_XXS baseline | IQ2_XXS | 61.45 / 61.45 tok/s（2回） | 60.40–62.49 | 61.92 / 64.66 / 57.12 / 62.72 / 60.80 | 7,708 MiB |

- **平均80 tok/s超**は軽量な **IQ1_S** quant + DFlash2 ドラフト + アダプティブ停止（`IQ1S_131k_DFlash80`）で達成: 平均 87.24 tok/s（中央値 87.55、3回 86.20–87.96）。code / image_shapes / image_screenshot は 109 / 101.5 / 83.9 tok/s。文章プロンプトは 69〜73 tok/s 前後。
- **平均70 tok/s超**は現行の **IQ2_XXS** quant + DFlash2（`8GBVRAM_131k_DFlash`）でも到達: 平均 70.67 tok/s。ただし文章プロンプトは 58〜60 tok/s 前後で、VRAM 余裕が小さく実行ごとの振れが大きい（67.34–73.53）。IQ2_XXS で平均80は未達。
- `IQ1S_131k_高速安定` はドラフトなしで全プロンプト 70 tok/s 超（平均 74.72 tok/s）。
- IQ1_S プロファイルは `kv_resident=0`（KV を全 VRAM に置く）にすることで host expert 全40レイヤ 7,056 MiB を pinned host 登録枠に収め、device lookup を使える。IQ2_XXS は host expert 8,880 MiB が登録枠を超える。
- DFlash2 プロファイルはドラフトファイル `models/qwen4-35b-a3b/mtp/MTP/dflash-Qwen4-35B-A3B-Q4_K_M.gguf`（240,357,440 bytes、SHA-256 `6105d5449d575c797247cd624b72fe8c36f5507d371285ce1036a902edb8b4ca`）と、`patches/qwen4-dflash2-adaptive-skip.patch` を適用して再ビルドしたネイティブエンジンが必要（1ラウンドの受理数が閾値未満ならドラフトを `n=0` で停止）。env: `LLAMA_DFLASH2_HEAD_VIEW=1`, `LLAMA_DFLASH2_CONV_FUSE=1`, `LLAMA_DFLASH2_ADAPT_SKIP=1`, `LLAMA_DFLASH2_ADAPT_MIN_ACC=1.0`, `LLAMA_DFLASH2_ADAPT_DWELL=4`。
- 全実行で GPU0 合計使用量 ≤ 8,192 MiB（最大 7,963 MiB）。7,950 MiB 前後が崖で、超えると計算フォールバックで decode が急落する。余裕を増やしたい場合は IQ1_S hybrid で `cache_mib=3328`（1回計測 85.01 tok/s、GPU0 ピーク 7,710 MiB）。
- 詳細: [docs/40_QWEN4_SINGLE_GPU_80TPS.md](docs/40_QWEN4_SINGLE_GPU_80TPS.md)、集計: [results/single_gpu_8gb_20270101/summary.json](results/single_gpu_8gb_20270101/summary.json)。

### 単一GPU 131k Vision ON：UD-IQ4_XS（2027-01-02）

同じ RTX 2080 SUPER 8 GB（display 込み）、GTX 1650 未使用、RAM 16.88GB。5プロンプト平均 50 tok/s を目標に検証し、**50 tok/s は未達**でした。

| ローカル名前付きチューニング | quant | 3回平均 / 中央値 | 3回の範囲 | プロンプト別平均 (en / jp / code / shapes / screenshot) | GPU0 ピーク |
|---|---|---:|---:|---|---:|
| **`IQ4XS_131k_最適化`** | UD-IQ4_XS | **26.16 / 26.44** tok/s | 25.53–26.52 | 30.63 / 35.64 / 25.80 / 27.14 / 11.60 | **7,945 MiB** |

- IQ4_XS の expert は 16,640 MiB（256 expert × top-8 × 40 layers、1 expert 1.624 MiB）+ dense 約2.33GiB。20.5GB モデルは RAM にも VRAM にも収まらない。エンジンへ `patches/qwen4-moe-cache-iq4xs-partial-materialize.patch` を追加し、host expert の部分 materialize（`LLAMA_MOE_CACHE_MATERIALIZE_MB` / `..._PIN_MB` / `..._ORDER` / `..._RESERVE_MB`）、純LRU（`LLAMA_MOE_CACHE_LRU=1`）、時間計測・トレースを実装。最終構成は cache 4224MiB、batch 2048/ubatch 1024、materialize 9216MiB（6144MiB pinned）、トレースに基づくレイヤ順。
- テキスト3本のみなら平均 30.69 tok/s。`image_screenshot` の decode は実行間の振れが大きく（実測 4.4〜21.6 tok/s）、最終3回は 11.3〜12.2 tok/s。同設定の先行試行では screenshot 19.96 tok/s・5プロンプト平均 27.76 tok/s を記録した回もある。
- アップロード無しの計算下限は 68.3 tok/s（14.7 ms/token）。VRAM キャッシュは expert の約25%（hit 85.61%）で、1トークンあたり約40回の expert アップロード（direct I/O 約1.7GB/s + RAM H2D 6〜12GB/s）が残る。50 tok/s にはアップロードを約4分の1にする必要があり、8GB VRAM + 16.88GB RAM の構成では容量不足。DFlash2、CPU share、キャッシュ拡大、マルチディスク複製は検証の上で不採用。
- 詳細: [docs/41_QWEN4_SINGLE_GPU_IQ4_XS.md](docs/41_QWEN4_SINGLE_GPU_IQ4_XS.md)、集計: [results/single_gpu_8gb_20270102/summary.json](results/single_gpu_8gb_20270102/summary.json)。

### 単一GPU 131k Vision ON：UD-IQ2_XXS DFlash2（2027-01-02）

同じ RTX 2080 SUPER 8 GB（display 込み）、GTX 1650 未使用、RAM 16.88GB。5プロンプト平均を3回平均で 88 tok/s 以上・全プロンプト最低 75 以上・最大 100 以上とする仮定目標に対し、**未達**でした。

| ローカル名前付きチューニング | quant | 結果 | プロンプト別 (en / jp / code / shapes / screenshot) | GPU0 ピーク |
|---|---|---:|---|---:|
| **`IQ2XXS_131k_DFlash2_Q4KS`**（クリーン状態1回） | UD-IQ2_XXS | **平均 83.78 tok/s**（最低 68.17 / 最大 108.44） | 68.17 / 71.40 / 98.16 / 108.44 / 72.71 | **7,933 MiB** |
| 同設定・リモートデスクトップGPU負荷下の3回反復 | UD-IQ2_XXS | 64.60 / 69.86 / 73.83（平均 **69.43**） | 55.87 / 57.71 / 82.63 / 92.28 / 58.66 | 7,943 MiB |
| （参考）旧 Q4_K_M ドラフト、クリーン状態 | UD-IQ2_XXS | 83.29 tok/s | 68.71 / 70.83 / 97.05 / 107.95 / 71.90 | 7,949 MiB |

- 構成: MoE cache 4480 MiB、batch 1024/ubatch 512、kv_resident 8192、DFlash2 `n_max=2` / `p_min=0.40` / `n_ubatch=8`、ドラフト `dflash-Qwen4-35B-A3B-Q4_K_S.gguf`（233,861,184 bytes、SHA-256 `9b5785789f19ab5fb33f12704f0ebe3bc064df4a3b8d336d6c830808949f9881`、Q4_K_M から `llama-quantize --allow-requantize ... Q4_K_S`）。既存3パッチ以外の新規エンジンパッチは不要でした。
- 負荷状態では Q4_K_M ドラフトの forward が 9.16 ms/round（Q6_K テンソルを含むため）だったのに対し Q4_K_S は 1.44 ms、text 3本平均が 61.33 → 79.41 tok/s（+29%）。クリーン状態では両者とも 1.4〜1.5 ms で同等（79.15 vs 79.41）。
- `n=4` は text_code で 115.25 tok/s（n2 は 98.16）だが、text_en 55.95 / screenshot 52.45 など文章・画像で大きく低下。adaptive（score-based / start4-floor2 / promote-on-perfect）はいずれも n2 固定を下回りました。cache 4608/4800 は崩壊（52.28/32.35）、CPU expert pool（72〜74）、kv_resident=0（76.1）、n3、p_min 0.5〜0.9 も劣後。
- 目標との差: 平均 88 まで +4.2、最低 75 まで text_en で +6.8（+10%）。host expert 8,880 MiB は WDDM のピン留め上限を超え 16/40 層が host lookup のまま。追加1検証トークンあたり約 8.6 ms（host lookup 同期、MoE miss H2D、delta-net ロールバック）が残ります。83.78 → 64.60 の変動はリモートデスクトップの GPU キャプチャ（アイドル時 `remoting_desktop` 約11%）とメモリ逼迫に対応していました。
- 詳細: [docs/42_QWEN4_SINGLE_GPU_IQ2_XXS.md](docs/42_QWEN4_SINGLE_GPU_IQ2_XXS.md)、集計: [results/single_gpu_8gb_20270102_iq2xxs/summary.json](results/single_gpu_8gb_20270102_iq2xxs/summary.json)。

上記の性能値はすべてローカル実測であり、計測に Web 検索は使用していません。

## 動作環境 / 前提条件 (Prerequisites)

| 項目 | 要件 |
|---|---|
| OS | Windows 10/11 x64（macOS・Linux は動作確認を行っていません） |
| Python | 3.10 以上（3.12 推奨） |
| GPU | NVIDIA GPU（CUDA 12.4 ビルドの `llama.cpp` を想定）。8 GB VRAM 以上推奨 |
| ネットワーク | モデル追加・ダウンロード時に Hugging Face へ接続できること |
| ディスク | 選択するモデルに応じた空き容量（例: Qwen3.5-4B Q4_K_M は約 2.7 GB） |
| ターミナル | 最低 76x22、推奨 80x24 以上 |

gated モデルをダウンロードする場合は環境変数 `HF_TOKEN` を設定してください。モデルの重みと `llama.cpp` の実行ファイルはこのリポジトリに含まれていません。

## インストール (Installation)

### 自動セットアップ（Windows）

```powershell
cd HIKARI-K
powershell -ExecutionPolicy Bypass -File scripts\bootstrap.ps1
```

`scripts/bootstrap.ps1` は `.venv` の作成（`uv` があれば利用し、なければ `py -3.12` / `py -3` / `python`）、`requirements.txt` のインストール、Windows CUDA 12.4 向け `llama.cpp` **b13435** の `vendor\llama-b13435\` へのダウンロードを行います。

セットアップ前に `scripts\tui.ps1` を実行し、`.venv` または `llama-server.exe` が無い場合は、TUI 起動前に `scripts\bootstrap.ps1` を自動実行します。

### 手動セットアップ

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

Windows CUDA 12.4 ビルドの `llama.cpp` を展開し、`vendor\llama-b13435\llama-server.exe` に配置するか、環境変数で既存の実行ファイルを指定します。

```powershell
$env:HIKARI_LLAMA_SERVER = "C:\path\to\llama-server.exe"
```

### 最初のモデル

1. TUI を起動します（`scripts\tui.ps1`）。
2. `2` キーで **Models** 画面を開き、`Qwen3.5 4B` などのモデルを選びます。
3. `Enter` で **Settings** 画面を開き、未導入の量子化行を選んで `Enter` を押します。
4. ダウンロード確認で `y` または `Enter` を押します。進捗はヘッダーと Settings 画面に表示されます。
5. `Esc` で戻り、`1` キーで **Main** 画面へ移動します。
6. モデルを選んで `Enter` でロードします。`u` で取り外せます。

Main 画面で未導入の量子化のまま `Enter` を押した場合も、ダウンロード確認が表示されます。

## 使い方 (Usage)

### クイックスタート

```powershell
# TUI を起動（既定: OpenAI 8765 / 内部 llama-server 8766 / TUI sidecar 8770）
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1

# ポートを変更する例（TUI sidecar / 内部 llama-server / OpenAI ゲートウェイ）
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1 -Port 8780 -LlamaPort 8767 -OpenAiPort 8775
```

| ポート | 既定値 | 用途 |
|---|---:|---|
| OpenAI 互換ゲートウェイ | 8765 | 外部クライアント向け API（`/v1/*`） |
| 内部 `llama-server` | 8766 | TUI が起動・停止する推論サーバー |
| TUI 制御 API（sidecar） | 8770 | TUI が使うローカル管理 API |

TUI は sidecar を自動起動し、終了時に管理対象サーバーと sidecar のプロセスツリーを停止します。ターミナルを強制終了した場合も、sidecar の親プロセス監視により残留プロセスを防ぎます。

### TUI の画面と操作

#### 1 Main

- モデル一覧、選択中モデルの構成、RAM/VRAM/RSS、システムプロンプトを表示します。
- `↑` / `↓`: モデル選択。
- `Enter`: 選択中モデルをロード。互換性のある名前付きチューニングがある場合は **モデルをロード** ダイアログが開き、現在の設定・保存済みの名前付きチューニング・**＋ 新規作成** から選べます。候補は現在の量子化・loop・Vision・コンテキストに一致する互換なものだけで、無い場合は現在の設定で直接ロードします。
- `u`: ロード中のモデルを取り外す。
- `n`: 新規チューニングを開始（名前入力 → 実行オプション）。
- `t`: 量子化切替。`v`: 対応モデルの Vision ON/OFF。`o`: Qwen4 の loop 回数切替。
- `c` またはコンテキスト行クリック: コンテキスト長の入力ポップアップ。
- `s` / `m`: 選択中モデルの **Settings** 画面を開く。
- `p`: システムプロンプト編集（`Ctrl+S` 保存 / `Esc` キャンセル）。
- `2` / `Tab`: **Models** 画面。`3`: **API** 画面。`f`: お気に入り。`r`: 更新。`q`: 終了。
- `PgUp` / `PgDn` / `Home` / `End`: 長いシステムプロンプトのスクロール。

#### 2 Models

- ローカルにダウンロード済みのモデル、お気に入り、`models.json` に定義されたモデル、JSON 外のローカル GGUF を表示します。
- `↑` / `↓` またはクリック: 選択。`Enter` またはダブルクリック: **Settings** を開く。
- `a`: Hugging Face URL からモデルを追加。リポジトリ内の `.gguf` 量子化と `mmproj` を検出して `models.json` に追加します。オフラインなどで検出に失敗しても URL エントリは保存されます。
- `f`: お気に入り切替。
- `d`: 選択中の量子化のローカルファイルを削除（分割 GGUF は全シャード）。JSON 定義は残します。
- `x`: `models.json` からモデルを削除。ローカルファイルは残し、local-only として表示を継続します。
- `r`: 更新。`Esc`: Main へ戻る。

#### Settings

`2 Models` から `Enter`、または Main で `s` / `m` を押して開きます。

- モデル ID、表示名、コンテキスト長、Vision ON/OFF、Qwen4 loop 回数、お気に入り、Hugging Face URL を編集できます。
- コンテキスト長は全モデル共通で中央のテキスト入力ポップアップを使用します（Qwen4 は 4,096〜最大、その他は 256〜最大）。
- 量子化一覧は全モデルで選択可能で、未導入の量子化を選ぶとダウンロード確認が開きます。
- アクション: Hugging Face から量子化を再取得、選択中量子化のダウンロード、ローカルファイル削除（JSON は残す）、モデルを JSON から削除（ローカルファイルは残す）。
- `Esc`: 前の画面へ戻る。

#### 3 API

- OpenAI 互換 API の URL、稼働状態、ポートを表示します。
- `Enter` またはポート行クリックでポートを編集（`1..65535`）。変更は即時反映・保存されます。
- sidecar / 内部ポート、ロード中のモデル、`models.json` のパス、利用可能なエンドポイントを表示します。`PgUp` / `PgDn` またはホイールでスクロールできます。
- `r`: 更新。`Esc`: Main へ戻る。

#### マウス操作

- モデル一覧、Settings の項目、API ポート行、チューニングオプション、ロード時のチューニングメニュー、モーダルのボタンをクリックできます。
- モデルのダブルクリック: Main ではロード、Models では Settings を開きます。
- ホイール: モデル、設定項目、プロンプト、API 情報、チューニングメニューをスクロールします。
- Windows は Raw Console Input（`ReadConsoleInputW`）でクリック／ホイールを取得し、QuickEdit を無効化します。POSIX は SGR マウスレポートを使用します。

### ローカルチューニング

チューニングデータはプロジェクト直下のローカル `tuning.json` に保存されます（既定で Git 管理外）。`HIKARI_TUNING_JSON` で保存先を変更できます。書き込みは原子的更新で、`tuning.json.bak` を残し、本体が壊れている場合は `.bak` からの復旧を試みます。

モデル起動時のプロファイル解決順:

1. 明示的な名前付きチューニング（`tuning_name`）: 保存済みの target と設定をそのまま適用します。
2. 手動プロファイル: 自動プロファイルより優先します。別ハードウェアで作成された場合も警告付きで適用します。
3. 自動プロファイル: ハードウェア、モデル／エンジン成果物の指紋、コンテキストが完全一致する場合だけ適用します。
4. ポータブル基準値: コード内蔵の既定値。ローカルのチューニングデータがない PC でも起動できます。

TUI からチューニングを開始する手順:

1. Main で `n` を押し、名前を入力します（80 文字まで）。
2. レベル `light` / `medium` / `full`（既定 `medium`）を選びます。`1`/`2`/`3`、矢印キー、クリックで選択でき、`ctx・量子化も探索（速度優先）` は `v` / `t` / Space で切り替えます。
3. `Enter` で開始します。モデルがロード中の場合は、停止してよいか確認されます。
4. ヘッダーに進捗が表示され、実行中に `n` を押すと中止確認が開きます。完了結果は `named_tunings` に保存されます。
5. 名前付きチューニングがあるモデルをロードすると選択メニューが開きます。保存済みチューニングを選ぶか、**＋ 新規作成**（`a` / `+`）で新しい実行を開始できます。

探索レベルの上限:

| レベル | 候補上限（Qwen4 / 標準） | ファイナリスト |
|---|---:|---:|
| `light` | 4 / 4 | 2 |
| `medium` | 8 / 8 | 3 |
| `full` | 36 / 28 | 4 |

`ctx・量子化も探索` は現在の量子化・コンテキストに加えて候補を比較し、速度を優先します。そのため、より小さいコンテキストや別の量子化が選ばれることがあります。長いコンテキストを固定したい場合はオフのままにしてください。各候補は隔離された localhost ポートで起動し、失敗や OOM の候補はスキップされます。ファイナリストは新しい起動で再計測され、同一ハードウェア・成果物で既存の自動プロファイルより悪い結果では上書きされません。

CLI 版（`scripts/tune.py`）:

```powershell
# 対象一覧と解決済みプロファイルの表示
.\.venv\Scripts\python.exe scripts\tune.py list
.\.venv\Scripts\python.exe scripts\tune.py show --preset 1

# チューニング開始（ローカル実行、または稼働中の TUI sidecar 経由）
.\.venv\Scripts\python.exe scripts\tune.py start --preset 1 --mode light
.\.venv\Scripts\python.exe scripts\tune.py start --preset 1 --mode medium --search-variants --name "My Fast Tune"
.\.venv\Scripts\python.exe scripts\tune.py start --preset 1 --mode light --api http://127.0.0.1:8770 --yes

# 手動プロファイルの保存・削除、状態確認、前回結果
.\.venv\Scripts\python.exe scripts\tune.py manual --preset 1 --set cache_mib=4608 --set ubatch=2048
.\.venv\Scripts\python.exe scripts\tune.py reset --preset 1 --which manual
.\.venv\Scripts\python.exe scripts\tune.py status
.\.venv\Scripts\python.exe scripts\tune.py last
.\.venv\Scripts\python.exe scripts\tune.py cancel
```

`start` は `--mode light|medium|full`（`quick` は `medium` の互換別名）、`--search-variants`（別名 `--find-ctx-quant`）、`--name NAME`（完了結果を名前付きチューニングとして保存）を受け付けます。手動プロファイルは `--set key=value` または `--config FILE` で保存でき、`reset --which manual|auto|all` で削除できます。

### モデルロードと名前付きチューニング

ロード時に名前付きチューニングを選ぶと、その target（量子化・loop・Vision・コンテキスト）と設定が起動側へ明示的に渡されます。API からも同じ操作ができます。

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

`tuning_name` を指定した場合、保存済み target の量子化・loop・Vision・コンテキストがリクエストの値を上書きし、保存済み設定が明示適用されます。存在しない名前は `named tuning not found: <name>` を返します。`tuning_name` がない場合は通常の解決順（手動 → 一致する自動 → ポータブル基準値）を使います。TUI のロード時メニューは、現在の設定（量子化・loop・Vision・コンテキスト）と target が一致する互換な名前付きチューニングだけを表示します。

### OpenAI 互換 API

モデルをロードした状態で `http://127.0.0.1:8765/v1` に接続できます。未ロードでも `/v1/models` は `200` を返し、推論リクエストは `502`（`model_not_loaded`）を返します。

```powershell
# モデル一覧
Invoke-RestMethod http://127.0.0.1:8765/v1/models

# チャット補完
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

- TUI または `POST /api/settings/system_prompt` で設定したシステムプロンプトは、`/v1/chat/completions` の先頭に単一の `system` メッセージとして注入されます。設定プロンプトが空の場合は注入しません。
- `stream: true` は Server-Sent Events を使用します。
- `model` には `/v1/models` の ID、GGUF ファイル名、拡張子なしのファイル名を指定できます。省略するとロード中のモデルへ送られます。一致しないモデルは `502` を返します。
- OpenAI ポートは `-OpenAiPort`、`--openai-port`、`HIKARI_OPENAI_PORT`、または `3 API` 画面から変更できます。
- ゲートウェイは `127.0.0.1` のみにバインドされ、認証はありません。外部公開しないでください。
- 推論は 1 モデル・1 スロット（`--parallel 1`）で、同時リクエストは順番に処理されます。

### 管理・チューニング API（TUI sidecar、既定ポート 8770）

| Method | Path | 説明 |
|---|---|---|
| GET | `/api/profiles`, `/api/models` | 量子化・状態・設定を含むモデル一覧 |
| GET | `/api/models/json` | `models.json` の読み出し |
| POST | `/api/models/json/add` | `{"url": "https://huggingface.co/..."}` モデル追加 |
| POST | `/api/models/json/update` | ID、表示名、HF URL、お気に入り、Vision、量子化、コンテキストを更新 |
| POST | `/api/models/json/delete` | `{"id"}` JSON から削除 |
| POST | `/api/models/quantizations/refresh` | `{"id"}` Hugging Face から量子化を再取得 |
| POST | `/api/models/download` | `{"profile": "<model-id>", "quant": "<quant>"}` ダウンロード |
| POST | `/api/models/delete` | 量子化のローカルファイル削除 |
| GET | `/api/tuning` | 対象、名前付きチューニング、エントリ、ハードウェア、状態 |
| GET | `/api/tuning/status` | チューニングジョブの状態 |
| POST | `/api/tuning/start` | `{target \| key \| profile, mode, search_variants?, confirm_stop?, name?}` |
| POST | `/api/tuning/cancel` | 実行中のチューニングを中止 |
| POST | `/api/tuning/manual` | `{key \| target, config, metrics?}` 手動プロファイル保存 |
| POST | `/api/tuning/reset` | 手動・自動プロファイル削除（`which`、全 auto は `all: true`） |
| POST | `/api/server/start` | モデルをロード（`tuning_name` 対応） |
| POST | `/api/server/stop` | ロード中のモデルを取り外す |
| GET | `/api/status` | サーバー状態、リソース、DL 進捗、設定、チューニング状態 |
| GET | `/api/settings` | 現在の API/TUI 設定と既定システムプロンプト |

## 設定 / 環境変数 (Configuration)

### `models.json`

プロジェクト直下の `models.json` は、モデル定義、Hugging Face URL、量子化ファイルとサイズ、お気に入り、コンテキスト長、Vision フラグ、loop 設定、選択中の量子化を保持します。TUI や API からの変更はこのファイルへ保存されます。場所を変える場合は `HIKARI_MODELS_JSON` を指定してください。

`models` 配列に手動で追記する場合の最小例:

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

追加後に Settings 画面の「Hugging Faceから量子化を再取得」を実行すると、`quantizations` と `mmproj` の情報が補完されます。

同梱カタログの主なモデルは 5 系統です: Qwen3.5 4B、Ornith-1.5 9B、Qwen4 35B-A3B、Gemma 4 12B QAT、Gemma 4 26B-A4B QAT。Qwen4 の項目は研究用のネイティブ Looped-Qwen4 エンジン（`vendor/llama-qwen4-loop/llama-server.exe`、`vendor/looped-qwen4/looped-qwen4-loop.gguf`、共有 Engram、`mmproj`）を必要とし、これらはこの配布物に含まれていません。まずは通常の `llama-server` で動く Qwen3.5 4B、Ornith-1.5 9B、Gemma 4 から試してください。

### 削除の違い

| 操作 | ローカルファイル | `models.json` |
|---|---|---|
| ローカル削除（`d` / Settings の削除） | 削除（共有 Engram / `mmproj` は残す） | **残る** |
| JSON から削除（`x` / Settings の削除） | **残る**（local-only として一覧に残る） | 削除 |

### `tuning.json`

ローカルのチューニング状態はプロジェクト直下の `tuning.json` に保存され、Git 管理外です。`profiles`（`manual` / `auto`）と `named_tunings` を持ちます。場所は `HIKARI_TUNING_JSON` で変更できます。名前付きチューニングには名前、モデル ID、target、設定、指標、モード、ジョブ ID、作成時刻、ハードウェア指紋が保存されます。同じモデル ID と名前を保存すると上書きされます。名前付きチューニングはデータとして持ち運べますが、設定が別の PC に適するとは限りません。

### 環境変数

| 環境変数名 | 必須 | 既定値 | 説明 |
|---|---|---|---|
| `HIKARI_ROOT` | 任意 | プロジェクトルート | モデル・ログ・相対パスの基準ルートを変更 |
| `HIKARI_MODELS_JSON` | 任意 | `<root>/models.json` | モデルカタログのパス |
| `HIKARI_TUNING_JSON` | 任意 | `<root>/tuning.json` | ローカルチューニングデータのパス |
| `HIKARI_LLAMA_SERVER` | 任意 | `vendor/llama-b13435/llama-server.exe` | `llama-server.exe` のパス |
| `HIKARI_GUI_PORT` | 任意 | `8770` | TUI sidecar のポート |
| `HIKARI_OPENAI_PORT` | 任意 | `8765` | OpenAI 互換ゲートウェイのポート（クライアントの既定接続先にも使用） |
| `HIKARI_LLAMA_PORT` | 任意 | `8766` | 内部 `llama-server` のポート |
| `HF_TOKEN` | 任意 | - | gated モデル用の Hugging Face トークン |

## ディレクトリ構成 (Directory Structure)

```text
HIKARI-K/
├─ README.md                  英語版 README
├─ README_JP.md               このファイル（日本語版 README）
├─ LICENSE                    MIT License
├─ THIRD_PARTY_NOTICES.md     依存ライブラリ・モデルのライセンス一覧
├─ models.json                モデル定義・HF URL・量子化・お気に入り等
├─ requirements.txt           実行に必要な依存
├─ pyproject.toml             プロジェクト情報・pytest 設定
├─ docs/
│  ├─ 39_QWEN4_SINGLE_GPU_8GB_VRAM.md  単一GPU 8GB VRAM 検証（64k / 128k）
│  └─ v1/                     最新 v1 再計測の表（2026-12-31）
├─ results/
│  ├─ single_gpu_8gb_20261231/ 単一GPU検証の集計と生 JSON 46 件
│  └─ v1_20261231/            v1 再計測の生 JSON
├─ scripts/
│  ├─ bootstrap.ps1           セットアップ（venv + llama.cpp 取得）
│  ├─ tui.ps1                 TUI 起動
│  └─ tune.py                 ローカルチューニング CLI
├─ src/hikari/
│  ├─ tui.py                  TUI 本体（ポップアップ・マウス／キーボード入力）
│  ├─ gui.py                  API sidecar / OpenAI 互換ゲートウェイ / サーバー管理
│  ├─ launch.py               ポータブル基準値と起動引数の組み立て
│  ├─ tuning.py               チューニング保存・ハードウェア／成果物指紋・解決
│  ├─ tuner.py                隔離候補実行と自動チューニングジョブ
│  ├─ qwen4_tuning.py         Qwen4 共通ウォームアッププロンプト
│  ├─ model_registry.py       models.json 読み書き・HF 量子化検出・CRUD
│  ├─ model_store.py          ダウンロード・ローカル削除
│  ├─ profiles.py             models.json から実行プロファイルを生成
│  ├─ config.py / client.py / agent.py / sandbox.py
│  └─ __init__.py
├─ test-results/              以前のマトリクステスト成果物
├─ tests/                     pytest（モデル・llama.cpp 不要）
└─ tests/fixtures/            移植可能なテストフィクスチャ
```

実行時に生成され、配布物には含まれないもの: `models/`（GGUF）、`vendor/`（`llama.cpp` 等）、`.venv/`、`logs/`、`tuning.json`。

## 開発・テスト (Development & Testing)

```powershell
# テスト依存をインストール（実行依存は requirements.txt）
.\.venv\Scripts\python.exe -m pip install pytest

# 全テストを実行
.\.venv\Scripts\python.exe -m pytest -q
```

テスト環境での現在の結果: **124 passed**。TUI、モデルレジストリ／ストア、API ゲートウェイ、Qwen4 設定、チューニング保存・解決、自動チューナー、チューニング HTTP API、CLI、ロード時の名前付きチューニング選択をテストします。実際のモデル重みや `llama.cpp` は不要で、ファイル存在確認にはテストフィクスチャが作成・削除する空のプレースホルダーを使い、チューニング状態は一時ファイルに隔離されます。

検証条件:

- `pytest -q`: 124 passed
- Python: 3.12（プロジェクト要件は 3.10 以上）
- 実行環境: Windows 10 Pro 22H2、`llama.cpp` b13435 CUDA 12.4
- コード・テスト検証に Web 検索は使用していません。

## ロードマップ (Roadmap)

- [x] TUI のモデル管理、ロード、リソース監視、システムプロンプト編集
- [x] ストリーミング対応の OpenAI 互換 API ゲートウェイ
- [x] ローカルチューニング保存、手動／自動解決、隔離された自動チューニングジョブ
- [x] モデルロード時の名前付きチューニング選択と `n` による新規作成フロー
- [x] Qwen4 の Vision／loop 設定と省メモリチューニング対応
- [x] v1 再計測の表と生 JSON 結果
- [ ] より多くのハードウェア構成での自動チューニングの通し検証
- [ ] カスタムモデルカタログ向けの公開ドキュメント・例の拡充
- [ ] パッケージングとセットアップ自動化のさらなる改善

既知の制限: Qwen4 の Looped エンジンは別配布で同梱されていません。プロンプトベンチマークは短〜中程度で、長文を満杯にした stress test ではありません。システムRAM使用量と速度はハードウェア、キャッシュ、バックグラウンドアプリで変動します。

## コントリビュート (Contributing)

バグ報告、機能提案、プルリクエストを歓迎します。

1. このリポジトリを Fork します。
2. 作業用ブランチを作成します（`git checkout -b feature/amazing-feature`）。
3. 変更をコミットします（`git commit -m 'Add some amazing feature'`）。
4. ブランチを Push します（`git push origin feature/amazing-feature`）。
5. Pull Request を作成します。

再現手順、ハードウェア／ソフトウェア情報、TUI・API・チューニング・モデルカタログのどこに影響する変更かを記載してください。未解決の課題や機能リクエストは [Issues](https://github.com/nepiiru-brand/HIKARI-K/issues) を確認してください。

## ライセンス (License)

このプロジェクトは **MIT License** の下で公開されています。

- **ライセンス全文（リポジトリ内）**: [LICENSE](./LICENSE)
- **GitHub 上の LICENSE ファイル**: `https://github.com/nepiiru-brand/HIKARI-K/blob/main/LICENSE`
- **MIT License について（Open Source Initiative）**: <https://opensource.org/licenses/MIT>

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

サードパーティの依存ライブラリとモデルの重みには、それぞれのライセンスが適用されます。[THIRD_PARTY_NOTICES.md](./THIRD_PARTY_NOTICES.md) と、ダウンロードする各モデルの Hugging Face モデルカードを確認してください。

## 作者 / 連絡先 (Author & Contact)

- **作者**: Nepiiru
- **GitHub**: [@nepiiru-brand](https://github.com/nepiiru-brand)
- **リポジトリ**: [nepiiru-brand/HIKARI-K](https://github.com/nepiiru-brand/HIKARI-K)
- **Issues**: [GitHub Issues](https://github.com/nepiiru-brand/HIKARI-K/issues)

[English version](README.md)
