# HIKARI-K distribution bootstrap (Windows)
# Usage:
#   powershell -ExecutionPolicy Bypass -File scripts\bootstrap.ps1
param(
    [string]$LlamaTag = "b13435"
)
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

# Native tools (uv, curl, python) write progress/errors to stderr. In Windows
# PowerShell 5.1, stderr from a native command becomes a terminating
# NativeCommandError when $ErrorActionPreference is Stop and output is
# redirected. Run native tools with stderr merged under Continue, then check
# the exit code explicitly.
function Invoke-Native {
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [string[]]$Arguments = @()
    )
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        & $FilePath @Arguments 2>&1 | ForEach-Object {
            if ($_ -is [System.Management.Automation.ErrorRecord]) {
                Write-Host ($_.Exception.Message)
            } else {
                Write-Host "$_"
            }
        }
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prev
    }
    return $code
}

New-Item -ItemType Directory -Force -Path vendor, models, logs | Out-Null

$py = Join-Path $Root ".venv\Scripts\python.exe"
if (-not (Test-Path $py)) {
    if (Test-Path ".venv") {
        # Remove an incomplete/stale venv left by an interrupted setup.
        Remove-Item -Recurse -Force ".venv"
    }
    Write-Host "Creating Python virtual environment (.venv) ..."
    $uv = Get-Command uv -ErrorAction SilentlyContinue
    if ($uv) {
        $null = Invoke-Native $uv.Source @("venv", "--python", "3.12", ".venv")
    }
    if (-not (Test-Path $py)) {
        if (Get-Command py -ErrorAction SilentlyContinue) {
            $null = Invoke-Native "py" @("-3.12", "-m", "venv", ".venv")
        }
    }
    if (-not (Test-Path $py)) {
        if (Get-Command py -ErrorAction SilentlyContinue) {
            $null = Invoke-Native "py" @("-3", "-m", "venv", ".venv")
        }
    }
    if (-not (Test-Path $py)) {
        if (Test-Path ".venv") { Remove-Item -Recurse -Force ".venv" }
        $pythonCmd = Get-Command python -ErrorAction SilentlyContinue
        if ($pythonCmd) {
            $null = Invoke-Native $pythonCmd.Source @("-m", "venv", ".venv")
        }
    }
}
if (-not (Test-Path $py)) { throw "Python venv creation failed: $py (install Python 3.12+ and retry)" }

Write-Host "Installing Python dependencies ..."
$uv = Get-Command uv -ErrorAction SilentlyContinue
$depsOk = $false
if ($uv) {
    $rc = Invoke-Native $uv.Source @("pip", "install", "--python", $py, "-r", "requirements.txt")
    if ($rc -eq 0) { $depsOk = $true }
}
if (-not $depsOk) {
    $rc = Invoke-Native $py @("-c", "import importlib.util, sys; sys.exit(0 if importlib.util.find_spec('pip') else 1)")
    if ($rc -ne 0) {
        $null = Invoke-Native $py @("-m", "ensurepip", "--upgrade")
    }
    $rc = Invoke-Native $py @("-m", "pip", "install", "-r", "requirements.txt")
    if ($rc -ne 0) { throw "Failed to install Python dependencies from requirements.txt" }
}

$serverDir = Join-Path $Root "vendor\llama-b13435"
$server = Join-Path $serverDir "llama-server.exe"
if (-not (Test-Path $server)) {
    $base = "https://github.com/ggml-org/llama.cpp/releases/download/$LlamaTag"
    $zip = Join-Path $env:TEMP "hikari-llama-$LlamaTag.zip"
    $cudart = Join-Path $env:TEMP "hikari-cudart-$LlamaTag.zip"
    New-Item -ItemType Directory -Force -Path $serverDir | Out-Null
    Write-Host "Downloading llama.cpp $LlamaTag (Windows CUDA 12.4) ..."
    $rc = Invoke-Native "curl.exe" @("-L", "--fail", "--retry", "3", "-o", $zip, "$base/llama-$LlamaTag-bin-win-cuda-12.4-x64.zip")
    if ($rc -ne 0) { throw "Failed to download llama.cpp $LlamaTag" }
    $rc = Invoke-Native "curl.exe" @("-L", "--fail", "--retry", "3", "-o", $cudart, "$base/cudart-llama-bin-win-cuda-12.4-x64.zip")
    if ($rc -ne 0) { throw "Failed to download llama.cpp CUDA runtime $LlamaTag" }
    Expand-Archive -Path $zip -DestinationPath $serverDir -Force
    Expand-Archive -Path $cudart -DestinationPath $serverDir -Force
    Remove-Item $zip, $cudart -Force -ErrorAction SilentlyContinue
}
if (-not (Test-Path $server)) { throw "llama-server.exe not found after setup: $server" }

Write-Host ""
Write-Host "Bootstrap complete."
Write-Host "Start TUI: powershell -ExecutionPolicy Bypass -File scripts\tui.ps1"
Write-Host "Then open [2 Models] to download a quantization from models.json,"
Write-Host "or press 'a' to add a model from a Hugging Face URL."
