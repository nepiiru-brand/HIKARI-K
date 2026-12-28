[English](README.md) | **日本語**

# HIKARI-K — ローカル LLM TUI / OpenAI互換API

**Created by Nepiiru**

HIKARI-K は、ローカルの llama.cpp モデルを **ターミナル（TUI）** から管理・ロードし、
RAM/VRAM 使用量の確認、システムプロンプト管理、OpenAI 互換 API の提供を行える
ローカル完結型の AI コンソールです。

- **TUI**: モデル管理、ロード/取り外し、リソース監視、システムプロンプト、API設定
- **モデル管理**: プロジェクト直下の **`models.json`** が唯一の情報源（Pythonにモデル定義をハードコードしない）
- **OpenAI互換API**: `http://127.0.0.1:8765/v1`（`/v1/models`, `/v1/chat/completions` など）
- **マウス操作**: クリック、ホイールスクロール、ダブルクリック、ポップアップ内ボタンに対応

この配布物には **TUI とそのコア（モデル管理・OpenAI互換APIサイドカー）のみ** を収録しています。
ベンチマーク・評価用スクリプトや個別のサーバー起動スクリプトは含みません。

> この配布物には **モデルの重み（GGUF）と llama.cpp の実行ファイルは含まれていません**。
> セットアップスクリプトまたは手動で用意し、モデルは TUI からダウンロードしてください。

---

## 1. 必要環境

| 項目 | 要件 |
|---|---|
| OS | Windows 10/11 x64（主対象）。Linux/macOS でも Python + llama-server があればTUIは動作 |
| Python | 3.10 以上（3.12 推奨） |
| GPU | NVIDIA GPU（CUDA 12.4 ビルドの llama.cpp を想定）。8GB VRAM 以上推奨 |
| ネットワーク | モデルのダウンロード時に Hugging Face へ接続できること |
| ディスク | モデルサイズに応じて空き容量が必要（例: Qwen3.5-4B Q4_K_M 約2.7GB） |

gated モデルをダウンロードする場合は環境変数 `HF_TOKEN` を設定してください。

---

## 2. セットアップ（Windows）

### 2.1 自動セットアップ

```powershell
cd HIKARI-K
powershell -ExecutionPolicy Bypass -File scripts\bootstrap.ps1
```

`scripts/bootstrap.ps1` は以下を行います。

1. `.venv` を作成（`uv` があれば利用、なければ `py -3.12` / `py -3` / `python`）
2. 実行に必要な依存（`requirements.txt`）をインストール
3. llama.cpp **b13435** の Windows CUDA 12.4 ビルドを `vendor\llama-b13435\` にダウンロード

セットアップ前に `scripts\tui.ps1` を実行した場合（`.venv` または
`llama-server.exe` が無い場合）は、自動的に `scripts\bootstrap.ps1` を
実行してから起動します。

### 2.2 手動セットアップ

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

llama.cpp の Windows CUDA 12.4 ビルドを展開して
`vendor\llama-b13435\llama-server.exe` に配置するか、環境変数で指定します。

```powershell
$env:HIKARI_LLAMA_SERVER = "C:\path\to\llama-server.exe"
```

---

## 3. 起動

```powershell
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1
```

ポートを変更する場合:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\tui.ps1 -Port 8780 -LlamaPort 8767 -OpenAiPort 8775
```

| ポート | 既定値 | 用途 |
|---|---:|---|
| OpenAI互換ゲートウェイ | 8765 | 外部クライアントが接続する API (`/v1/*`) |
| 内部 llama-server | 8766 | TUIが起動・停止する推論サーバー |
| TUI制御API (sidecar) | 8770 | TUIが使うローカルAPI |

TUIはサイドカーを自動起動し、終了時に管理サーバーとサイドカーをプロセスツリーごと停止します。
ターミナルを強制終了した場合も、サイドカーの親プロセス監視により残留プロセスを防ぎます。

---

## 4. 最初のモデルをダウンロードして動かす

この配布物にはモデルファイルが入っていないため、初回は **Models画面** からダウンロードします。

1. TUIを起動する
2. `2` キーで **Models** 画面を開く（`models.json` のモデル一覧が表示される）
3. `↑` / `↓` でモデルを選ぶ（例: `Qwen3.5 4B`）
4. `Enter` で **Settings** 画面を開く
5. 量子化の行（例: `Q4_K_M [未導入 2.74GB]`）を選んで `Enter`
   - ダウンロード確認ポップアップで `y` / `Enter`
   - 進捗はヘッダーの `DL xx%` と Settings 画面に表示されます
6. ダウンロード完了後、`Esc` で戻り、`1` で Main 画面へ
7. モデルを選んで `Enter` でロード（`u` で取り外し）

Main画面で未導入の量子化のまま `Enter` を押した場合も、ダウンロード確認が出ます。

### 対応モデル・量子化の選び方

- Settings画面には、そのモデルの量子化一覧が「`[ローカル]` / `[未導入 X GB]`」で表示されます。
- 任意の量子化を選んで保存・ダウンロードできます。
- `Hugging Faceから量子化を再取得` を実行すると、リポジトリ内の `.gguf` ファイルを
  自動検出して量子化候補を追加します。

---

## 5. TUIの画面と操作

ヘッダーのタブで3つの常設画面を切り替えます。設定は Settings 画面と
中央に重なるポップアップウィンドウ（テキスト入力・確認）に分けています。

### 1 Main

- モデル一覧、選択中モデルの構成、RAM/VRAM/RSS、システムプロンプト
- `↑↓`: モデル選択 / `Enter`: ロード / `u`: 取り外し
- `t`: 量子化切替 / `v`: 画像ON/OFF（対応モデルのみ）/ `o`: Qwen4 loop切替
- `c` またはコンテキスト行クリック: **コンテキスト長の入力ポップアップ**
- `s` / `m`: 選択中モデルの Settings 画面
- `p`: システムプロンプト編集（`Ctrl+S` 保存 / `Esc` キャンセル）
- `2` / `Tab`: Models画面 / `3`: API画面 / `f`: お気に入り / `r`: 更新 / `q`: 終了
- `PgUp` / `PgDn` / `Home` / `End`: 長いシステムプロンプトのスクロール

### 2 Models（モデル管理）

- ローカルDL済み・お気に入り・`models.json` にあるモデル、およびJSON外のローカルGGUFを表示
- `↑↓` / クリック: 選択、`Enter` / ダブルクリック: Settings画面
- `a`: **Hugging Face URLからモデル追加**
  - 例: `https://huggingface.co/unsloth/Qwen3.5-4B-GGUF`
  - リポジトリ内の `.gguf` 量子化と `mmproj` を自動検出して `models.json` に追加
  - オフライン等で検出に失敗してもURLエントリは保存され、後で「量子化を再取得」可能
- `f`: お気に入り切替
- `d`: **ローカルファイル削除**（選択中の量子化。分割GGUFは全シャード削除。**JSONの定義は残す**）
- `x`: **JSONからモデル削除**（**ローカルファイルは残す**。残ったファイルは local-only として表示）
- `r`: 再取得 / `Esc`: Mainへ戻る

### Settings（モデル設定画面）

`2 Models` から `Enter`、または Main で `s` / `m`。

- **モデルID**: テキスト編集（JSONへ保存。変更するとモデルIDが更新されます）
- **表示名**: テキスト編集
- **コンテキスト長**: 全モデル共通で **中央ポップアップのテキスト入力**
  - Qwen4: 4,096〜最大 / その他: 256〜最大
- **画像入力**: 対応モデルは `● ON / ○ OFF` のラジオボタン（非対応は「非対応」）
- **loop回数**: Qwen4のみ切替可能
- **お気に入り**: `● ON / ○ OFF`
- **HF URL**: テキスト編集（量子化の再取得に使用）
- **量子化一覧**: 全モデルで選択可能。未導入を選ぶとダウンロード確認
- **アクション**:
  - Hugging Faceから量子化を再取得
  - 選択中の量子化をダウンロード
  - 選択中の量子化のローカルファイル削除（JSONは残す）
  - このモデルをJSONから削除（ローカルファイルは残す）
- `Esc`: 前の画面へ戻る

### 3 API

- OpenAI互換APIのURL・稼働状態・ポートを表示
- `Enter` / クリックでポートをテキスト編集（`1..65535`、即時反映・保存）
- サイドカーAPI・内部llamaポート、ロード中モデル、`models.json` のパス、
  利用可能なエンドポイント一覧を表示（`PgUp/PgDn`・ホイールでスクロール）
- `r`: 再取得 / `Esc`: Mainへ戻る

### マウス操作

- モデル一覧・Settings項目・APIポート行・モーダルのボタン: クリックで操作
- モデルダブルクリック: Mainではロード、ModelsではSettingsを開く
- ホイール: モデル選択、設定項目移動、プロンプト/API一覧のスクロール
- Windowsは Raw Console Input（`ReadConsoleInputW`）でクリック/ホイールを取得し、
  QuickEditを無効化して動作します。POSIXではSGRマウスレポートを使用します。

---

## 6. models.json（モデル定義・ダウンロード元）

`models.json` はプロジェクト直下にあり、モデル一覧・Hugging Face URL・量子化ファイル・
保存先サイズ・お気に入り・コンテキスト長・画像ON/OFF・選択量子化を保持します。
TUI/APIからの変更はすべてこのファイルへ保存されます。

- 場所の変更: 環境変数 `HIKARI_MODELS_JSON`
- モデル追加: TUIの `2 Models` → `a`（推奨）
- 手動で追記する場合の最小例（`models` 配列内）:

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

追加後に Settings画面の「Hugging Faceから量子化を再取得」を実行すると、
量子化ファイルと `mmproj` が検出されて `quantizations` が補完されます。

### 削除の違い

| 操作 | ローカルファイル | `models.json` |
|---|---|---|
| ローカル削除（`d` / Settingsの削除） | 削除（共有Engram/mmprojは残す） | **残る** |
| JSONから削除（`x`） | **残る**（local-onlyとして一覧に残る） | 削除 |

### 注記: Qwen4のLoopedエンジン

`models.json` には Qwen4 35B-A3B のエントリも含まれていますが、その量子化は
研究用のネイティブLooped-Qwen4エンジン（`vendor/llama-qwen4-loop/llama-server.exe`、
`vendor/looped-qwen4/looped-qwen4-loop.gguf`、共有Engram等）を必要とします。
これらはこの配布物には含まれていません。通常の llama-server で動くモデル
（`models.json` に登録されている Qwen3.5 4B、Ornith-1.5 9B、Gemma 4など）から始めてください。

---

## 7. OpenAI互換API

モデルをロードした状態で、`http://127.0.0.1:8765/v1` に接続できます。
未ロード時も `/v1/models` は200を返し、推論リクエストは 502 (`model_not_loaded`) を返します。

```powershell
# モデル一覧
Invoke-RestMethod http://127.0.0.1:8765/v1/models

# チャット補完（model には /v1/models の id を指定。省略も可）
$body = @{
  model = "qwen3.5-4b"
  messages = @(@{ role = "user"; content = "Hello!" })
} | ConvertTo-Json -Depth 5
Invoke-RestMethod -Uri http://127.0.0.1:8765/v1/chat/completions `
  -Method Post -ContentType "application/json" -Body $body
```

Python例:

```python
import requests
r = requests.post(
    "http://127.0.0.1:8765/v1/chat/completions",
    json={"model": "qwen3.5-4b", "messages": [{"role": "user", "content": "Hello!"}]},
    timeout=300,
)
print(r.json()["choices"][0]["message"]["content"])
```

- `/v1/chat/completions` にはTUI/APIで設定したシステムプロンプトが
  先頭の単一systemメッセージとして自動注入されます。
- `stream: true` のSSEストリーミングにも対応しています。
- ポートは起動引数 `-OpenAiPort` / `--openai-port`、環境変数 `HIKARI_OPENAI_PORT`、
  またはTUIの `3 API` 画面から変更できます。

### モデル管理API（TUI sidecar: 既定 8770）

| Method | Path | 説明 |
|---|---|---|
| GET | `/api/profiles` / `/api/models` | モデル一覧（量子化・状態・設定） |
| GET | `/api/models/json` | `models.json` の内容 |
| POST | `/api/models/json/add` | `{"url": "https://huggingface.co/..."}` モデル追加 |
| POST | `/api/models/json/update` | `{"id", "new_id"?, "name"?, "hf_url"?, "favorite"?, "vision_enabled"?, "quant"?, "ctx"?}` |
| POST | `/api/models/json/delete` | `{"id"}` JSONから削除 |
| POST | `/api/models/quantizations/refresh` | `{"id"}` Hugging Faceから量子化再取得 |
| POST | `/api/models/download` | `{"profile": "<model-id>", "quant": "<quant>"}` |
| POST | `/api/models/delete` | `{"profile": "<model-id>", "quant": "<quant>"}` ローカル削除 |
| POST | `/api/server/start` | `{"profile": "<model-id>", "ctx": 32768, "quant": "...", "vision": false}` |
| POST | `/api/server/stop` | ロード中モデルを取り外す |
| GET | `/api/status` | サーバー状態・リソース・DL進捗・設定 |

---

## 8. ディレクトリ構成

```
HIKARI-K/
├─ README.md                 ← English README
├─ README_JP.md              ← このファイル（日本語）
├─ LICENSE                   ← MIT License (Created by Nepiiru)
├─ THIRD_PARTY_NOTICES.md    ← 依存ライブラリ・モデルのライセンス一覧
├─ models.json               ← モデル定義・HF URL・量子化・お気に入り等
├─ requirements.txt          ← 実行に必要な依存
├─ pyproject.toml
├─ src/hikari/
│   ├─ tui.py                ← TUI本体
│   ├─ gui.py                ← API sidecar / OpenAI互換ゲートウェイ
│   ├─ model_registry.py     ← models.json 読み書き・HF量子化検出・CRUD
│   ├─ model_store.py        ← ダウンロード・ローカル削除
│   ├─ profiles.py           ← models.json から実行プロファイル生成
│   ├─ config.py / client.py / agent.py / sandbox.py ← コア・API用
│   └─ __init__.py
├─ scripts/
│   ├─ bootstrap.ps1         ← セットアップ（Python venv + llama.cpp取得）
│   └─ tui.ps1               ← TUI起動
└─ tests/                    ← TUI・コアのpytest（モデル不要）
```

実行時に生成されるもの（配布物には含まれません）:
`models/`（GGUF）、`vendor/`（llama.cpp等）、`.venv/`、`logs/`。

---

## 9. テスト

```powershell
.\.venv\Scripts\python.exe -m pip install pytest
.\.venv\Scripts\python.exe -m pytest -q
```

TUI・モデル管理・API sidecar のコアテストを収録しています。
モデルファイルなしで実行できます（ダウンロードはモック）。

### 性能ハイライト（最高評価のみ）

| モデル | 最高構成 | 最高 decode 速度 |
|---|---|---:|
| Qwen4 35B-A3B | IQ2_XXS・loop 1・Vision ON, 65,536 ctx | **画像 54.3 tok/s** / **テキスト 41.2 tok/s** |
| Qwen4 35B-A3B | IQ2_XXS・loop 1・Vision ON, 131,072 ctx | **画像 46.6 tok/s** / **テキスト 30.6 tok/s** |
| Qwen4 35B-A3B | IQ2_XXS・loop 1・Text, 8,192 ctx | **52.9 tok/s** |
| Qwen3.5 4B | Q4_K_M, 65,536 ctx | **114.6 tok/s** |
| Ornith-1.5 9B | Q4_K_M, 65,536 ctx | **72.5 tok/s** |
| Gemma 4 12B QAT | Q4_0, 8,192 ctx | **21.2 tok/s** |
| Gemma 4 26B-A4B QAT | Q4_0, 8,192 ctx | **32.8 tok/s** |

テスト環境（RTX 2080 SUPER 8GB、i3-12100F、RAM 16.9GB）でのウォームアップ後の最高実行値（1トークンあたりの **decode** 速度）。画像エンコード/prefillは含みません。Visionテストでは画像プロンプトがテキストの後に実行される（キャッシュが温まった状態）うえ、画像エンコードに1枚あたり約8〜37秒かかるため、画像ありの方が総時間は長くなります（例: 131,072 ctx で 5プロンプト合計 62.97秒、テキストのみ3プロンプトは 14.02秒）。
全構成と生JSON: [TEST_RESULTS_JP.md](TEST_RESULTS_JP.md)（[English](TEST_RESULTS.md)）— 基本29構成＋Qwen4 IQ2_XXS loop 1 再計測。

---

## 10. トラブルシューティング

- **`HIKARI-K sidecar を起動できません`**: `logs/tui_sidecar.err.log` を確認。
  ポート 8770 / 8765 が他プロセスに使われていないか確認してください。
- **`llama-server.exe` が見つからない / 起動失敗**: `vendor/llama-b13435/llama-server.exe`
  を配置するか `HIKARI_LLAMA_SERVER` を設定してください。
  失敗時はTUIのフッターにログ末尾の原因が表示されます。
- **`端末サイズが小さすぎます`**: 端末を最小 `76x22`（推奨 `80x24` 以上）に広げてください。
  リサイズすると自動で再描画されます。
- **モデルが `missing` のまま**: Models画面 → Settingsで量子化を選択しダウンロードするか、
  「Hugging Faceから量子化を再取得」を実行してください。
- **一部モデルが動かない**: 8GB VRAMを超えるモデルはロードできません。
  まず `Qwen3.5 4B`（Q4_K_M, 約2.7GB）を試してください。
- **APIの `model` 名**: TUIの Settings でモデルIDを変更した場合、
  `/v1/models` に表示される現在のIDを指定してください。

---

## 11. ライセンス・注意

- コード: **MIT License** — Created by Nepiiru / Copyright (c) 2026 Nepiiru（`LICENSE`）
- 主な依存ライブラリ（詳細は `THIRD_PARTY_NOTICES.md`）:
  - `requests` — Apache-2.0
  - `rich` — MIT
  - `psutil` — BSD-3-Clause
  - `huggingface_hub` — Apache-2.0
  - `pytest`（テスト用） — MIT
  - Python — PSF-2.0
  - llama.cpp（別途取得） — MIT
- 各モデルの重み・ライセンスはモデルごとに異なります（Qwen3.5-4B: Apache-2.0、
  Ornith 1.5 9B: MIT など）。Hugging Faceの各配布元ページで確認してください。
- 本配布物はローカル利用を想定しています。APIは `127.0.0.1` のみにバインドされ、認証はありません。
  外部公開しないでください。
- 推論は1モデル・1スロット（`--parallel 1`）で動作し、同時リクエストは順番に処理されます。

---

## 12. 本プロジェクトの作成

- 本プロジェクトは、以下の環境で作成されました
  | 種類 | 機材 | 備考 |
  |:-:|:-:|:-:|
  | CPU | Intel(R) Core(TM) i3-12100F | - |
  | MEMORY | Crucial 8GB DDR4-2400MT | - |
  | SATA | SSD, HDD | 2.3TB |
  | USB | USB Memory | 466GB |
  | GPU 0 | NVIDIA GeForce RTX 2080 SUPER | 8GB |
  | GPU 1 | NVIDIA GeForce GTX 1650 | 4GB |
  | POWER | CORSAIR RM750 | 750W |
  | OS | Windows 10 Pro | 22H2 |

- 本プロジェクトのテストでは、以下の状況で行われました
  - `GPU 1` にモニターを接続
  - 他のアプリを閉じている

[English version](README.md)
