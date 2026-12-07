; Inno Setup script for MongoFE. Built by build.ps1 (which passes /DAppVersion and /DSrc).
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef Src
  #define Src "dist\MongoFE"
#endif

[Setup]
AppId={{6B0E2C4F-3E0B-4C2D-9A55-0C1F5E2D7A11}
AppName=MongoFE
AppVersion={#AppVersion}
AppPublisher=MongoFE
DefaultDirName={localappdata}\Programs\MongoFE
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=installer
OutputBaseFilename=MongoFE-Setup-{#AppVersion}
SetupIconFile=desk.ico
UninstallDisplayIcon={app}\MongoFE.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: startup; Description: "Start hidden when I sign in (open with Win+Alt+Space)"

[Files]
Source: "{#Src}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion; Excludes: "config.json,selftest.txt,.webview,ui\icons,hotkey-error.txt,state.json"
; first install gets the starter config; updates keep the user's settings and links
Source: "config.default.json"; DestDir: "{app}"; DestName: "config.json"; Flags: onlyifdoesntexist uninsneveruninstall

[Icons]
Name: "{userdesktop}\MongoFE"; Filename: "{app}\MongoFE.exe"; IconFilename: "{app}\desk.ico"; Comment: "Open the MongoFE launcher"
Name: "{userprograms}\MongoFE"; Filename: "{app}\MongoFE.exe"; IconFilename: "{app}\desk.ico"

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "DeskLauncher"; ValueData: """{app}\MongoFE.exe"" --hidden"; Tasks: startup; Flags: uninsdeletevalue

[Run]
Filename: "{app}\MongoFE.exe"; Parameters: "--hidden"; Flags: nowait runasoriginaluser; Description: "Start MongoFE"

[InstallDelete]
; older versions used other names: drop any other launcher exe and the old shortcuts on update (the current exe is copied after this)
Type: files; Name: "{app}\*FE.exe"
Type: files; Name: "{userdesktop}\Desk.lnk"
Type: files; Name: "{userprograms}\Desk Launcher.lnk"

[UninstallDelete]
; runtime caches (browser data, generated icons); config.json is kept for a reinstall
Type: filesandordirs; Name: "{app}\.webview"
Type: filesandordirs; Name: "{app}\ui"
Type: files; Name: "{app}\selftest.txt"

[UninstallRun]
Filename: "taskkill.exe"; Parameters: "/f /im MongoFE.exe"; Flags: runhidden; RunOnceId: "StopApp"

[Code]
// close a running copy so its files can be replaced
function PrepareToInstall(var NeedsRestart: Boolean): String;
var Code: Integer;
begin
  // whatever runs from the install folder, whatever its exe was called
  Exec('powershell.exe', '-NoProfile -Command "Get-Process | ? { $_.Path -like ''' + ExpandConstant('{app}') + '\*'' } | Stop-Process -Force"', '', SW_HIDE, ewWaitUntilTerminated, Code);
  Sleep(500);
  Result := '';
end;
