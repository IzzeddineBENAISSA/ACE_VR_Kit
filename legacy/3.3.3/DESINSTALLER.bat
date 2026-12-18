@echo off
REM Desinstallation, retour en arriere et nettoyage. Plus d'options dans ACE_VR_Kit.bat (onglet Desinstallation).
:menu
cls
echo.
echo  ACE VR Kit - desinstallation et nettoyage
echo  -----------------------------------------
echo   1 = Revenir a l'etat d'origine (sauvegarde prise avant la 1re installation par le kit 3.0)
echo   2 = Desinstallation complete (Cheeky, casque Le Dour, reglages ACE de Toolkit ; Toolkit reste installe)
echo   3 = Nettoyer les residus des anciennes versions (en quarantaine reversible)
echo   4 = Voir les sauvegardes et la quarantaine
echo   5 = Vider toute la quarantaine (DEFINITIF)
echo   Q = Quitter
echo.
echo  Tout ce qui est retire part en quarantaine : on peut le remettre avec ACE_VR_Kit.bat.
echo.
choice /c 12345Q /m "Choix"
if errorlevel 6 goto :eof
if errorlevel 5 goto vider
if errorlevel 4 goto voir
if errorlevel 3 goto residus
if errorlevel 2 goto complet
if errorlevel 1 goto origine
:origine
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" -Uninstall Restore -Backup origin
goto menu
:complet
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" -Uninstall Full
goto menu
:residus
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" -Uninstall Residues
goto menu
:voir
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" -ListBackups -NoPause
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" -ListQuarantine
goto menu
:vider
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" -QuarantineEmpty all
goto menu
