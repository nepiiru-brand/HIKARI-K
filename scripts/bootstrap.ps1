# HIKARI-K distribution bootstrap (Windows)
# Usage:
#   powershell -ExecutionPolicy Bypass -File scripts\bootstrap.ps1
param(
    [string]$LlamaTag = "b13435"
)
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

New-Item -ItemType Directory -Force -Path vendor, models, logs | Out-Null

$py = Join-Path $Root ".venv\Scripts\python.exe"
if (-not (Test-Path $py)) {
    $uv = Get-Command uv -ErrorAction SilentlyContinue
    if ($uv) {
        uv venv --python 3.12 .venv
    } else {
        $pyLauncher = Get-Command py -ErrorAction SilentlyContinue
        if ($pyLauncher) {
            py -3.12 -m venv .venv
        } else {
            python -m venv .venv
        }
    }
}
if (-not (Test-Path $py)) { throw "Python venv creation failed: $py" }

& $py -m pip install --upgrade pip
& $py -m pip install -r requirements.txt

$server = "vendor\llama-b13435\llama-server.exe"
if (-not (Test-Path $server)) {
    $base = "https://github.com/ggml-org/llama.cpp/releases/download/$LlamaTag"
    $zip = Join-Path $env:TEMP "hikari-llama-$LlamaTag.zip"
    $cudart = Join-Path $env:TEMP "hikari-cudart-$LlamaTag.zip"
    New-Item -ItemType Directory -Force -Path "vendor\llama-b13435" | Out-Null
    Write-Host "Downloading llama.cpp $LlamaTag (Windows CUDA 12.4) ..."
    curl.exe -L --fail -o $zip "$base/llama-$LlamaTag-bin-win-cuda-12.4-x64.zip"
    curl.exe -L --fail -o $cudart "$base/cudart-llama-bin-win-cuda-12.4-x64.zip"
    Expand-Archive -Path $zip -DestinationPath "vendor\llama-b13435" -Force
    Expand-Archive -Path $cudart -DestinationPath "vendor\llama-b13435" -Force
    Remove-Item $zip, $cudart -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "Bootstrap complete."
Write-Host "Start TUI: powershell -ExecutionPolicy Bypass -File scripts\tui.ps1"
Write-Host "Then open [2 Models] to download a quantization from models.json,"
Write-Host "or press 'a' to add a model from a Hugging Face URL."
