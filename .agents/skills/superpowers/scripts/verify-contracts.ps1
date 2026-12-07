#requires -Version 7.0
[CmdletBinding()]
param([string]$BaseRef='origin/main')
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../../../..')).Path
$python=Get-Command python3,python,py -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $python) { throw 'Python 3 not found.' }
Push-Location $root
try {
  if ($python.Name -eq 'py') { & $python.Source -3 '.aidlc/scripts/verify_contracts.py' '--base-ref' $BaseRef }
  else { & $python.Source '.aidlc/scripts/verify_contracts.py' '--base-ref' $BaseRef }
  if ($LASTEXITCODE -ne 0) { throw "AIDLC contract gate failed with exit $LASTEXITCODE" }
} finally { Pop-Location }
