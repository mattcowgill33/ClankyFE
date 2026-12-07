# Draws ui\desk.ico and creates "MongoFE" shortcuts on the Desktop and in the Start menu. Run with powershell.exe (5.1).
Add-Type -AssemblyName System.Drawing
$root = $PSScriptRoot
$ico = Join-Path $root 'desk.ico'

# 256 px icon: dark disc with a soft blue ring (matches the launcher's look)
$bmp = New-Object Drawing.Bitmap 256, 256
$g = [Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.Clear([Drawing.Color]::Transparent)
$path = New-Object Drawing.Drawing2D.GraphicsPath; $path.AddEllipse(8, 8, 240, 240)
$bg = New-Object Drawing.Drawing2D.PathGradientBrush $path
$bg.CenterColor = [Drawing.Color]::FromArgb(255, 24, 30, 52); $bg.SurroundColors = @([Drawing.Color]::FromArgb(255, 7, 8, 12))
$g.FillEllipse($bg, 8, 8, 240, 240)
foreach ($w in @(@(26, 40), @(14, 90), @(6, 255))) {
  $pen = New-Object Drawing.Pen ([Drawing.Color]::FromArgb($w[1], 120, 170, 255)), $w[0]
  $g.DrawEllipse($pen, 64, 64, 128, 128) }
$g.FillEllipse((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(230, 200, 225, 255))), 118, 118, 20, 20)
$g.Dispose()
$ms = New-Object IO.MemoryStream; $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $png = $ms.ToArray()
# ICO container holding one PNG image
$fs = [IO.File]::Create($ico); $bw = New-Object IO.BinaryWriter $fs
$bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]1)
$bw.Write([byte]0); $bw.Write([byte]0); $bw.Write([byte]0); $bw.Write([byte]0)
$bw.Write([uint16]1); $bw.Write([uint16]32); $bw.Write([uint32]$png.Length); $bw.Write([uint32]22); $bw.Write($png); $bw.Close()

$sh = New-Object -ComObject WScript.Shell
$desktop = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders').Desktop -replace '%USERPROFILE%', $env:USERPROFILE
foreach ($lnk in "$desktop\MongoFE.lnk", "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\MongoFE.lnk") {
  $s = $sh.CreateShortcut($lnk)
  $s.TargetPath = "$root\.venv\Scripts\pythonw.exe"; $s.Arguments = "`"$root\app.py`""; $s.WorkingDirectory = $root
  $s.IconLocation = "$ico,0"; $s.Description = 'Open the MongoFE launcher'; $s.Save(); "saved $lnk" }
