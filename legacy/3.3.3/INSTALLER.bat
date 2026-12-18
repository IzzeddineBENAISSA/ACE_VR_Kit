@echo off
REM Installe les etapes 0 a 6 (demande les droits administrateur). ACE doit etre ferme.
echo.
echo  ACE VR Kit - installation
echo  -------------------------
echo  Installation propre = nettoyer d'abord les residus des anciennes versions
echo  (anciens chargeurs, restes ReShade/RenoDX/OptiScaler/NLSG, couches OpenXR mortes...).
echo  Tout part en quarantaine reversible.
echo.
choice /c ON /t 20 /d O /m "Installation propre ? (O = oui, N = non ; oui par defaut dans 20 s)"
if errorlevel 2 (set CLEAN=) else (set CLEAN=-Clean)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp06_Scripts\install.ps1" %CLEAN% %*
