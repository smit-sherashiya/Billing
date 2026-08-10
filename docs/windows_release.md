# SpeedyBill Windows Release

This procedure builds the x64 SpeedyBill Flutter bundle and its Inno Setup
installer. Release licensing remains fail-closed; the client receives only the
public verification key.

## Prerequisites

- Flutter stable with Windows desktop support
- Visual Studio with Desktop development with C++ and a Windows 10/11 SDK
- Inno Setup 6
- The production public JWK at
  `license_server/generated_secrets/speedybill-production-2026-01.public.jwk`

Never use a private JWK, activation-code pepper, administrator token, or
activation code in the Flutter build configuration.

## Create the temporary public release configuration

Run from the repository root. The destination is explicitly ignored by Git.

```powershell
$jwkPath = 'license_server/generated_secrets/speedybill-production-2026-01.public.jwk'
$definePath = 'installer/windows/release-license-defines.json'
$jwk = Get-Content -LiteralPath $jwkPath -Raw |
  ConvertFrom-Json |
  ConvertTo-Json -Compress
$defines = [ordered]@{
  LICENSE_API_BASE_URL = 'https://speedybill.speedybill.workers.dev'
  LICENSE_PRODUCT_ID = 'speedybill'
  LICENSE_KEY_ID = 'speedybill-production-2026-01'
  LICENSE_VERIFY_PUBLIC_KEY = $jwk
}
$defines | ConvertTo-Json | Set-Content -LiteralPath $definePath -Encoding utf8NoBOM
git check-ignore $definePath
```

Confirm that the JWK contains only public fields and has no `d` property.

## Build the Flutter release

```powershell
flutter clean
flutter pub get
flutter analyze
flutter build windows --release --dart-define-from-file=installer/windows/release-license-defines.json
```

Treat any `flutter clean` removal warning as a failed clean: close every running
SpeedyBill/build process, rerun the clean, then rerun `flutter pub get`. Do not
package a bundle until Flutter has regenerated its native assets.

The complete runtime bundle is written to
`build/windows/x64/runner/Release/`. Do not distribute `SpeedyBill.exe` by
itself; the adjacent DLLs, `data/`, and plugin libraries are required.

## Build the installer

```powershell
& 'C:\Program Files (x86)\Inno Setup 6\ISCC.exe' installer/windows/SpeedyBill.iss
```

If Inno Setup is installed elsewhere, invoke its `ISCC.exe`. The artifact is
`build/installer/SpeedyBill-Setup-1.0.0-x64.exe`.

## Release verification checklist

- Inspect the release directory before packaging: SpeedyBill executable,
  Flutter engine, ICU data, AOT library, plugins, `sqlite3.dll`,
  `native_assets.json`, and Flutter assets are present. The installer compiler
  rejects a bundle missing these required native/runtime files.
- Confirm the Inter font and SpeedyBill branding assets are in Flutter assets.
- Confirm the release executable identifies as SpeedyBill and version 1.0.0+1.
- Confirm licence activation/validation uses the production HTTPS service and
  cannot select `FakeLicenseService` in release mode.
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
