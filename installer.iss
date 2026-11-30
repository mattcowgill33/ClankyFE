; Inno Setup script for ClankyFE. Built by build.ps1 (which passes /DAppVersion and /DSrc).
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef Src
  #define Src "dist\ClankyFE"
#endif

[Setup]
AppId={{6B0E2C4F-3E0B-4C2D-9A55-0C1F5E2D7A11}
AppName=ClankyFE
AppVersion={#AppVersion}
AppPublisher=ClankyFE
DefaultDirName={localappdata}\Programs\ClankyFE
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=installer
OutputBaseFilename=ClankyFE-Setup-{#AppVersion}
SetupIconFile=desk.ico
UninstallDisplayIcon={app}\ClankyFE.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: startup; Description: "Start hidden when I sign in (open with Win+Alt+Space)"

[Files]
Source: "{#Src}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion; Excludes: "config.json,selftest.txt,.webview,ui\icons,hotkey-error.txt"
; first install gets the starter config; updates keep the user's settings and links
Source: "config.default.json"; DestDir: "{app}"; DestName: "config.json"; Flags: onlyifdoesntexist uninsneveruninstall

[Icons]
Name: "{userdesktop}\Desk"; Filename: "{app}\ClankyFE.exe"; IconFilename: "{app}\desk.ico"; Comment: "Open the Desk launcher"
Name: "{userprograms}\Desk Launcher"; Filename: "{app}\ClankyFE.exe"; IconFilename: "{app}\desk.ico"

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "DeskLauncher"; ValueData: """{app}\ClankyFE.exe"" --hidden"; Tasks: startup; Flags: uninsdeletevalue

[Run]
Filename: "{app}\ClankyFE.exe"; Parameters: "--hidden"; Flags: nowait runasoriginaluser; Description: "Start ClankyFE"

[UninstallDelete]
; runtime caches (browser data, generated icons); config.json is kept for a reinstall
Type: filesandordirs; Name: "{app}\.webview"
Type: filesandordirs; Name: "{app}\ui"
Type: files; Name: "{app}\selftest.txt"

[UninstallRun]
Filename: "taskkill.exe"; Parameters: "/f /im ClankyFE.exe"; Flags: runhidden; RunOnceId: "StopApp"

[Code]
// close a running copy so its files can be replaced
function PrepareToInstall(var NeedsRestart: Boolean): String;
var Code: Integer;
begin
  Exec('taskkill.exe', '/f /im ClankyFE.exe', '', SW_HIDE, ewWaitUntilTerminated, Code);
  Sleep(500);
  Result := '';
end;
