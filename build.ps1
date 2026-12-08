<#
  build.ps1 -- concatenates the game into ONE .asm file for RARS.

  Order: src/constants.asm, src/globals.asm, <Entry>, then modules
         core, maze, render, actors, game, ui, audio.
  For each module: real file  src/<m>.asm  if listed in -Real (or -Real all),
                   otherwise  stubs/<m>.asm  (so parallel agents never see
                   each other's half-written code). core is always real.

  Examples
    .\build.ps1                                   # full game -> build\maze_runner.asm
    .\build.ps1 -Check                            # + assemble-only check
    .\build.ps1 -Real maze -Entry tests\test_maze.asm -Out build\test_maze.asm -Run
    .\build.ps1 -Real render,maze -Entry tests\test_render.asm -Out build\t.asm -Check
#>
param(
  [string]   $Entry = "src\main.asm",
  [string[]] $Real  = @("all"),
  [string]   $Out   = "build\maze_runner.asm",
  [switch]   $Check,                 # assemble only (no run)
  [switch]   $Run,                   # assemble + run headless (tests must end with ecall 10)
  [int]      $Steps = 20000000       # max instructions for -Run
)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$Real = @($Real | ForEach-Object { $_ -split "," } | ForEach-Object { $_.Trim() })

$modules = @("core","maze","render","actors","game","ui","audio")
$files   = @("src\constants.asm","src\globals.asm",$Entry)
foreach ($m in $modules) {
  if ($m -eq "core" -or $Real -contains "all" -or $Real -contains $m) { $files += "src\$m.asm" }
  else { $files += "stubs\$m.asm" }
}

New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
$lines = New-Object System.Collections.Generic.List[string]
foreach ($f in $files) {
  if (-not (Test-Path $f)) { throw "missing file: $f" }
  $lines.Add("# >>>>>>>>>>>>>>>> $f >>>>>>>>>>>>>>>>")
  foreach ($l in (Get-Content $f)) { $lines.Add($l) }
  $lines.Add("")
}
Set-Content -Path $Out -Value $lines -Encoding ascii
Write-Host "built $Out  ($($lines.Count) lines)  from: $($files -join ', ')"

$jar = "tools\rars1_6.jar"
if ($Check -or $Run) {
  if (-not (Test-Path $jar)) { throw "put RARS at $jar (see PLAN.md setup)" }
  # java on PATH, else the path in env var RARS_JAVA (full path to java.exe)
  $java = (Get-Command java -ErrorAction SilentlyContinue).Source
  if (-not $java) { $java = $env:RARS_JAVA }
  if (-not $java -and (Test-Path "tools\java_path.txt")) { $java = (Get-Content "tools\java_path.txt" -First 1).Trim() }
  if (-not $java) { throw "java not found: install Java or set RARS_JAVA to java.exe" }
  if ($Run) { & $java -jar $jar nc ae1 se2 $Steps $Out }
  else      { & $java -jar $jar nc a ae1 $Out }
  if ($LASTEXITCODE -ne 0) { Write-Host "RARS FAILED (exit $LASTEXITCODE)"; exit $LASTEXITCODE }
  Write-Host "RARS OK"
}
