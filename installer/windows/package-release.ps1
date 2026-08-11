[CmdletBinding()]
param(
  [Parameter(Mandatory)]
  [ValidatePattern('^[0-9]+$')]
  [string]$BuildNumber,

  [ValidatePattern('^[0-9]+\.[0-9]+\.[0-9]+$')]
  [string]$BuildName = '1.0.0',

  [string]$InnoSetupPath = 'C:\Program Files (x86)\Inno Setup 6\ISCC.exe'
)

$ErrorActionPreference = 'Stop'
$repositoryRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$definesPath = Join-Path $PSScriptRoot 'release-license-defines.json'
$policyPath = Join-Path $PSScriptRoot 'release-license-policy.json'
$installerPath = Join-Path $PSScriptRoot 'SpeedyBill.iss'

Push-Location $repositoryRoot
try {
  & dart run tool/release_license_preflight.dart `
    --defines $definesPath `
    --policy $policyPath
  if ($LASTEXITCODE -ne 0) {
    throw 'Release licensing preflight failed. The release was not built.'
  }

  & flutter build windows --release `
    --build-name $BuildName `
    --build-number $BuildNumber `
    "--dart-define-from-file=$definesPath"
  if ($LASTEXITCODE -ne 0) {
    throw 'Flutter release build failed. The installer was not built.'
  }

  if (-not (Test-Path -LiteralPath $InnoSetupPath -PathType Leaf)) {
    throw 'Inno Setup 6 was not found at the configured path.'
  }
  & $InnoSetupPath $installerPath
  if ($LASTEXITCODE -ne 0) {
    throw 'Inno Setup failed.'
  }
}
finally {
  Pop-Location
}
