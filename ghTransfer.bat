@echo off
setlocal
rem Run from PowerShell with: .\ghTransfer.bat
rem Keep ghTransfer.ps1 beside this batch file.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0ghTransfer.ps1" %*
set "transferResult=%ERRORLEVEL%"
if not "%transferResult%"=="0" echo Transfer did not finish. Read the message above.
exit /b %transferResult%
