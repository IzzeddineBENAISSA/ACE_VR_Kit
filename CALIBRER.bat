@echo off
REM Calibre le crop et la resolution pour le casque branche. A lancer APRES INSTALLER.bat
REM et apres un premier lancement d'ACE en VR jusqu'au menu (ACE ferme ensuite).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" -Calibrate %*
