# One-time setup on a new PC:  powershell -ExecutionPolicy Bypass -File setup.ps1   (add -NoStartup to skip login start)
param([switch]$NoStartup)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

# 1. Python
$py = if (Get-Command py -EA SilentlyContinue) { @('py', '-3') } elseif (Get-Command python -EA SilentlyContinue) { @('python') } else { $null }
if (-not $py) { throw "Python not found. Install it (winget install Python.Python.3.12, or python.org), then re-run setup." }
if (-not (Test-Path .venv\Scripts\python.exe)) { "creating .venv"; & $py[0] @($py | Select -Skip 1) -m venv .venv }
"installing packages"; .\.venv\Scripts\python.exe -m pip install -q --disable-pip-version-check -r requirements.txt
if ($LASTEXITCODE) { throw "pip install failed" }

# 2. Shortcuts (Desktop + Start menu) and icon
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\make-shortcut.ps1

# 3. Start hidden at login
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
if ($NoStartup) { Remove-ItemProperty $run -Name DeskLauncher -EA SilentlyContinue; "login start: off" }
else { Set-ItemProperty $run -Name DeskLauncher -Value "`"$PSScriptRoot\.venv\Scripts\pythonw.exe`" `"$PSScriptRoot\app.py`" --hidden"; "login start: on" }

# 4. Run it now (hidden). explorer starts it outside this shell so it keeps running after setup closes.
Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" | ? { $_.CommandLine -like "*$PSScriptRoot\app.py*" } | % { Stop-Process -Id $_.ProcessId -Force }
explorer.exe "$PSScriptRoot\start-hidden.cmd"
$hk = (Get-Content config.json -Raw | ConvertFrom-Json).hotkey
"done. Press $hk (or use the MongoFE shortcut) to open it. Next: edit config.json 'layout', then run desktop-layout.ps1 to arrange the desktop."
