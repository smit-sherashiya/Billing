# SpeedyBill Windows Release

This procedure builds the x64 SpeedyBill Flutter bundle and its Inno Setup
installer. Release licensing remains fail-closed; the client receives only the
public verification key.

## Prerequisites

- Flutter stable with Windows desktop support
- Visual Studio with Desktop development with C++ and a Windows 10/11 SDK
- Inno Setup 6
- approved production custom HTTPS hostname and signing key ID recorded in
  `installer/windows/release-license-policy.json`
- the matching production public JWK in an ignored local file

Never use a private JWK, activation-code pepper, recovery-code pepper,
administrator token, or activation code in the Flutter build configuration.

Follow the authoritative contract in
[`production_license_configuration.md`](production_license_configuration.md).
The checked-in policy placeholders must not be replaced without approval.

## Create the temporary public release configuration

Run from the repository root. The destination is explicitly ignored by Git.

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
$defines | ConvertTo-Json | Set-Content -LiteralPath $definePath -Encoding utf8NoBOM
git check-ignore $definePath
```

Confirm that the JWK contains only public fields and has no `d` property.
The define file must contain exactly the four fields above. It must not contain
the signing private JWK, either pepper, administrator token, D1 configuration,
or any other server value.

Run the public-only preflight before building:

```powershell
dart run tool/release_license_preflight.dart `
  --defines installer/windows/release-license-defines.json `
  --policy installer/windows/release-license-policy.json
```

An unresolved policy, `workers.dev`, staging/dev/test/fake configuration,
localhost, wrong product, unapproved key, malformed JWK, or private key material
must stop the release here.

## Build the Flutter release

```powershell
flutter clean
flutter pub get
flutter analyze
flutter build windows --release `
  --build-name 1.0.0 `
  --build-number <approved-build-number> `
  --dart-define-from-file=installer/windows/release-license-defines.json
```

Treat any `flutter clean` removal warning as a failed clean: close every running
SpeedyBill/build process, rerun the clean, then rerun `flutter pub get`. Do not
package a bundle until Flutter has regenerated its native assets.

The complete runtime bundle is written to
`build/windows/x64/runner/Release/`. Do not distribute `SpeedyBill.exe` by
itself; the adjacent DLLs, `data/`, and plugin libraries are required.

## Build the installer

```powershell
& installer/windows/package-release.ps1 `
  -BuildNumber <approved-build-number>
```

The wrapper reruns licensing preflight, performs the release build with the
approved build number and define file, and only then invokes Inno Setup. This
prevents packaging a bundle built with a different or unchecked endpoint.
If Inno Setup is installed elsewhere, pass `-InnoSetupPath` with its full
`ISCC.exe` path. Do not invoke `ISCC.exe` directly for a production package.
The artifact is `build/installer/SpeedyBill-Setup-1.0.0-x64.exe`.

## Release verification checklist

- Inspect the release directory before packaging: SpeedyBill executable,
  Flutter engine, ICU data, AOT library, plugins, `sqlite3.dll`,
  `native_assets.json`, and Flutter assets are present. The installer compiler
  rejects a bundle missing these required native/runtime files.
- Confirm the Inter font and SpeedyBill branding assets are in Flutter assets.
- Confirm the release executable identifies as SpeedyBill and version 1.0.0+1.
- Confirm licence activation/validation uses the production HTTPS service and
  cannot select `FakeLicenseService` in release mode. Confirm the preflight
  passed against the approved custom host and production key ID. The packaging
  wrapper must be the process that produced the final release bundle.
- Install from the generated installer and launch from its Start Menu shortcut.
- Exercise login, main screens, document PDF, Sales Register, and backup flows.
- Reinstall over the same version, uninstall, and confirm AppData remains.
- Reinstall and confirm the preserved local login, licence cache, and business
  data remain usable.
- Audit the installer contents for runtime files only. Exclude source, tests,
  repository metadata, local databases, fixtures, generated documents, release
  define JSON, and all private or administrative licence material.
- Run `git diff --check`, `git status --short`, `git diff --stat`, and
  `git diff --name-only`.

Normal uninstall intentionally leaves SQLite data, backups, generated user
documents, exports, profile images, and the licence cache in AppData.
