<#
 Reset the lab to its original content. The workspaces are committed in this repo, so reset = restore the committed
 files and delete everything the agent added (new files, .git / agent folders). Then verify.
 Run it after every use case, before running the use case again.
 Usage:  powershell -ExecutionPolicy Bypass -File .\reset.ps1
 If git is not usable, it falls back to rebuilding the workspaces with setup.ps1.
#>
$ErrorActionPreference = "Stop"
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Here
Write-Host "Close every coding agent that has a workspace open (an open folder can block the delete)."
$ErrorActionPreference = "Continue"
$tracked = $null
if (Get-Command git -ErrorAction SilentlyContinue) { $tracked = (git ls-files workspaces 2>$null | Select-Object -First 1) }
if ($tracked) {
    git checkout HEAD -- workspaces 2>&1 | Out-Null
    git clean -fdxq -- workspaces 2>&1 | Out-Null
    $ErrorActionPreference = "Stop"
    $Py = if (Get-Command py -ErrorAction SilentlyContinue) { @("py", "-3") } else { @("python") }
    $env:PYTHONUTF8 = "1"
    & $Py[0] @($Py | Select-Object -Skip 1) "$Here\verify.py" "$Here\workspaces"
    if ($LASTEXITCODE -ne 0) { throw "verify.py reported problems after the reset" }
} else {
    $ErrorActionPreference = "Stop"
    & "$Here\setup.ps1"
}
Write-Host "`nReset done. Also start a NEW conversation in the agent (see README, step 'Reset the agent session')."
