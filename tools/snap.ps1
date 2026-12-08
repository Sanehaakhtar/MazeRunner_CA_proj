<#
  snap.ps1 -- headless "screenshot": runs a build in RARS, dumps the bitmap
  memory (0x10040000..+4KB) and renders it as a PNG (each unit = 8x8 px).
  Usage: .\tools\snap.ps1 -Asm build\snap.asm -Png build\snap.png [-Steps 5000000]
  The program should end with ecall 10 (or hit the step limit).
#>
param([Parameter(Mandatory)][string]$Asm, [Parameter(Mandatory)][string]$Png, [int]$Steps = 30000000)
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot)
$java = (Get-Command java -ErrorAction SilentlyContinue).Source
if (-not $java) { $java = (Get-Content "tools\java_path.txt" -First 1).Trim() }
$dump = "$Png.hex.txt"
& $java -jar tools\rars1_6.jar nc $Steps dump 0x10040000-0x10041000 HexText $dump $Asm | Out-Null
$words = Get-Content $dump | Where-Object { $_ -match '^[0-9a-fA-F]{8}$' }
if ($words.Count -lt 1024) { throw "dump has only $($words.Count) words" }
Add-Type -AssemblyName System.Drawing
$bmp = New-Object System.Drawing.Bitmap 256, 256
$g = [System.Drawing.Graphics]::FromImage($bmp)
for ($i = 0; $i -lt 1024; $i++) {
  $v = [Convert]::ToInt32($words[$i], 16)
  $c = [System.Drawing.Color]::FromArgb(255, ($v -shr 16) -band 255, ($v -shr 8) -band 255, $v -band 255)
  $b = New-Object System.Drawing.SolidBrush $c
  $g.FillRectangle($b, ($i % 32) * 8, [Math]::Floor($i / 32) * 8, 8, 8)
  $b.Dispose()
}
$bmp.Save((Join-Path (Get-Location) $Png), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose(); Remove-Item $dump
Write-Host "saved $Png"
