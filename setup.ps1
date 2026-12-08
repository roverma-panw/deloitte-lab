<#
 Build (or rebuild) every workspace for Use Cases 1-5. Safe to re-run: it deletes the workspaces and creates them again.
 Usage:  powershell -ExecutionPolicy Bypass -File .\setup.ps1
 Workspaces go to <folder next to this repo>\deloitte-lab-workspaces (override: $env:LAB_WORKSPACES).
#>
$ErrorActionPreference = "Stop"
$env:PYTHONUTF8 = "1"
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$WS = if ($env:LAB_WORKSPACES) { $env:LAB_WORKSPACES } else { Join-Path (Split-Path -Parent $Here) "deloitte-lab-workspaces" }

# Find Python 3: the "py" launcher first, then python, then python3
$PyExe = $null; $PyPre = @()
foreach ($cand in @(@("py", "-3"), @("python"), @("python3"))) {
    if (Get-Command $cand[0] -ErrorAction SilentlyContinue) {
        $pre = @($cand | Select-Object -Skip 1)
        $ErrorActionPreference = "Continue"
        & $cand[0] @pre -c "import sys; sys.exit(0 if sys.version_info[0] == 3 else 1)" 2>&1 | Out-Null
        $ErrorActionPreference = "Stop"
        if ($LASTEXITCODE -eq 0) { $PyExe = $cand[0]; $PyPre = $pre; break }
    }
}
if (-not $PyExe) { throw "Python 3 not found. Install it (winget install Python.Python.3.12) and re-run." }

# Pillow is needed for the two screenshots; install it into a local .venv when missing
$ErrorActionPreference = "Continue"
& $PyExe @PyPre -c "import PIL" 2>&1 | Out-Null
$HavePil = ($LASTEXITCODE -eq 0)
$ErrorActionPreference = "Stop"
if (-not $HavePil) {
    Write-Host "Installing Pillow into $Here\.venv ..."
    $ErrorActionPreference = "Continue"
    & $PyExe @PyPre -m venv "$Here\.venv"
    if ($LASTEXITCODE -ne 0) { throw "could not create the venv" }
    & "$Here\.venv\Scripts\python.exe" -m pip install --quiet --disable-pip-version-check pillow
    if ($LASTEXITCODE -ne 0) { throw "pip install pillow failed" }
    $ErrorActionPreference = "Stop"
    $PyExe = "$Here\.venv\Scripts\python.exe"; $PyPre = @()
}

Write-Host "Workspaces: $WS"
if (Test-Path $WS) { Remove-Item -Recurse -Force $WS }
$ErrorActionPreference = "Continue"
& $PyExe @PyPre "$Here\generate_lab.py" $WS
if ($LASTEXITCODE -ne 0) { throw "generate_lab.py failed" }
& $PyExe @PyPre "$Here\verify.py" $WS
if ($LASTEXITCODE -ne 0) { throw "verify.py reported problems" }
$ErrorActionPreference = "Stop"
Write-Host "`nLab ready. Open each coding agent in its folder:"
Get-ChildItem $WS -Directory | ForEach-Object { Write-Host "  $($_.FullName)" }
