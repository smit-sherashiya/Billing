[CmdletBinding()]
param(
  [Parameter(Mandatory)]
  [ValidatePattern('^[0-9]+$')]
  [string]$BuildNumber,

  [ValidatePattern('^[0-9]+\.[0-9]+\.[0-9]+$')]
  [string]$BuildName = '1.0.0',

  [ValidatePattern('^$|^[0-9A-Za-z]+(?:[.-][0-9A-Za-z]+)*$')]
  [string]$PrereleaseLabel = '',

  [Parameter(Mandatory)]
  [string]$VCRedistPath,

  [Parameter(Mandatory)]
  [ValidatePattern('^[0-9A-Fa-f]{64}$')]
  [string]$VCRedistSha256,

  [string]$InnoSetupPath = '',

  [string]$SignToolPath = '',

  [ValidatePattern('^$|^[0-9A-Fa-f ]{40,59}$')]
  [string]$CertificateThumbprint = '',

  [string]$TimestampUrl = '',

  [switch]$AllowUnsigned,

  [switch]$AllowDirtyWorktree
)

$ErrorActionPreference = 'Stop'
$minimumVCRuntimeVersion = [version]'14.43.34808.0'
$repositoryRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$definesPath = Join-Path $PSScriptRoot 'release-license-defines.json'
$policyPath = Join-Path $PSScriptRoot 'release-license-policy.json'
$installerScriptPath = Join-Path $PSScriptRoot 'SpeedyBill.iss'
$releaseDirectory = Join-Path $repositoryRoot 'build\windows\x64\runner\Release'
$installManifestPath = Join-Path $repositoryRoot 'build\windows\x64\install_manifest.txt'
$installerOutputDirectory = Join-Path $repositoryRoot 'build\installer'

function Invoke-CheckedCommand {
  param(
    [Parameter(Mandatory)]
    [string]$FilePath,

    [Parameter()]
    [string[]]$ArgumentList = @(),

    [Parameter(Mandatory)]
    [string]$FailureMessage
  )

  & $FilePath @ArgumentList
  if ($LASTEXITCODE -ne 0) {
    throw "$FailureMessage Exit code: $LASTEXITCODE."
  }
}

function New-InnoStringDefineArgument {
  param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z_][A-Za-z0-9_]*$')]
    [string]$Name,

    [Parameter(Mandatory)]
    [string]$Value
  )

  if ($Value.Contains('"')) {
    throw "Inno string define '$Name' cannot contain a double quote."
  }
  return "/D$Name=`"$Value`""
}

function Invoke-InnoSetupCompiler {
  param(
    [Parameter(Mandatory)]
    [string]$FilePath,

    [Parameter(Mandatory)]
    [string[]]$ArgumentList,

    [Parameter(Mandatory)]
    [string]$FailureMessage
  )

  # ISCC uses legacy Windows command-line parsing. PowerShell 7's Windows mode
  # escapes the literal quotes required by /D string values as backslashes,
  # turning a value such as "C:\path" into the invalid Inno path \C:\path.
  if ($PSVersionTable.PSVersion.Major -lt 7) {
    Invoke-CheckedCommand -FilePath $FilePath -ArgumentList $ArgumentList `
      -FailureMessage $FailureMessage
    return
  }

  $previousMode = $PSNativeCommandArgumentPassing
  try {
    $PSNativeCommandArgumentPassing = 'Legacy'
    Invoke-CheckedCommand -FilePath $FilePath -ArgumentList $ArgumentList `
      -FailureMessage $FailureMessage
  }
  finally {
    $PSNativeCommandArgumentPassing = $previousMode
  }
}

function Get-RelativeFilePath {
  param(
    [Parameter(Mandatory)]
    [string]$Root,

    [Parameter(Mandatory)]
    [string]$Path
  )

  $rootWithSeparator = $Root.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
  if (-not $Path.StartsWith($rootWithSeparator, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Path is outside the expected release directory: $Path"
  }
  return $Path.Substring($rootWithSeparator.Length).Replace('\', '/')
}

function Assert-CleanReleaseConfiguration {
  if (-not (Test-Path -LiteralPath $definesPath -PathType Leaf)) {
    throw "Missing ignored public release configuration: $definesPath"
  }
  if (-not (Test-Path -LiteralPath $policyPath -PathType Leaf)) {
    throw "Missing release licence policy: $policyPath"
  }

  & git check-ignore --quiet -- 'installer/windows/release-license-defines.json'
  if ($LASTEXITCODE -ne 0) {
    throw 'The public release define file is not ignored by Git.'
  }

  $trackedPaths = @(& git ls-files)
  if ($LASTEXITCODE -ne 0) {
    throw 'Unable to inspect tracked repository files.'
  }
  $forbiddenTracked = @(
    $trackedPaths | Where-Object {
      $_ -match '(^|/)(generated_secrets|private_keys?|git-safety|tmp)(/|$)' -or
      $_ -match '(^|/)(release-license-defines\.json|\.dev\.vars|\.env(?:\.|$))'
    }
  )
  if ($forbiddenTracked.Count -gt 0) {
    throw "Forbidden private/generated paths are tracked: $($forbiddenTracked -join ', ')"
  }

  $worktreeChanges = @(& git status --porcelain=v1 --untracked-files=all)
  if ($LASTEXITCODE -ne 0) {
    throw 'Unable to inspect the Git worktree.'
  }
  if ($worktreeChanges.Count -gt 0 -and -not $AllowDirtyWorktree) {
    throw 'The Git worktree is not clean. Commit or safely remove reviewed changes, or use -AllowDirtyWorktree for an explicitly non-final RC rehearsal.'
  }
  if ($AllowDirtyWorktree -and [string]::IsNullOrWhiteSpace($PrereleaseLabel)) {
    throw '-AllowDirtyWorktree is permitted only for a prerelease rehearsal.'
  }
}

function Assert-BuildIdentity {
  $numericBuildNumber = 0
  if (-not [int]::TryParse($BuildNumber, [ref]$numericBuildNumber) -or
      $numericBuildNumber -lt 1 -or
      $numericBuildNumber -gt 65535) {
    throw 'BuildNumber must be an integer from 1 through 65535 for Windows version metadata.'
  }

  if ($AllowUnsigned -and [string]::IsNullOrWhiteSpace($PrereleaseLabel)) {
    throw 'Unsigned output is allowed only when -PrereleaseLabel identifies an RC/rehearsal.'
  }
  if ($AllowUnsigned -and -not [string]::IsNullOrWhiteSpace($CertificateThumbprint)) {
    throw 'Choose either configured signing or -AllowUnsigned, not both.'
  }
  if ([string]::IsNullOrWhiteSpace($CertificateThumbprint) -and -not $AllowUnsigned) {
    throw 'Signing is not configured. Supply certificate/timestamp settings, or explicitly use -AllowUnsigned for an RC.'
  }
  if (-not [string]::IsNullOrWhiteSpace($CertificateThumbprint) -and
      [string]::IsNullOrWhiteSpace($TimestampUrl)) {
    throw 'TimestampUrl is required whenever Authenticode signing is configured.'
  }
  if ([string]::IsNullOrWhiteSpace($CertificateThumbprint) -and
      (-not [string]::IsNullOrWhiteSpace($SignToolPath) -or
       -not [string]::IsNullOrWhiteSpace($TimestampUrl))) {
    throw 'SignToolPath/TimestampUrl cannot be used without CertificateThumbprint.'
  }
}

function Resolve-InnoSetupCompiler {
  $candidates = [Collections.Generic.List[string]]::new()
  if (-not [string]::IsNullOrWhiteSpace($InnoSetupPath)) {
    $candidates.Add($InnoSetupPath)
  }
  if (-not [string]::IsNullOrWhiteSpace($env:INNO_SETUP_ISCC)) {
    $candidates.Add($env:INNO_SETUP_ISCC)
  }

  $uninstallRoots = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
  )
  foreach ($entry in @(Get-ItemProperty -Path $uninstallRoots -ErrorAction SilentlyContinue)) {
    if ($entry.DisplayName -like 'Inno Setup version 6*' -and
        -not [string]::IsNullOrWhiteSpace($entry.InstallLocation)) {
      $candidates.Add((Join-Path $entry.InstallLocation 'ISCC.exe'))
    }
  }
  $candidates.Add('C:\Program Files (x86)\Inno Setup 6\ISCC.exe')
  $candidates.Add('C:\Program Files\Inno Setup 6\ISCC.exe')

  foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath $candidate -PathType Leaf) {
      return (Resolve-Path -LiteralPath $candidate).Path
    }
  }
  throw 'Inno Setup 6 ISCC.exe was not found. Install it from https://jrsoftware.org/isdl.php, set INNO_SETUP_ISCC, or pass -InnoSetupPath.'
}

function Resolve-SignTool {
  if (-not [string]::IsNullOrWhiteSpace($SignToolPath)) {
    if (-not (Test-Path -LiteralPath $SignToolPath -PathType Leaf)) {
      throw "Configured signtool.exe does not exist: $SignToolPath"
    }
    return (Resolve-Path -LiteralPath $SignToolPath).Path
  }
  if (-not [string]::IsNullOrWhiteSpace($env:WINDOWS_SIGNTOOL_PATH)) {
    if (Test-Path -LiteralPath $env:WINDOWS_SIGNTOOL_PATH -PathType Leaf) {
      return (Resolve-Path -LiteralPath $env:WINDOWS_SIGNTOOL_PATH).Path
    }
  }

  $kitRoots = @(
    'C:\Program Files (x86)\Windows Kits\10\bin',
    'C:\Program Files\Windows Kits\10\bin'
  )
  $matches = @(
    Get-ChildItem -Path $kitRoots -Filter 'signtool.exe' -File -Recurse -ErrorAction SilentlyContinue |
      Where-Object { $_.FullName -match '\\x64\\signtool\.exe$' } |
      Sort-Object FullName -Descending
  )
  if ($matches.Count -eq 0) {
    throw 'signtool.exe was not found. Install an approved Windows SDK, set WINDOWS_SIGNTOOL_PATH, or pass -SignToolPath.'
  }
  return $matches[0].FullName
}

function Get-CodeSigningCertificate {
  $normalizedThumbprint = $CertificateThumbprint.Replace(' ', '').ToUpperInvariant()
  $matches = @()
  foreach ($storePath in @('Cert:\CurrentUser\My', 'Cert:\LocalMachine\My')) {
    if (-not (Test-Path -LiteralPath $storePath)) {
      continue
    }
    foreach ($certificate in @(Get-ChildItem -LiteralPath $storePath)) {
      $hasCodeSigningUsage = $certificate.EnhancedKeyUsageList.ObjectId -contains '1.3.6.1.5.5.7.3.3'
      if ($certificate.Thumbprint -eq $normalizedThumbprint -and
          $certificate.HasPrivateKey -and
          $certificate.NotAfter -gt (Get-Date) -and
          $hasCodeSigningUsage) {
        $matches += [pscustomobject]@{
          Certificate = $certificate
          MachineStore = $storePath -eq 'Cert:\LocalMachine\My'
        }
      }
    }
  }
  if ($matches.Count -ne 1) {
    throw 'Exactly one unexpired code-signing certificate with an accessible private key must match CertificateThumbprint.'
  }
  return $matches[0]
}

function Sign-Artifact {
  param(
    [Parameter(Mandatory)]
    [string]$Path,

    [Parameter(Mandatory)]
    [string]$ResolvedSignTool,

    [Parameter(Mandatory)]
    [psobject]$CertificateSelection
  )

  $arguments = @('sign')
  if ($CertificateSelection.MachineStore) {
    $arguments += '/sm'
  }
  $arguments += @(
    '/sha1', $CertificateSelection.Certificate.Thumbprint,
    '/fd', 'SHA256',
    '/tr', $TimestampUrl,
    '/td', 'SHA256',
    '/v',
    $Path
  )
  Invoke-CheckedCommand -FilePath $ResolvedSignTool -ArgumentList $arguments `
    -FailureMessage "Authenticode signing failed for $Path."
  Invoke-CheckedCommand -FilePath $ResolvedSignTool `
    -ArgumentList @('verify', '/pa', '/all', '/v', $Path) `
    -FailureMessage "Authenticode verification failed for $Path."

  $signature = Get-AuthenticodeSignature -LiteralPath $Path
  if ($signature.Status -ne 'Valid' -or $null -eq $signature.TimeStamperCertificate) {
    throw "The signature or RFC 3161 timestamp is not valid for $Path."
  }
}

function Get-SignatureSummary {
  param([Parameter(Mandatory)][string]$Path)

  $signature = Get-AuthenticodeSignature -LiteralPath $Path
  return [ordered]@{
    status = [string]$signature.Status
    signer_subject = if ($signature.SignerCertificate) { $signature.SignerCertificate.Subject } else { $null }
    signer_thumbprint = if ($signature.SignerCertificate) { $signature.SignerCertificate.Thumbprint } else { $null }
    timestamp_subject = if ($signature.TimeStamperCertificate) { $signature.TimeStamperCertificate.Subject } else { $null }
  }
}

function Assert-OfficialVCRedist {
  if (-not (Test-Path -LiteralPath $VCRedistPath -PathType Leaf)) {
    throw "The approved official VC++ x64 Redistributable is missing: $VCRedistPath"
  }
  $resolvedPath = (Resolve-Path -LiteralPath $VCRedistPath).Path
  if ([IO.Path]::GetFileName($resolvedPath) -cne 'vc_redist.x64.exe') {
    throw 'The VC++ prerequisite filename must be exactly vc_redist.x64.exe.'
  }

  $actualHash = (Get-FileHash -LiteralPath $resolvedPath -Algorithm SHA256).Hash
  if ($actualHash -ne $VCRedistSha256.ToUpperInvariant()) {
    throw "VC++ Redistributable SHA-256 mismatch. Actual: $actualHash"
  }

  $signature = Get-AuthenticodeSignature -LiteralPath $resolvedPath
  if ($signature.Status -ne 'Valid' -or
      $null -eq $signature.SignerCertificate -or
      $signature.SignerCertificate.Subject -notmatch 'Microsoft Corporation') {
    throw 'vc_redist.x64.exe must have a valid Microsoft Authenticode signature.'
  }

  $versionText = (Get-Item -LiteralPath $resolvedPath).VersionInfo.FileVersion
  $parsedVersion = $null
  try {
    $parsedVersion = [version]($versionText -replace '[^0-9.].*$', '')
  }
  catch {
    throw "Unable to parse VC++ Redistributable file version: $versionText"
  }
  if ($parsedVersion -lt $minimumVCRuntimeVersion) {
    throw "vc_redist.x64.exe $parsedVersion is older than required $minimumVCRuntimeVersion."
  }

  return [ordered]@{
    path = $resolvedPath
    version = $parsedVersion.ToString()
    sha256 = $actualHash
    signer_subject = $signature.SignerCertificate.Subject
  }
}

function Assert-X64PeFile {
  param([Parameter(Mandatory)][string]$Path)

  $stream = [IO.File]::Open($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
  try {
    $reader = [IO.BinaryReader]::new($stream)
    if ($reader.ReadUInt16() -ne 0x5A4D) {
      throw "Not a PE file: $Path"
    }
    $stream.Position = 0x3C
    $peOffset = $reader.ReadInt32()
    if ($peOffset -lt 0 -or $peOffset -gt ($stream.Length - 6)) {
      throw "Invalid PE header offset: $Path"
    }
    $stream.Position = $peOffset
    if ($reader.ReadUInt32() -ne 0x00004550) {
      throw "Invalid PE signature: $Path"
    }
    if ($reader.ReadUInt16() -ne 0x8664) {
      throw "The release executable is not AMD64/x64: $Path"
    }
  }
  finally {
    $stream.Dispose()
  }
}

function Assert-ReleaseBundle {
  if (-not (Test-Path -LiteralPath $releaseDirectory -PathType Container)) {
    throw "Missing Windows Release directory: $releaseDirectory"
  }
  if (-not (Test-Path -LiteralPath $installManifestPath -PathType Leaf)) {
    throw "Missing CMake install manifest: $installManifestPath"
  }

  $releaseRoot = (Resolve-Path -LiteralPath $releaseDirectory).Path
  $requiredFiles = @(
    'SpeedyBill.exe',
    'flutter_windows.dll',
    'file_selector_windows_plugin.dll',
    'printing_plugin.dll',
    'pdfium.dll',
    'sqlite3.dll',
    'native_assets.json',
    'data/app.so',
    'data/icudtl.dat',
    'data/flutter_assets/AssetManifest.bin',
    'data/flutter_assets/FontManifest.json',
    'data/flutter_assets/NativeAssetsManifest.json',
    'data/flutter_assets/assets/fonts/Inter-Variable.ttf'
  )
  foreach ($relativePath in $requiredFiles) {
    $nativePath = $relativePath.Replace('/', [IO.Path]::DirectorySeparatorChar)
    if (-not (Test-Path -LiteralPath (Join-Path $releaseRoot $nativePath) -PathType Leaf)) {
      throw "Required release file is missing: $relativePath"
    }
  }

  $expected = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  foreach ($line in @(Get-Content -LiteralPath $installManifestPath)) {
    if ([string]::IsNullOrWhiteSpace($line)) {
      continue
    }
    $manifestFile = [IO.Path]::GetFullPath($line.Trim())
    $null = $expected.Add((Get-RelativeFilePath -Root $releaseRoot -Path $manifestFile))
  }
  $null = $expected.Add('SpeedyBill.exe')

  $actualFiles = @(Get-ChildItem -LiteralPath $releaseRoot -File -Recurse)
  $actual = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
  foreach ($file in $actualFiles) {
    $relativePath = Get-RelativeFilePath -Root $releaseRoot -Path $file.FullName
    $null = $actual.Add($relativePath)

    if ($relativePath -match '(^|/)(debug|profile|tests?|fixtures|tmp|git-safety|license_server|graphify-out)(/|$)' -or
        $file.Extension -match '^\.(dart|cpp|c|h|hpp|pdb|ilk|lib|exp|obj|db|sqlite|pdf|xlsx|pem|key|pfx|p12)$' -or
        $relativePath -match '(?i)(wrangler|private[_-]?key|pepper|admin[_-]?token|generated[_-]?secret)') {
      throw "Forbidden release content: $relativePath"
    }
    if ($file.Extension -ieq '.exe' -and $relativePath -ine 'SpeedyBill.exe') {
      throw "Unexpected executable in the Flutter runtime bundle: $relativePath"
    }
  }

  $missing = @($expected | Where-Object { -not $actual.Contains($_) } | Sort-Object)
  $unexpected = @($actual | Where-Object { -not $expected.Contains($_) } | Sort-Object)
  if ($missing.Count -gt 0 -or $unexpected.Count -gt 0) {
    throw "Release directory differs from the generated CMake install manifest. Missing: [$($missing -join ', ')]. Unexpected/stale: [$($unexpected -join ', ')]."
  }

  $appExecutable = Join-Path $releaseRoot 'SpeedyBill.exe'
  Assert-X64PeFile -Path $appExecutable
  $executableText = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($appExecutable))
  foreach ($runtimeImport in @('MSVCP140.dll', 'VCRUNTIME140.dll', 'VCRUNTIME140_1.dll')) {
    if ($executableText.IndexOf($runtimeImport, [StringComparison]::OrdinalIgnoreCase) -lt 0) {
      throw "Expected VC++ runtime import was not found: $runtimeImport"
    }
  }

  foreach ($scanPath in @($appExecutable, (Join-Path $releaseRoot 'data\app.so'))) {
    $binaryText = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($scanPath))
    foreach ($marker in @(
      'REPLACE_WITH_',
      'workers.dev',
      'FakeLicenseService',
      'ADMIN_API_TOKEN',
      'ACTIVATION_CODE_PEPPER',
      'RECOVERY_CODE_PEPPER',
      'BEGIN PRIVATE KEY',
      'BEGIN EC PRIVATE KEY',
      'http://localhost',
      'https://localhost',
      'http://127.0.0.1',
      'https://127.0.0.1'
    )) {
      if ($binaryText.IndexOf($marker, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
        throw "Forbidden private/staging marker '$marker' was found in $scanPath."
      }
    }
  }

  $expectedDartVersion = "$BuildName+$BuildNumber"
  $appSoText = [Text.Encoding]::ASCII.GetString(
    [IO.File]::ReadAllBytes((Join-Path $releaseRoot 'data\app.so'))
  )
  if ($appSoText.IndexOf($expectedDartVersion, [StringComparison]::Ordinal) -lt 0) {
    throw "The Dart release does not contain the expected app version $expectedDartVersion."
  }

  return $actualFiles
}

function Assert-AppVersion {
  param([Parameter(Mandatory)][string]$ExecutablePath)

  $expectedVersion = "$BuildName+$BuildNumber"
  $versionInfo = (Get-Item -LiteralPath $ExecutablePath).VersionInfo
  if ($versionInfo.ProductName -ne 'SpeedyBill' -or
      $versionInfo.OriginalFilename -ne 'SpeedyBill.exe' -or
      $versionInfo.ProductVersion -ne $expectedVersion -or
      $versionInfo.FileVersion -ne $expectedVersion) {
    throw "SpeedyBill.exe metadata is not coherent with $expectedVersion."
  }
}

function Assert-NewOutputIdentity {
  param([Parameter(Mandatory)][string]$OutputBaseName)

  $installerPath = Join-Path $installerOutputDirectory "$OutputBaseName.exe"
  $manifestPath = Join-Path $installerOutputDirectory "$OutputBaseName.release-manifest.json"
  if (Test-Path -LiteralPath $installerPath -PathType Leaf) {
    throw "Refusing to overwrite an existing installer binary: $installerPath"
  }
  if (Test-Path -LiteralPath $manifestPath -PathType Leaf) {
    throw "Refusing to reuse existing release identity: $manifestPath"
  }

  foreach ($existingManifest in @(Get-ChildItem -LiteralPath $installerOutputDirectory -Filter '*.release-manifest.json' -File -ErrorAction SilentlyContinue)) {
    try {
      $record = Get-Content -LiteralPath $existingManifest.FullName -Raw | ConvertFrom-Json
      if ([string]$record.build_number -eq $BuildNumber) {
        throw "Build number $BuildNumber was already recorded in $($existingManifest.FullName)."
      }
    }
    catch [System.Management.Automation.RuntimeException] {
      throw
    }
    catch {
      throw "Existing release manifest is unreadable: $($existingManifest.FullName)"
    }
  }
}

Assert-BuildIdentity

$outputVersion = if ([string]::IsNullOrWhiteSpace($PrereleaseLabel)) {
  $BuildName
}
else {
  "$BuildName-$PrereleaseLabel"
}
$outputBaseName = "SpeedyBill-Setup-$outputVersion-x64"
New-Item -ItemType Directory -Path $installerOutputDirectory -Force | Out-Null
Assert-NewOutputIdentity -OutputBaseName $outputBaseName

$resolvedSignTool = $null
$certificateSelection = $null
if (-not [string]::IsNullOrWhiteSpace($CertificateThumbprint)) {
  $resolvedSignTool = Resolve-SignTool
  $certificateSelection = Get-CodeSigningCertificate
}

Push-Location $repositoryRoot
try {
  Write-Host '[1/16] Validating clean/public release configuration.'
  Assert-CleanReleaseConfiguration

  Write-Host '[2/16] Running production licence preflight.'
  Invoke-CheckedCommand -FilePath 'dart' -ArgumentList @(
    'run', 'tool/release_license_preflight.dart',
    '--defines', $definesPath,
    '--policy', $policyPath
  ) -FailureMessage 'Release licensing preflight failed. The release was not built.'

  Write-Host '[3/16] Cleaning Flutter outputs.'
  Invoke-CheckedCommand -FilePath 'flutter' -ArgumentList @('clean') `
    -FailureMessage 'flutter clean failed.'

  Write-Host '[4/16] Restoring Flutter dependencies.'
  Invoke-CheckedCommand -FilePath 'flutter' -ArgumentList @('pub', 'get') `
    -FailureMessage 'flutter pub get failed.'

  Write-Host '[5/16] Running static analysis.'
  Invoke-CheckedCommand -FilePath 'flutter' -ArgumentList @('analyze') `
    -FailureMessage 'flutter analyze failed.'

  Write-Host '[6/16] Running focused release gates.'
  Invoke-CheckedCommand -FilePath 'flutter' -ArgumentList @(
    'test',
    'test/release_license_preflight_test.dart',
    'test/database_location_test.dart'
  ) -FailureMessage 'Focused release tests failed.'
  & (Join-Path $PSScriptRoot 'test-inno-path-arguments.ps1') `
    -InnoSetupPath (Resolve-InnoSetupCompiler)

  Write-Host '[7/16] Building Windows x64 Release.'
  Invoke-CheckedCommand -FilePath 'flutter' -ArgumentList @(
    'build', 'windows', '--release',
    '--build-name', $BuildName,
    '--build-number', $BuildNumber,
    "--dart-define=SPEEDYBILL_APP_VERSION=$BuildName+$BuildNumber",
    "--dart-define-from-file=$definesPath"
  ) -FailureMessage 'Flutter release build failed. The installer was not built.'

  Write-Host '[8/16] Validating generated runtime contents.'
  $releaseFiles = Assert-ReleaseBundle

  Write-Host '[9/16] Verifying executable architecture and version metadata.'
  $appExecutable = Join-Path $releaseDirectory 'SpeedyBill.exe'
  Assert-AppVersion -ExecutablePath $appExecutable

  Write-Host '[10/16] Verifying release markers.'
  # Marker verification is part of Assert-ReleaseBundle and is called out here
  # to keep the release log aligned with the documented gate sequence.

  Write-Host '[11/16] Signing SpeedyBill.exe when configured.'
  if ($certificateSelection) {
    Sign-Artifact -Path $appExecutable -ResolvedSignTool $resolvedSignTool `
      -CertificateSelection $certificateSelection
  }
  elseif ((Get-AuthenticodeSignature -LiteralPath $appExecutable).Status -ne 'NotSigned') {
    throw 'Unsigned RC mode requires an unsigned SpeedyBill.exe, not an unverified existing signature.'
  }

  Write-Host '[12/16] Validating the official offline VC++ prerequisite.'
  $vcRedist = Assert-OfficialVCRedist

  Write-Host '[13/16] Compiling the Inno Setup installer.'
  $resolvedInnoSetup = Resolve-InnoSetupCompiler
  $numericVersion = "$BuildName.$BuildNumber"
  $innoArguments = @(
    (New-InnoStringDefineArgument -Name 'MyAppVersion' -Value $BuildName),
    (New-InnoStringDefineArgument -Name 'MyAppDisplayVersion' -Value "$BuildName+$BuildNumber"),
    (New-InnoStringDefineArgument -Name 'MyAppNumericVersion' -Value $numericVersion),
    (New-InnoStringDefineArgument -Name 'MyAppOutputVersion' -Value $outputVersion),
    (New-InnoStringDefineArgument -Name 'VCRedistSource' -Value $vcRedist.path),
    $installerScriptPath
  )
  Invoke-InnoSetupCompiler -FilePath $resolvedInnoSetup -ArgumentList $innoArguments `
    -FailureMessage 'Inno Setup compilation failed.'

  $installerExecutable = Join-Path $installerOutputDirectory "$outputBaseName.exe"
  if (-not (Test-Path -LiteralPath $installerExecutable -PathType Leaf)) {
    throw "Inno Setup did not create the expected installer: $installerExecutable"
  }

  Write-Host '[14/16] Signing the installer when configured.'
  if ($certificateSelection) {
    Sign-Artifact -Path $installerExecutable -ResolvedSignTool $resolvedSignTool `
      -CertificateSelection $certificateSelection
  }
  elseif ((Get-AuthenticodeSignature -LiteralPath $installerExecutable).Status -ne 'NotSigned') {
    throw 'Unsigned RC mode requires an unsigned installer, not an unverified existing signature.'
  }

  Write-Host '[15/16] Computing SHA-256 hashes.'
  $installerHash = (Get-FileHash -LiteralPath $installerExecutable -Algorithm SHA256).Hash
  $appHash = (Get-FileHash -LiteralPath $appExecutable -Algorithm SHA256).Hash

  Write-Host '[16/16] Writing the release manifest.'
  $contentRecords = @(
    foreach ($file in $releaseFiles | Sort-Object FullName) {
      [ordered]@{
        path = Get-RelativeFilePath -Root $releaseDirectory -Path $file.FullName
        bytes = $file.Length
        sha256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
      }
    }
  )
  $releaseManifest = [ordered]@{
    schema_version = 1
    created_utc = (Get-Date).ToUniversalTime().ToString('o')
    product = 'SpeedyBill'
    app_id = '{AE377EC9-41F7-432B-B073-EF33CB61CB5A}'
    app_version = $BuildName
    build_number = $BuildNumber
    prerelease_label = if ([string]::IsNullOrWhiteSpace($PrereleaseLabel)) { $null } else { $PrereleaseLabel }
    architecture = 'x64'
    installer = [ordered]@{
      path = $installerExecutable
      bytes = (Get-Item -LiteralPath $installerExecutable).Length
      sha256 = $installerHash
      signature = Get-SignatureSummary -Path $installerExecutable
    }
    application = [ordered]@{
      path = $appExecutable
      bytes = (Get-Item -LiteralPath $appExecutable).Length
      sha256 = $appHash
      signature = Get-SignatureSummary -Path $appExecutable
    }
    vc_redist = $vcRedist
    inno_setup_compiler = $resolvedInnoSetup
    runtime_contents = $contentRecords
  }
  $manifestPath = Join-Path $installerOutputDirectory "$outputBaseName.release-manifest.json"
  $releaseManifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $manifestPath -Encoding UTF8

  Write-Host "Installer: $installerExecutable"
  Write-Host "SHA-256: $installerHash"
  Write-Host "Manifest: $manifestPath"
}
finally {
  Pop-Location
}
