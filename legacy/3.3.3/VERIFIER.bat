@echo off
REM Controle que le PC correspond au kit, sans rien modifier.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" -VerifyOnly %*
