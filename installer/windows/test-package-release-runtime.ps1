[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$wrapperPath = Join-Path $PSScriptRoot 'package-release.ps1'
$sourceReleaseDirectory = Join-Path $repositoryRoot 'build\windows\x64\runner\Release'
$sourceInstallManifestPath = Join-Path $repositoryRoot 'build\windows\x64\install_manifest.txt'

foreach ($path in @($wrapperPath, $sourceInstallManifestPath)) {
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    throw "Runtime validation test prerequisite is missing: $path"
  }
}
if (-not (Test-Path -LiteralPath $sourceReleaseDirectory -PathType Container)) {
  throw "Runtime validation test prerequisite is missing: $sourceReleaseDirectory"
}

$tokens = $null
$parseErrors = $null
$ast = [Management.Automation.Language.Parser]::ParseFile(
  $wrapperPath,
  [ref]$tokens,
  [ref]$parseErrors
)
if ($parseErrors.Count -gt 0) {
  throw "Could not parse package-release.ps1: $($parseErrors[0].Message)"
}

$functionNames = @(
  'Get-RelativeFilePath',
  'Assert-X64PeFile',
  'Assert-ReleaseBundle'
)
foreach ($functionName in $functionNames) {
  $definition = @(
    $ast.FindAll(
      {
        param($node)
        $node -is [Management.Automation.Language.FunctionDefinitionAst] -and
          $node.Name -eq $functionName
      },
      $true
    )
  )
  if ($definition.Count -ne 1) {
    throw "Expected exactly one $functionName definition in package-release.ps1."
  }
  Invoke-Expression $definition[0].Extent.Text
}

$BuildName = '1.0.0'
$BuildNumber = '2'
$releaseDirectory = $sourceReleaseDirectory
$installManifestPath = $sourceInstallManifestPath

$sourceDartJni = Join-Path $sourceReleaseDirectory 'dartjni.dll'
if (Test-Path -LiteralPath $sourceDartJni) {
  throw 'The current Windows runtime graph unexpectedly contains dartjni.dll.'
}
$null = Assert-ReleaseBundle
Write-Host '[1/2] PASS: current CMake runtime validates without dartjni.dll.'

$testRoot = Join-Path ([IO.Path]::GetTempPath()) ("speedybill-runtime-test-" + [Guid]::NewGuid().ToString('N'))
$resolvedTempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$resolvedTestRoot = [IO.Path]::GetFullPath($testRoot)
if (-not $resolvedTestRoot.StartsWith($resolvedTempRoot, [StringComparison]::OrdinalIgnoreCase)) {
  throw "Refusing to create runtime test fixture outside the system temporary directory: $resolvedTestRoot"
}

try {
  $fixtureReleaseDirectory = Join-Path $resolvedTestRoot 'Release'
  New-Item -ItemType Directory -Path $fixtureReleaseDirectory | Out-Null
  Get-ChildItem -LiteralPath $sourceReleaseDirectory | Copy-Item `
    -Destination $fixtureReleaseDirectory -Recurse

  $fixtureManifestPath = Join-Path $resolvedTestRoot 'install_manifest.txt'
  $fixtureLines = foreach ($line in @(Get-Content -LiteralPath $sourceInstallManifestPath)) {
    if ([string]::IsNullOrWhiteSpace($line)) {
      continue
    }
    $absolute = [IO.Path]::GetFullPath($line.Trim())
    if (-not $absolute.StartsWith($sourceReleaseDirectory, [StringComparison]::OrdinalIgnoreCase)) {
      throw "CMake manifest entry is outside the Release directory: $absolute"
    }
    $relative = $absolute.Substring($sourceReleaseDirectory.Length).TrimStart('\', '/')
    Join-Path $fixtureReleaseDirectory $relative
  }

  $graphRequiredDll = Join-Path $fixtureReleaseDirectory 'graph_required_plugin.dll'
  [IO.File]::WriteAllBytes($graphRequiredDll, [byte[]](0x53, 0x50, 0x42, 0x4C))
  @($fixtureLines + $graphRequiredDll) | Set-Content -LiteralPath $fixtureManifestPath

  $releaseDirectory = $fixtureReleaseDirectory
  $installManifestPath = $fixtureManifestPath
  $null = Assert-ReleaseBundle

  Remove-Item -LiteralPath $graphRequiredDll
  $failure = $null
  try {
    $null = Assert-ReleaseBundle
  }
  catch {
    $failure = $_.Exception.Message
  }
  if ($failure -notmatch 'Missing: \[graph_required_plugin\.dll\]') {
    throw "Missing CMake-required DLL did not fail strictly. Actual result: $failure"
  }
  Write-Host '[2/2] PASS: a DLL declared by the CMake runtime manifest fails validation when missing.'
}
finally {
  if (Test-Path -LiteralPath $resolvedTestRoot) {
    Remove-Item -LiteralPath $resolvedTestRoot -Recurse -Force
  }
}
