<#
 Reset the lab to its original content: deletes every workspace (including files the agent created or changed,
 .git / agent folders) and rebuilds all five from scratch, then verifies them.
 Run it after every use case, before running the use case again.
 Usage:  powershell -ExecutionPolicy Bypass -File .\reset.ps1
#>
$ErrorActionPreference = "Stop"
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$WS = if ($env:LAB_WORKSPACES) { $env:LAB_WORKSPACES } else { Join-Path (Split-Path -Parent $Here) "deloitte-lab-workspaces" }
Write-Host "Close every coding agent that has a workspace open (an open folder can block the delete)."
& "$Here\setup.ps1"
Write-Host "`nReset done. Also start a NEW conversation in the agent (see README, step 'Reset the agent session')."
