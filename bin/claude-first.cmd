@echo off
rem claude-first for cmd and PowerShell on Windows. Calls the PowerShell launcher
rem with Bypass so it works no matter what your execution policy is.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\lib\claude-first.ps1" %*
exit /b %ERRORLEVEL%
