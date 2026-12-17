@echo off

chcp 65001 >nul

set EDITOR=vim
set "PATH=%PATH%;%USERPROFILE%\.executables"
set "PATH=%LOCALAPPDATA%\mise\shims;%PATH%"

for /f "delims=" %%i in ('"C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -find **\vcvars64.bat') do (
	set "VCVARS_PATH=%%i"
)
call "%VCVARS_PATH%"

doskey cdoc=cd %USERPROFILE%\Documents

set "SEARCH_EXCLUDE="
for /f "usebackq delims=" %%i in ("%USERPROFILE%\.config\search\exclude") do call set "SEARCH_EXCLUDE=%%SEARCH_EXCLUDE%% %%i"
doskey af=search af%SEARCH_EXCLUDE%
doskey ag=search ag%SEARCH_EXCLUDE%
set "SEARCH_EXCLUDE="

doskey vf=vim -c VF
doskey vg=vim -c VG

doskey lg=lazygit $*
