@echo off

if     "%~1"=="" goto passthru
if not "%~2"=="" goto passthru

set "CDD_TMP=%TEMP%\cdd_%RANDOM%%RANDOM%.txt"
cddrs %1 > "%CDD_TMP%"

if errorlevel 1 (
    set "CDD_ERR=%errorlevel%"
    del "%CDD_TMP%" 2>nul
    set "CDD_TMP="
    call exit /b %%CDD_ERR%%
    goto :eof
)

set "CDD_TARGET="
set /p CDD_TARGET=<"%CDD_TMP%"

del "%CDD_TMP%" 2>nul
set "CDD_TMP="

cd /d "%CDD_TARGET%"
set "CDD_TARGET="
goto :eof

:passthru
cddrs %*
