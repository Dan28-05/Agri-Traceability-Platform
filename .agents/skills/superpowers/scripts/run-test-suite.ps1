#requires -Version 7.0
[CmdletBinding()]
param([ValidateSet('preflight','run')][string]$Mode='preflight')
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../../../..')).Path
$python=Get-Command python3,python,py -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $python) { throw 'Python 3 not found. Install Python 3 and run .aidlc/scripts/run_checks.py directly.' }
Push-Location $root
try {
  if ($python.Name -eq 'py') { & $python.Source -3 '.aidlc/scripts/run_checks.py' '--mode' $Mode }
  else { & $python.Source '.aidlc/scripts/run_checks.py' '--mode' $Mode }
  if ($LASTEXITCODE -ne 0) { throw "AIDLC build/test gate failed with exit $LASTEXITCODE" }
} finally { Pop-Location }
