#requires -Version 7.0
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../../../..')).Path
$python=Get-Command python3,python,py -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $python) { throw 'Python 3 not found.' }
Push-Location $root
try {
  if ($python.Name -eq 'py') { & $python.Source -3 '.aidlc/scripts/validate_template.py' }
  else { & $python.Source '.aidlc/scripts/validate_template.py' }
  if ($LASTEXITCODE -ne 0) { throw "AIDLC template validation failed with exit $LASTEXITCODE" }
} finally { Pop-Location }
