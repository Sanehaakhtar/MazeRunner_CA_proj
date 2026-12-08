@echo off
rem Opens the RARS window. Uses java on PATH, else the path in tools\java_path.txt
cd /d "%~dp0"
where java >nul 2>nul
if %errorlevel%==0 (
  start "" javaw -jar tools\rars1_6.jar
) else (
  set /p JAVA_EXE=<tools\java_path.txt
  call start "" "%%JAVA_EXE:java.exe=javaw.exe%%" -jar tools\rars1_6.jar
)
