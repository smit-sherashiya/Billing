#define MyAppName "SpeedyBill"
#define MyAppVersion "1.0.0"
#define MyAppDisplayVersion "1.0.0+1"
#define MyAppNumericVersion "1.0.0.1"
#define MyAppPublisher "SpeedyBill"
#define MyAppExeName "SpeedyBill.exe"
#define ReleaseDir "..\..\build\windows\x64\runner\Release"

#if !FileExists(ReleaseDir + "\SpeedyBill.exe")
  #error "Missing SpeedyBill.exe. Build the Flutter release first."
#endif
#if !FileExists(ReleaseDir + "\flutter_windows.dll")
  #error "Missing flutter_windows.dll. The release bundle is incomplete."
#endif
#if !FileExists(ReleaseDir + "\sqlite3.dll")
  #error "Missing sqlite3.dll. Regenerate Flutter native assets before packaging."
#endif
#if !FileExists(ReleaseDir + "\native_assets.json")
  #error "Missing native_assets.json. Regenerate Flutter native assets before packaging."
#endif
#if !FileExists(ReleaseDir + "\data\app.so")
  #error "Missing data/app.so. The release bundle is incomplete."
#endif
#if !FileExists(ReleaseDir + "\data\icudtl.dat")
  #error "Missing data/icudtl.dat. The release bundle is incomplete."
#endif
#if !FileExists(ReleaseDir + "\data\flutter_assets\assets\fonts\Inter-Variable.ttf")
  #error "Missing the Inter font from Flutter assets."
#endif

[Setup]
AppId={{AE377EC9-41F7-432B-B073-EF33CB61CB5A}
AppName={#MyAppName}
AppVersion={#MyAppDisplayVersion}
AppVerName={#MyAppName} {#MyAppDisplayVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
DirExistsWarning=no
PrivilegesRequired=admin
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64os
OutputDir=..\..\build\installer
OutputBaseFilename=SpeedyBill-Setup-{#MyAppVersion}-x64
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
SetupLogging=yes
UsePreviousAppDir=yes
VersionInfoVersion={#MyAppNumericVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription={#MyAppName} Windows Installer
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppNumericVersion}

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "{#ReleaseDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent

; Deliberately no [UninstallDelete] entries: normal uninstall removes installed
; application files only and leaves all user data under AppData untouched.
