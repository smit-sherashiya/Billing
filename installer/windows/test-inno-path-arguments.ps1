[CmdletBinding()]
param(
  [Parameter(Mandatory)]
  [string]$InnoSetupPath
)

$ErrorActionPreference = 'Stop'
$wrapperPath = Join-Path $PSScriptRoot 'package-release.ps1'

foreach ($path in @($wrapperPath, $InnoSetupPath)) {
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    throw "Inno path regression prerequisite is missing: $path"
  }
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

foreach ($functionName in @(
  'Invoke-CheckedCommand',
  'New-InnoStringDefineArgument',
  'Invoke-InnoSetupCompiler'
)) {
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

function Assert-ValidInnoPathDefine {
  param(
    [Parameter(Mandatory)]
    [string]$Name,

    [Parameter(Mandatory)]
    [string]$Path
  )

  $argument = New-InnoStringDefineArgument -Name $Name -Value $Path
  $prefix = "/D$Name=`""
  if (-not $argument.StartsWith($prefix, [StringComparison]::Ordinal) -or
      -not $argument.EndsWith('"', [StringComparison]::Ordinal)) {
    throw "Inno define is not a quoted string argument: $argument"
  }
  $roundTripped = $argument.Substring(
    $prefix.Length,
    $argument.Length - $prefix.Length - 1
  )
  if ($roundTripped -cne $Path) {
    throw "Inno path changed during define construction: $roundTripped"
  }
  if ($roundTripped -match '^\\[A-Za-z]:\\') {
    throw "Inno path has an invalid drive prefix: $roundTripped"
  }
}

Assert-ValidInnoPathDefine -Name 'ProbeReleaseDir' `
  -Path 'E:\Project\Billing\build\windows\x64\runner\Release'
Write-Host '[1/4] PASS: absolute runtime path keeps its drive prefix.'

Assert-ValidInnoPathDefine -Name 'VCRedistSource' `
  -Path 'C:\Users\Example\AppData\Local\SpeedyBill\Prerequisites\vc_redist.x64.exe'
Write-Host '[2/4] PASS: absolute VC++ path keeps its drive prefix.'

Assert-ValidInnoPathDefine -Name 'CompilerPath' `
  -Path 'C:\Program Files (x86)\Inno Setup 6\ISCC.exe'
Write-Host '[3/4] PASS: absolute path containing spaces remains intact.'

$testRoot = Join-Path (
  [IO.Path]::GetTempPath()
) ("speedybill inno path test " + [Guid]::NewGuid().ToString('N'))
$resolvedTempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$resolvedTestRoot = [IO.Path]::GetFullPath($testRoot)
if (-not $resolvedTestRoot.StartsWith(
  $resolvedTempRoot,
  [StringComparison]::OrdinalIgnoreCase
)) {
  throw "Refusing to create Inno path fixture outside the system temp directory: $resolvedTestRoot"
}

try {
  $runtimePath = Join-Path $resolvedTestRoot 'runtime source with spaces'
  $prerequisiteDirectory = Join-Path $resolvedTestRoot 'Prerequisites with spaces'
  $outputPath = Join-Path $resolvedTestRoot 'compiler output with spaces'
  foreach ($directory in @($runtimePath, $prerequisiteDirectory, $outputPath)) {
    New-Item -ItemType Directory -Path $directory | Out-Null
  }

  $runtimeMarker = Join-Path $runtimePath 'SpeedyBill.exe'
  $vcPath = Join-Path $prerequisiteDirectory 'vc_redist.x64.exe'
  [IO.File]::WriteAllText($runtimeMarker, 'path regression fixture')
  [IO.File]::WriteAllText($vcPath, 'path regression fixture')

  $probePath = Join-Path $resolvedTestRoot 'path-probe.iss'
  @'
#ifndef ProbeReleaseDir
  #error "ProbeReleaseDir is required."
#endif
#ifndef VCRedistSource
  #error "VCRedistSource is required."
#endif
#if !FileExists(ProbeReleaseDir + "\SpeedyBill.exe")
  #error "The runtime path was malformed."
#endif
#if !FileExists(VCRedistSource)
  #error "The VC++ path was malformed."
#endif

[Setup]
AppId={{0C33EF6D-B704-4927-8428-20A14BB91813}
AppName=SpeedyBill Inno Path Probe
AppVersion=1.0.0
DefaultDirName={tmp}\SpeedyBillInnoPathProbe
PrivilegesRequired=lowest
Uninstallable=no
OutputBaseFilename=SpeedyBill-Inno-Path-Probe

[Files]
Source: "{#VCRedistSource}"; Flags: dontcopy
'@ | Set-Content -LiteralPath $probePath -Encoding UTF8

  $arguments = @(
    '/Qp',
    "/O$outputPath",
    (New-InnoStringDefineArgument -Name 'ProbeReleaseDir' -Value $runtimePath),
    (New-InnoStringDefineArgument -Name 'VCRedistSource' -Value $vcPath),
    $probePath
  )
  Invoke-InnoSetupCompiler -FilePath $InnoSetupPath -ArgumentList $arguments `
    -FailureMessage 'Inno path regression compilation failed.'

  $probeInstaller = Join-Path $outputPath 'SpeedyBill-Inno-Path-Probe.exe'
  if (-not (Test-Path -LiteralPath $probeInstaller -PathType Leaf)) {
    throw "Inno path regression did not produce its probe installer: $probeInstaller"
  }
  Write-Host '[4/4] PASS: ISCC consumed real absolute paths without an invalid drive prefix.'
}
finally {
  if (Test-Path -LiteralPath $resolvedTestRoot) {
    Remove-Item -LiteralPath $resolvedTestRoot -Recurse -Force
  }
}
