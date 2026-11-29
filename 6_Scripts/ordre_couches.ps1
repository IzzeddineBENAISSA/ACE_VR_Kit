# Reinscrit Le Dour puis Cheeky en dernier dans la chaine OpenXR (ordre valide : Toolkit, Le Dour, Cheeky).
# Sans ca, ACE plante au demarrage VR (0xC0000005 a l'adresse 0x0 dans fov_crop appele par Cheeky).
# Le chargeur OpenXR suit l'ordre d'inscription des valeurs du registre : on supprime puis on recree.
# Les couches sont trouvees par leur nom de manifeste, quel que soit leur dossier d'installation.

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

$k = "HKLM:\SOFTWARE\Khronos\OpenXR\1\ApiLayers\Implicit"
function Find([string]$leaf) { @((Get-Item $k).GetValueNames() | Where-Object { (Split-Path $_ -Leaf) -ieq $leaf }) }
$ledour = Find "XR_APILAYER_MLEDOUR_fov_crop.json"
$cheeky = Find "XR_APILAYER_CHEEKY_foveated_dlss.json"
if ($cheeky.Count -ne 1) { Write-Host "ERREUR : $($cheeky.Count) couche(s) Cheeky trouvee(s) au lieu d'une. Lance plutot INSTALLER.bat." -ForegroundColor Red; Read-Host "Entree pour fermer"; exit 1 }
if ($ledour.Count -ne 1) { Write-Host "ERREUR : $($ledour.Count) couche(s) Le Dour trouvee(s) au lieu d'une. Lance plutot INSTALLER.bat." -ForegroundColor Red; Read-Host "Entree pour fermer"; exit 1 }

# Sauvegarde avant modification
reg export "HKLM\SOFTWARE\Khronos\OpenXR\1\ApiLayers\Implicit" "$PSScriptRoot\backup_couches_avant_$(Get-Date -Format yyyyMMdd_HHmmss).reg" /y | Out-Null

foreach ($name in $ledour[0], $cheeky[0]) {
    $val = (Get-Item $k).GetValue($name)
    Remove-ItemProperty -Path $k -Name $name
    New-ItemProperty -Path $k -Name $name -Value $val -PropertyType DWord | Out-Null
}

Write-Host "`nOrdre actuel des couches (haut = cote jeu, bas = cote casque) :" -ForegroundColor Cyan
$i = Get-Item $k
$order = @($i.GetValueNames())
$order | ForEach-Object { "  {0}  (actif={1})" -f $_, $(if ($i.GetValue($_) -eq 0) { 'oui' } else { 'NON' }) }

if ($order.IndexOf($ledour[0]) -lt $order.IndexOf($cheeky[0])) { Write-Host "`nOK : Le Dour est avant Cheeky." -ForegroundColor Green }
else { Write-Host "`nPROBLEME : Le Dour n'est pas avant Cheeky." -ForegroundColor Red }
Read-Host "`nEntree pour fermer"
