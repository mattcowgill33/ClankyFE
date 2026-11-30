# Builds installer\ClankyFE-Setup-<version>.exe. Bump VERSION first for an update.
# Needs PyInstaller in .venv and Inno Setup 6 (per-user install). -Release also publishes it as a GitHub release (gh CLI).
param([switch]$Release)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$ver = (Get-Content VERSION -Raw).Trim()
$iscc = @("$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe", "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe") | ? { Test-Path $_ } | Select -First 1
if (-not $iscc) { throw "Inno Setup 6 not found (winget install JRSoftware.InnoSetup)" }

Remove-Item dist, build -Recurse -Force -EA SilentlyContinue  # start empty: no selftest output, config or caches from test runs
"== packing app $ver"
$data = @('ui;ui', 'desktop-scan.ps1;.', 'desktop-layout.ps1;.', 'icon-tool.ps1;.', 'export-icons.ps1;.', 'icons-lib.cs;.', 'desk.ico;.', 'config.default.json;.') | % { '--add-data', $_ }
.\.venv\Scripts\pyinstaller.exe app.py --noconfirm --clean --log-level WARN --windowed --name ClankyFE --icon desk.ico `
  --contents-directory . --collect-submodules winrt --collect-all pycaw @data
if ($LASTEXITCODE) { throw "PyInstaller failed" }
Remove-Item dist\ClankyFE\ui\icons -Recurse -Force -EA SilentlyContinue  # icon cache is per-PC, rebuilt on first run
Remove-Item dist\ClankyFE\ui\_* -Force -EA SilentlyContinue  # local UI preview helpers

"== building installer"
& $iscc /Q "/DAppVersion=$ver" "/DSrc=dist\ClankyFE" installer.iss
if ($LASTEXITCODE) { throw "Inno Setup failed" }
Get-Item "installer\ClankyFE-Setup-$ver.exe" | % { "built $($_.FullName) ($([int]($_.Length/1MB)) MB)" }

if ($Release) {
  if (git status --porcelain) { throw "commit your changes first (the release tags the pushed commit)" }
  git push -q
  gh release create "v$ver" "installer\ClankyFE-Setup-$ver.exe" --title "ClankyFE $ver" --notes "Run ClankyFE-Setup-$ver.exe. Updates keep your settings and links." --latest
  if ($LASTEXITCODE) { throw "gh release failed" }
}
