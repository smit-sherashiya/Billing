# SpeedyBill Windows Release

This procedure produces the x64 SpeedyBill Flutter bundle and Inno Setup
installer. Release licensing remains fail-closed. The installer is offline
capable and includes the approved official Microsoft Visual C++ x64
Redistributable; it never copies individual VC runtime DLLs from a development
machine.

## Stable installer identity and policy

- Product/executable: `SpeedyBill` / `SpeedyBill.exe`
- Publisher: `SpeedyBill`
- Stable AppId: `{AE377EC9-41F7-432B-B073-EF33CB61CB5A}`
- Scope: per-machine, x64-only, administrative install
- Location: `{autopf}\SpeedyBill` (64-bit Program Files)
- Shortcuts: Start Menu always; Desktop optional and unchecked by default
- Icon: `windows/runner/resources/app_icon.ico` for app and installer
- Uninstall entry: normal Inno Setup entry with the application icon

Never change the AppId between RCs, `1.0.0`, patches, or later upgrades.
Changing it creates a side-by-side product instead of an upgrade.

An upgrade deletes only the old installer-managed runtime surface under
Program Files (`SpeedyBill.exe`, top-level DLLs, `native_assets.json`, and
`data/`) before copying the newly generated bundle. This prevents removed
plugin/native DLLs from surviving an upgrade. No installer directive targets
AppData, LocalAppData, Documents, a user-selected export folder, or any other
business-data location.

Normal uninstall removes program files and shortcuts. It intentionally leaves
the centrally installed Microsoft VC++ runtime because it is shared and
Microsoft-serviceable. It also leaves all SpeedyBill user data, including:

- `%APPDATA%\SpeedyBill\SpeedyBill\dreamt_billing.sqlite` and its WAL/SHM;
- the legacy `%APPDATA%\com.jaytex\Dreamt Billing\dreamt_billing.sqlite` path;
- settings, authentication/profile data, managed images, and licence cache in
  the database/application-support directory;
- `%LOCALAPPDATA%\com.jaytex\Dreamt Billing Backup Store`;
- the default Documents `SpeedyBill` PDF root, the compatible legacy
  `Dreamt Billing` root, and any user-selected PDF root;
- Excel exports saved to user-selected paths.

Reinstall therefore rediscovers the same compatible database and retained
paths through the application’s existing location services.

## Build-machine prerequisites

- Flutter stable with Windows desktop support
- Visual Studio Desktop development with C++ and a Windows 10/11 SDK
- Inno Setup 6 from the [official Inno Setup download page](https://jrsoftware.org/isdl.php)
- an approved Microsoft Visual C++ v14 x64 Redistributable
- approved production licence host/key policy and an ignored public-only
  release define file
- for a paid-client/final release, a trusted Authenticode code-signing
  certificate available to `signtool.exe` without exporting its private key

The packaging script resolves Inno Setup in this order: explicit
`-InnoSetupPath`, `INNO_SETUP_ISCC`, registered Inno Setup 6 installations
(including per-user installs), then standard Program Files locations. It does
not install software. The expected compiler executable is `ISCC.exe` from Inno
Setup 6.

## Approve the offline VC++ prerequisite

SpeedyBill’s current x64 PE imports `MSVCP140.dll`, `VCRUNTIME140.dll`, and
`VCRUNTIME140_1.dll`. Microsoft requires a v14 Redistributable at least as new
as the MSVC toolset used to build the application. The packaging gate currently
requires `14.43.34808.0` or newer.

Acquire `vc_redist.x64.exe` only from Microsoft’s
[latest supported Visual C++ Redistributable page](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist?view=msvc-170).
The official x64 permalink is `https://aka.ms/vc14/vc_redist.x64.exe`.
The release script deliberately does not download it. Store the reviewed
binary outside Git, verify that Windows reports a valid Microsoft
Authenticode signature, record its version and SHA-256 in the release record,
then pass its absolute path and approved hash to the script.

The installer checks
`HKLM\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64`. It skips the
prerequisite when `Installed=1` and `Version` is already at least
`14.43.34808.0`. Otherwise it extracts the bundled official package and runs:

```text
vc_redist.x64.exe /install /quiet /norestart
```

Exit `0` succeeds. Exit `3010` succeeds and marks the SpeedyBill installation
as requiring restart. Any other exit code stops installation with a clear
error before SpeedyBill program files are replaced. The VC++ runtime is not
removed on SpeedyBill uninstall.

## Create the public-only release configuration

Release licensing receives only the public verification key. Never provide a
private JWK, activation-code pepper, recovery-code pepper, administrator token,
activation code, D1/Wrangler secret, or other server value.

Follow the authoritative contract in
[`production_license_configuration.md`](production_license_configuration.md).
The checked-in placeholders in `installer/windows/release-license-policy.json`
must remain unresolved until explicit production approval.

Create the ignored file from the approved public JWK:

```powershell
$jwkPath = 'license_server/generated_secrets/<approved-production-public-jwk-file>'
$definePath = 'installer/windows/release-license-defines.json'
$jwk = Get-Content -LiteralPath $jwkPath -Raw |
  ConvertFrom-Json |
  ConvertTo-Json -Compress
$defines = [ordered]@{
  LICENSE_API_BASE_URL = 'https://<approved-production-host>'
  LICENSE_PRODUCT_ID = 'speedybill'
  LICENSE_KEY_ID = '<approved-production-key-id>'
  LICENSE_VERIFY_PUBLIC_KEY = $jwk
}
$defines | ConvertTo-Json |
  Set-Content -LiteralPath $definePath -Encoding utf8NoBOM
git check-ignore $definePath
```

Confirm the JWK has no `d` property and the define file contains exactly those
four fields. The wrapper reruns the fail-closed preflight before cleaning or
building.

## RC and final packaging

Do not reuse a build number for different binaries. Check the release/build
ledger and obtain approval before assigning one. The repository and current
artifact show build `1`; therefore `2` is the next numeric candidate, not an
approval.

An explicitly unsigned RC1 rehearsal, after approval of build `2`, uses:

```powershell
$vcRedist = 'C:\approved-prerequisites\vc_redist.x64.exe'
$vcHash = '<approved-64-character-sha256>'
& installer/windows/package-release.ps1 `
  -BuildName 1.0.0 `
  -BuildNumber 2 `
  -PrereleaseLabel rc.1 `
  -VCRedistPath $vcRedist `
  -VCRedistSha256 $vcHash `
  -AllowUnsigned
```

The installer path is:

```text
build/installer/SpeedyBill-Setup-1.0.0-rc.1-x64.exe
```

`build/installer` is intentionally ephemeral generated output. The wrapper's
required `flutter clean` removes the entire `build` tree, including installers
and release manifests from earlier runs. Archive any release evidence that must
be retained outside `build` after packaging; an older installer is not required
to survive the next clean-before-build cycle.

The corresponding final path is:

```text
build/installer/SpeedyBill-Setup-1.0.0-x64.exe
```

Final/paid-client output cannot use `-AllowUnsigned`. Configure signing with a
certificate thumbprint and an approved RFC 3161 timestamp service:

```powershell
& installer/windows/package-release.ps1 `
  -BuildName 1.0.0 `
  -BuildNumber <approved-unused-final-build-number> `
  -VCRedistPath $vcRedist `
  -VCRedistSha256 $vcHash `
  -CertificateThumbprint '<certificate-store-thumbprint>' `
  -TimestampUrl 'https://<approved-rfc3161-timestamp-service>'
```

The certificate must be an unexpired code-signing certificate in the current
user or local-machine Personal store with an accessible private key. The
private key is never passed to the script, read, exported, or stored in Git.
Use `-SignToolPath` or `WINDOWS_SIGNTOOL_PATH` only if Windows SDK discovery is
insufficient.

The deterministic gate sequence is:

1. reject reused output/build identities and validate clean/public release state;
2. run the production licence preflight;
3. `flutter clean`;
4. `flutter pub get`;
5. `flutter analyze`;
6. run the licence preflight and database-location compatibility tests;
7. build Windows x64 Release with the approved name/build number;
8. compare the Release tree exactly with CMake’s generated install manifest;
9. verify the PE is AMD64 and version/product metadata is coherent;
10. reject forbidden/private/staging markers;
11. sign and verify `SpeedyBill.exe` when signing is configured;
12. verify the pinned VC++ package’s name, hash, version, and Microsoft signature;
13. resolve Inno Setup 6 and compile the installer;
14. sign and verify the installer when signing is configured;
15. compute SHA-256 hashes;
16. emit `<installer-name>.release-manifest.json` with runtime file hashes,
    signatures, prerequisite identity, AppId, version, and compiler path.

The wrapper also supplies `SPEEDYBILL_APP_VERSION=<name>+<build>` to the Dart
compiler so the PE resources, application About/version text, licence requests,
and backup manifests use one coherent build identity. The source default remains
`1.0.0+1` for ordinary local/test runs.

By default the script requires a clean Git worktree. `-AllowDirtyWorktree` is
available only for an explicitly labelled prerelease rehearsal and must never
be used for a final release.

## Runtime-content gate

The exact file set is derived from the fresh CMake install manifest plus
`SpeedyBill.exe`. The gate separately requires the Flutter engine, plugins,
PDFium, SQLite/native assets, ICU data, AOT library, asset manifests, and the
Inter font. It rejects missing or unexpected/stale files, additional
executables, source/debug/linker files, databases, backups, PDFs, workbooks,
keys/certificates, tests/fixtures, temporary directories, licence-server data,
Git safety data, and Graphify output. The reviewed VC++ prerequisite is embedded
as an Inno temporary prerequisite and is never copied to `{app}`.

## Manual clean-machine acceptance

Run this plan separately on a Windows 10 x64 machine and a Windows 11 x64
machine. Use disposable VMs and snapshots. Do not claim acceptance until both
runs are recorded with OS build, installer SHA-256, prerequisite behavior, and
results.

1. Start from a supported fully patched x64 Windows snapshot/profile with no
   SpeedyBill, Flutter, Dart, Git, Node, Visual Studio, or developer tools.
2. Where practical, confirm the VC++ x64 runtime registry key is absent. Do not
   remove a shared runtime from a non-disposable machine.
3. Copy only the RC installer and its release manifest to the VM. Recompute
   SHA-256 and compare it with the manifest.
4. Run the installer as a standard user and approve the administrator prompt.
   Confirm it installs the bundled VC++ prerequisite silently when missing.
5. Confirm SpeedyBill installs under 64-bit Program Files, creates its Start
   Menu shortcut, and creates a Desktop shortcut only if that option was chosen.
6. Launch from the Start Menu. Confirm there is no missing-DLL dialog and the
   application starts normally. If the installer requests restart after VC++
   exit `3010`, restart before judging launch.
7. Create a disposable acceptance dataset and licence state. Record a known
   business row, licence status, PDF, Excel export, profile/managed image, and a
   successful backup. Close SpeedyBill.
8. Copy the database, WAL/SHM if present, licence/profile/application-support
   files, backup store, PDF root, and Excel export to a separate evidence folder
   or record hashes where files are stable.
9. Uninstall SpeedyBill from Installed Apps. Confirm Program Files and shortcuts
   are removed while database, backup, PDF, Excel, settings, profile, managed
   images, and licence data remain.
10. Reinstall the same RC. Launch and confirm the retained database and licence
    are rediscovered and the recorded business data/files remain available.
11. Install a newer test build with the same stable AppId over the old build.
    Confirm Program Files contain only the new manifest’s runtime files and no
    deliberately removed old plugin DLL remains.
12. Launch the newer build and confirm the same database, licence, backups,
    PDFs, Excel export, settings, and profile data remain available.
13. Record pass/fail and evidence for both OS runs. Restore/discard the VM
    snapshots; do not use acceptance data as client data.

Clean-machine acceptance is a manual external gate. A successful local build or
installer compilation is not evidence that this plan passed.

## Release review commands

After packaging and acceptance, record:

```powershell
Get-AuthenticodeSignature build/windows/x64/runner/Release/SpeedyBill.exe
Get-AuthenticodeSignature build/installer/SpeedyBill-Setup-*.exe
Get-FileHash build/installer/SpeedyBill-Setup-*.exe -Algorithm SHA256
git diff --check
git status --short
git diff --stat
git diff --name-only
```

Do not commit a VC++ binary, release define JSON, certificate/private key, or
generated installer. Do not distribute a final paid-client installer until
both Authenticode signatures and timestamps verify and clean-machine acceptance
has passed on Windows 10 x64 and Windows 11 x64.

# Restore relaunch packaged check

Before shipping a Windows package, perform one restore using a valid local
restore point and select **Restart SpeedyBill**. Confirm that the original
window exits, exactly one replacement process opens without an "already
running" message, the restored database is loaded, and attempting to launch a
second copy still shows the normal single-instance message.
