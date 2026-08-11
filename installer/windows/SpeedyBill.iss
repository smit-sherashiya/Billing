#define MyAppName "SpeedyBill"
#ifndef MyAppVersion
  #define MyAppVersion "1.0.0"
#endif
#ifndef MyAppDisplayVersion
  #define MyAppDisplayVersion "1.0.0+1"
#endif
#ifndef MyAppNumericVersion
  #define MyAppNumericVersion "1.0.0.1"
#endif
#ifndef MyAppOutputVersion
  #define MyAppOutputVersion MyAppVersion
#endif
#ifndef VCRedistSource
  #error "VCRedistSource must identify an approved official vc_redist.x64.exe."
#endif

#define MyAppPublisher "SpeedyBill"
#define MyAppExeName "SpeedyBill.exe"
#define ReleaseDir "..\..\build\windows\x64\runner\Release"
#define MinimumVCRuntimeVersion "14.43.34808.0"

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
#if !FileExists(VCRedistSource)
  #error "The approved official vc_redist.x64.exe is missing."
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
OutputBaseFilename=SpeedyBill-Setup-{#MyAppOutputVersion}-x64
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Uninstallable=yes
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
SetupLogging=yes
UsePreviousAppDir=yes
CloseApplications=yes
RestartApplications=no
AppMutex=Local\com.jaytex.SpeedyBill.SingleInstance.v1
VersionInfoVersion={#MyAppNumericVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription={#MyAppName} Windows Installer
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppNumericVersion}

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[InstallDelete]
; Remove only the old installer-managed runtime surface before an upgrade.
; This prevents obsolete plugin/native DLLs from surviving while never touching
; AppData, Documents, user-selected export roots, or any business data.
Type: files; Name: "{app}\*.dll"
Type: files; Name: "{app}\{#MyAppExeName}"
Type: files; Name: "{app}\native_assets.json"
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#ReleaseDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#VCRedistSource}"; Flags: dontcopy

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent

; Deliberately no [UninstallDelete] entries: normal uninstall removes installed
; application files and shortcuts only. The centrally installed Microsoft VC++
; runtime is shared and remains serviceable by Microsoft. All user data remains.

[Code]
var
  VCRedistRebootRequired: Boolean;

function NextVersionPart(var VersionText: String): Integer;
var
  Separator: Integer;
  Part: String;
begin
  Separator := Pos('.', VersionText);
  if Separator = 0 then
  begin
    Part := VersionText;
    VersionText := '';
  end
  else
  begin
    Part := Copy(VersionText, 1, Separator - 1);
    Delete(VersionText, 1, Separator);
  end;

  if (Length(Part) > 0) and ((Part[1] = 'v') or (Part[1] = 'V')) then
    Delete(Part, 1, 1);
  Result := StrToIntDef(Part, 0);
end;

function CompareVersions(LeftVersion, RightVersion: String): Integer;
var
  Index: Integer;
  LeftPart: Integer;
  RightPart: Integer;
begin
  Result := 0;
  for Index := 1 to 4 do
  begin
    LeftPart := NextVersionPart(LeftVersion);
    RightPart := NextVersionPart(RightVersion);
    if LeftPart < RightPart then
    begin
      Result := -1;
      Exit;
    end;
    if LeftPart > RightPart then
    begin
      Result := 1;
      Exit;
    end;
  end;
end;

function VCRedistNeedsInstall: Boolean;
var
  Installed: Cardinal;
  InstalledVersion: String;
  MajorVersion: Cardinal;
  MinorVersion: Cardinal;
  BuildVersion: Cardinal;
  RevisionVersion: Cardinal;
begin
  Result := True;
  if not RegQueryDWordValue(
    HKLM64,
    'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
    'Installed',
    Installed) then
    Exit;
  if Installed <> 1 then
    Exit;
  if not RegQueryStringValue(
    HKLM64,
    'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
    'Version',
    InstalledVersion) then
  begin
    if not RegQueryDWordValue(
      HKLM64,
      'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
      'Major',
      MajorVersion) or
      not RegQueryDWordValue(
        HKLM64,
        'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
        'Minor',
        MinorVersion) or
      not RegQueryDWordValue(
        HKLM64,
        'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
        'Bld',
        BuildVersion) or
      not RegQueryDWordValue(
        HKLM64,
        'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64',
        'Rbld',
        RevisionVersion) then
      Exit;
    InstalledVersion := Format(
      '%d.%d.%d.%d',
      [MajorVersion, MinorVersion, BuildVersion, RevisionVersion]);
  end;

  Result := CompareVersions(
    InstalledVersion,
    '{#MinimumVCRuntimeVersion}') < 0;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  Result := '';
  if not VCRedistNeedsInstall then
    Exit;

  ExtractTemporaryFile('vc_redist.x64.exe');
  if not Exec(
    ExpandConstant('{tmp}\vc_redist.x64.exe'),
    '/install /quiet /norestart',
    '',
    SW_HIDE,
    ewWaitUntilTerminated,
    ResultCode) then
  begin
    Result := 'Microsoft Visual C++ Redistributable could not be started. ' +
      'SpeedyBill was not installed.';
    Exit;
  end;

  if ResultCode = 0 then
    Exit;
  if ResultCode = 3010 then
  begin
    VCRedistRebootRequired := True;
    NeedsRestart := True;
    Exit;
  end;

  Result := Format(
    'Microsoft Visual C++ Redistributable failed with exit code %d. ' +
    'SpeedyBill was not installed.',
    [ResultCode]);
end;

function NeedRestart: Boolean;
begin
  Result := VCRedistRebootRequired;
end;
