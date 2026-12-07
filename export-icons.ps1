# Exports a 256px PNG icon for every shortcut on the desktop into .\icons (re-run after adding shortcuts).
param([string]$Desktop = [Environment]::GetFolderPath('Desktop'),[string]$Out = "$PSScriptRoot\ui\icons")
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition (Get-Content "$PSScriptRoot\icons-lib.cs" -Raw)
New-Item -ItemType Directory -Force $Out | Out-Null
Get-ChildItem $Desktop -File | ? Extension -in '.lnk','.url' | % { $f = $_
  try { $png = Join-Path $Out "$($_.BaseName).png"; [Ico]::Save($_.FullName, $png, 256); $how = "ok  "
    if ([Ico]::Framed($png) -and $_.Extension -eq ".lnk") { $tgt = (New-Object -Com WScript.Shell).CreateShortcut($_.FullName); $src = if ($tgt.IconLocation -and $tgt.IconLocation -notmatch "^,") { $tgt.IconLocation.Split(",")[0] } else { $tgt.TargetPath }
      if ($src -and (Test-Path $src) -and [Ico]::FromExe($src, $png)) { $how = "exe " } }
    "$how $($_.BaseName)" } catch { "FAIL $($f.BaseName): $($_.Exception.Message)" } }





