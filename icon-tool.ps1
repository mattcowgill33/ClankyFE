# Batch icon export used by app.py: -Jobs <json file> with [{ "src": file-or-shell:AppsFolder\id, "out": png, "px": 96 }]
param([string]$Jobs)
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition (Get-Content "$PSScriptRoot\icons-lib.cs" -Raw)
$sh = New-Object -ComObject WScript.Shell
foreach ($j in (Get-Content $Jobs -Raw | ConvertFrom-Json)) {  # no @(): PS 5.1 would wrap the whole list as one item
  try {
    [Ico]::Save($j.src, $j.out, [int]$j.px)
    if ([Ico]::Framed($j.out)) {  # Windows only had a small icon: pull the biggest one from the program itself
      $exe = $j.src
      if ($j.src -like '*.lnk') { $l = $sh.CreateShortcut($j.src); $exe = if ($l.IconLocation -and $l.IconLocation -notmatch '^,') { $l.IconLocation.Split(',')[0] } else { $l.TargetPath } }
      if ($exe -like '*.exe' -and (Test-Path $exe)) { [void][Ico]::FromExe($exe, $j.out) }
    }
  } catch { }
}
