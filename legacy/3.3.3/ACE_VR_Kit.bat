@echo off
REM Interface et lancement VR sans elevation. Installation : droits demandes uniquement si necessaires.
start "" powershell -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp06_Scripts\gui.ps1"
