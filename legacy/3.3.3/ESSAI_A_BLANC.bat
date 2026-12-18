@echo off
REM Montre ce que l'installation ferait, sans rien modifier.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" -DryRun %*
