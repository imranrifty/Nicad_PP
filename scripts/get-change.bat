@echo off
rem get-change.bat <repo> <lang> [start] [end]
rem   e.g.  scripts\get-change.bat systems\gson java 1 540
rem Writes a 'changes' file into every version folder; scripts/nicadpp reads it.
if "%~2"=="" (
    echo Usage: get-change.bat ^<repo^> ^<lang^> [start] [end]
    echo    e.g. get-change.bat systems\gson java 1 540
    exit /b 1
)
set "START=%~3"
set "END=%~4"
if "%START%"=="" set "START=0"
if "%END%"=="" set "END=2147483647"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0get-change.ps1" "%~1" "%~2" "%START%" "%END%"
