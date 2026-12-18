# ACE VR Kit - moteur unique, utilise par les .bat et par l'interface graphique (gui.ps1).
#
# Installation   : (defaut) [-DryRun] [-Clean] [-Modules Cheeky,Dlss,Toolkit,Helmet] [-DlssVersion 310.9.16] [-NrVersion 310.9.16]
#                  [-GpuProfile Auto|RTX5090|RTX5080|RTX4090|Custom [-GpuPercent 66]]
# Controle       : -VerifyOnly
# Calibration    : -Calibrate [-DryRun] [-AngleUp 13.8 -AngleDown 33.39] [-Supersampling 110] ; -CalibPreview (calcul seul)
# Crop           : -Crop Preview|Apply|Adopt|Reset [-CropUp 31 -CropDown 75 -Supersampling 110] [-UpdateActiveProfile]
# Desinstallation: -Uninstall Restore [-Backup origin|<date>|<dossier>] | Full [-RestoreToolkitDll] | Residues [-ItemsFile f.json]
# Inventaires    : -ScanResidues ; -ListBackups ; -ListQuarantine ; -QuarantineRestore <date> ; -QuarantineEmpty <date>|all
# Profils        : -ProfileOp List|Save|Apply|Diff|Delete|Rename|Export|Import [-Name n] [-NewName n] [-Description d] [-WithCheeky] [-Path p]
# Casque virtuel : -HelmetOverlay On|Off (affiche ou masque le casque de pilote Le Dour, effet au prochain lancement d'ACE)
# Commun         : [-AcePath p] [-OutJson f.json] [-NoPause] [-AssumeYes]
# Tests          : [-GpuName "..."] [-HeadsetName "..."] [-CalibLog f.log]
#
# Donnees propres a chaque PC (survivent a la suppression du kit) : %LOCALAPPDATA%\ACE_VR_Kit\
#   state.json, calibration.json, backups\, quarantaine\, profils\, logs\
# Texte volontairement sans accents : PowerShell 5.1 lit les .ps1 sans BOM en ANSI.

param(
    [switch]$DryRun,
    [switch]$Clean,
    [string]$Modules = "",
    [string]$DlssVersion = "",
    [string]$NrVersion = "",
    [string]$GpuProfile = "",
    [int]$GpuPercent = 0,
    [switch]$VerifyOnly,
    [switch]$Calibrate,
    [switch]$CalibPreview,
    [double]$AngleUp = 0,
    [double]$AngleDown = 0,
    [string]$Crop = "",
    [int]$CropUp = 0,
    [int]$CropDown = 0,
    [int]$Supersampling = 0,
    [switch]$UpdateActiveProfile,
    [string]$Uninstall = "",
    [string]$Backup = "",
    [switch]$RestoreToolkitDll,
    [switch]$ScanResidues,
    [string]$ItemsFile = "",
    [switch]$ListBackups,
    [switch]$ListQuarantine,
    [string]$QuarantineRestore = "",
    [string]$QuarantineEmpty = "",
    [string]$ProfileOp = "",
    [string]$Name = "",
    [string]$NewName = "",
    [string]$Description = "",
    [switch]$WithCheeky,
    [string]$Path = "",
    [string]$HelmetOverlay = "",
    [string]$AcePath = "",
    [string]$OutJson = "",
    [switch]$NoPause,
    [switch]$AssumeYes,
    [string]$OrigSid = "",
    [string]$GpuName = "",
    [string]$HeadsetName = "",
    [string]$CalibLog = "",
    [switch]$NoElevate   # test : ne pas demander les droits administrateur (dossiers factices)
)

$ErrorActionPreference = "Stop"
$KitVersion = "3.3.3 (2026-11-02, conservation des reglages F8)"
$KitRoot = Split-Path $PSScriptRoot -Parent
$Stamp = Get-Date -Format "yyyyMMdd_HHmmss"

# --- Operation demandee -----------------------------------------------------------------------
$Op = if ($ProfileOp) { "Profile" } elseif ($HelmetOverlay) { "Helmet" } elseif ($Crop) { "Crop" } elseif ($Uninstall) { "Uninstall" } elseif ($ScanResidues) { "Scan" } elseif ($ListBackups) { "ListBackups" }
      elseif ($ListQuarantine) { "ListQuarantine" } elseif ($QuarantineRestore) { "QRestore" } elseif ($QuarantineEmpty) { "QEmpty" }
      elseif ($CalibPreview) { "CalibPreview" } elseif ($Calibrate) { "Calibrate" } elseif ($VerifyOnly) { "Verify" } else { "Install" }
if ($Uninstall -and $Uninstall -notin "Restore", "Full", "Residues") { Write-Host "Valeur -Uninstall inconnue : $Uninstall (Restore, Full ou Residues)" -ForegroundColor Red; exit 2 }
if ($ProfileOp -and $ProfileOp -notin "List", "Save", "Apply", "Diff", "Delete", "Rename", "Export", "Import") { Write-Host "Valeur -ProfileOp inconnue : $ProfileOp" -ForegroundColor Red; exit 2 }
if ($HelmetOverlay -and $HelmetOverlay -notin "On", "Off") { Write-Host "Valeur -HelmetOverlay inconnue : $HelmetOverlay (On ou Off)" -ForegroundColor Red; exit 2 }
if ($Crop -and $Crop -notin "Preview", "Apply", "Adopt", "Reset") { Write-Host "Valeur -Crop inconnue : $Crop (Preview, Apply, Adopt ou Reset)" -ForegroundColor Red; exit 2 }
$Mode = switch ($Op) {
    "Install"        { if ($DryRun) { "ESSAI A BLANC" } elseif ($Clean) { "INSTALLATION PROPRE" } else { "INSTALLATION" } }
    "Verify"         { "VERIFICATION" }
    "Calibrate"      { if ($DryRun) { "CALIBRATION (ESSAI A BLANC)" } else { "CALIBRATION" } }
    "CalibPreview"   { "APERCU DE CALIBRATION" }
    "Uninstall"      { "DESINSTALLATION ($Uninstall)" + $(if ($DryRun) { " - ESSAI A BLANC" } else { "" }) }
    "Scan"           { "ANALYSE DES RESIDUS" }
    "ListBackups"    { "LISTE DES SAUVEGARDES" }
    "ListQuarantine" { "LISTE DE LA QUARANTAINE" }
    "QRestore"       { "RESTAURATION DE QUARANTAINE" }
    "QEmpty"         { "VIDAGE DE QUARANTAINE" }
    "Profile"        { "PROFILS ($ProfileOp)" }
    "Helmet"         { "CASQUE DE PILOTE VIRTUEL ($HelmetOverlay)" }
    "Crop"           { "CROP ET RESOLUTION ($Crop)" }
}
$NeedsAdmin = (($Op -in "Install", "Uninstall") -and -not $DryRun) -or ($Op -eq "QRestore") -or ($Op -eq "Profile" -and $ProfileOp -eq "Apply")
$Interactive = -not $NoPause

# --- Elevation (operations qui ecrivent dans ACE, Program Files ou HKLM) -----------------------
$me = [Security.Principal.WindowsIdentity]::GetCurrent()
$isAdmin = (New-Object Security.Principal.WindowsPrincipal($me)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($NeedsAdmin -and -not $isAdmin -and -not $NoElevate) {
    $parts = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$PSCommandPath`"", "-OrigSid", $me.User.Value)
    foreach ($k in $PSBoundParameters.Keys) {
        if($k -eq 'OrigSid'){continue}
        $v = $PSBoundParameters[$k]
        if ($v -is [System.Management.Automation.SwitchParameter]) { if ($v.IsPresent) { $parts += "-$k" } }
        else { $parts += "-$k"; $parts += "`"$v`"" }
    }
    try {
        Write-Output 'INFO Installation : demande des droits administrateur ; attente de la fin de cette operation.'
        # GUI jobs use -NoPause and remain hidden; an interactive batch needs its prompts visible.
        $childStyle=if($Interactive){'Normal'}else{'Hidden'}
        $child=Start-Process powershell -Verb RunAs -WindowStyle $childStyle -ArgumentList ($parts -join " ") -Wait -PassThru
        if($OutJson -and (Test-Path -LiteralPath $OutJson)){
            $report=[IO.File]::ReadAllText($OutJson)|ConvertFrom-Json
            if($report.log -and (Test-Path -LiteralPath $report.log)){Get-Content -LiteralPath $report.log}
        }
        exit $child.ExitCode
    } catch {
        $message='Operation administrateur non executee : '+$_.Exception.Message
        Write-Output ('ERREUR : '+$message)
        if($OutJson){[IO.Directory]::CreateDirectory((Split-Path $OutJson))|Out-Null;[IO.File]::WriteAllText($OutJson,(@{ok=$false;error=$message}|ConvertTo-Json),(New-Object Text.UTF8Encoding($false)))}
        exit 1
    }
}
if ($OrigSid -and $OrigSid -ne $me.User.Value) {
    Write-Host "ERREUR : la session administrateur n'est pas le meme compte Windows que l'utilisateur." -ForegroundColor Red
    Write-Host "Le registre HKCU et %LOCALAPPDATA% seraient ecrits pour le mauvais compte. Lance le kit depuis un compte administrateur." -ForegroundColor Red
    if ($Interactive) { Read-Host "Entree pour fermer" }; exit 1
}

# --- Donnees du PC, journal, sortie JSON -------------------------------------------------------
$DataDir    = Join-Path $env:LOCALAPPDATA "ACE_VR_Kit"
$StateFile  = Join-Path $DataDir "state.json"
$CalibFile  = Join-Path $DataDir "calibration.json"
$BackupRoot = Join-Path $DataDir "backups"
$QuarRoot   = Join-Path $DataDir "quarantaine"
$ProfDir    = Join-Path $DataDir "profils"
$LogDir     = Join-Path $DataDir "logs"
New-Item -ItemType Directory -Force $DataDir, $BackupRoot, $QuarRoot, $ProfDir, $LogDir | Out-Null
$LogFile = Join-Path $LogDir "kit_$Stamp.log"
$script:Events = New-Object System.Collections.ArrayList

function Log([string]$msg, [string]$color = "Gray") {
    $line = "{0}  {1}" -f (Get-Date -Format "HH:mm:ss"), $msg
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
    Write-Host $msg -ForegroundColor $color
    $t = $msg.Trim()
    $level = if ($t -match '^(OK|ATTENTION|ECHEC|ECART|INFO|QUARANTAINE)\b') { $Matches[1] } else { "" }
    if ($level) { [void]$script:Events.Add([ordered]@{ level = $level; text = $t }) }
}
function Write-Result($result) {
    if (-not $OutJson) { return }
    $o = [ordered]@{ kitVersion = $KitVersion; mode = $Mode; log = $LogFile; events = @($script:Events) }
    if ($result) { foreach ($k in $result.Keys) { $o[$k] = $result[$k] } }
    # Le casque ne depend ni d'ACE ni de l'integrite du kit : son etat est renvoye meme si le controle echoue.
    if ($Op -eq "Verify" -and -not $o.Contains("helmet")) { try { $o["helmet"] = Get-HelmetState } catch {} }
    $o | ConvertTo-Json -Depth 10 | Set-Content -Path $OutJson -Encoding UTF8
}
function End-Script([int]$code = 0, $result = $null) {
    if ($null -eq $result) { $result = [ordered]@{} }
    if (-not $result.Contains("ok")) { $result["ok"] = ($code -eq 0) }
    Write-Result $result
    if ($Interactive) { Read-Host "`nEntree pour fermer" }
    exit $code
}
function Fail([string]$msg) {
    Log "ECHEC : $msg" "Red"
    Log "Operation arretee. Journal : $LogFile" "Red"
    try {
        $desk = Join-Path ([Environment]::GetFolderPath("Desktop")) "ACE_VR_Kit_ERREUR_$Stamp.log"
        Copy-Item $LogFile $desk -Force
        Write-Host "Copie du journal sur le Bureau : $desk" -ForegroundColor Red
    } catch {}
    End-Script 1 ([ordered]@{ ok = $false; error = $msg })
}
function Confirm-Action([string]$question) {
    if ($AssumeYes -or -not $Interactive) { return $true }
    return ((Read-Host "$question (o/n)") -eq "o")
}

# --- Utilitaires ------------------------------------------------------------------------------
function KitFile([string]$rel) { Join-Path $KitRoot $rel }
function Hash([string]$p) { if (Test-Path -LiteralPath $p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash } else { "" } }
function SameFile([string]$a, [string]$b) { (Test-Path -LiteralPath $a) -and (Test-Path -LiteralPath $b) -and ((Hash $a) -eq (Hash $b)) }
function Company([string]$p) { try { $c = (Get-Item -LiteralPath $p).VersionInfo.CompanyName } catch { $c = "" }; if ($c) { $c } else { "editeur inconnu" } }
function FileId([string]$p) {
    try { $i = Get-Item -LiteralPath $p; "{0}, version '{1}', {2} octets, sha256 {3}" -f (Company $p), $i.VersionInfo.FileVersion, $i.Length, (Hash $p).Substring(0, 16) } catch { "illisible" }
}
# Les chargeurs Cheeky (dxgi.dll / version.dll) contiennent la chaine "CheekyFoveatedDLSS" ; ceux des autres mods non.
function Is-CheekyLoader([string]$p) {
    if (-not (Test-Path -LiteralPath $p)) { return $false }
    try { return ([Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($p)) -match 'CheekyFoveatedDLSS') } catch { return $false }
}
function Read-Json([string]$p) { if (Test-Path -LiteralPath $p) { try { Get-Content -LiteralPath $p -Raw | ConvertFrom-Json } catch { $null } } else { $null } }
# UTF-8 SANS BOM : Le Dour (et d'autres lecteurs JSON en C++) refusent un fichier qui commence par un BOM.
function Write-Json($obj, [string]$p) { New-Item -ItemType Directory -Force (Split-Path $p) | Out-Null; [IO.File]::WriteAllText($p, ($obj | ConvertTo-Json -Depth 10), (New-Object System.Text.UTF8Encoding($false))) }
function To-Hashtable($o) { $h = [ordered]@{}; if ($o) { foreach ($pr in $o.PSObject.Properties) { $h[$pr.Name] = $pr.Value } }; $h }
function Get-State { To-Hashtable (Read-Json $StateFile) }
function Save-State($s) { Write-Json $s $StateFile }
function Dir-Size([string]$p) { if (Test-Path -LiteralPath $p) { [int64](Get-ChildItem -LiteralPath $p -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum } else { 0 } }

$State = Get-State
$qvMutation = ($Op -in 'Install','Calibrate','Uninstall','QRestore','QEmpty','Helmet') -or ($Op -eq 'Crop' -and $Crop -ne 'Preview') -or ($Op -eq 'Profile' -and $ProfileOp -eq 'Apply')
if ($qvMutation -and -not $DryRun -and (Test-Path (Join-Path $DataDir 'quadview\active-session.json'))) {
    Fail 'Une session QuadView utilise les modules ou attend sa restauration. Fermer ACE puis utiliser Restaurer apres interruption dans la page QuadView.'
}
$LayerKeys   = @("HKLM:\SOFTWARE\Khronos\OpenXR\1\ApiLayers\Implicit", "HKCU:\SOFTWARE\Khronos\OpenXR\1\ApiLayers\Implicit")
$CheekyLeaf  = "XR_APILAYER_CHEEKY_foveated_dlss.json"
$LeDourLeaf  = "XR_APILAYER_MLEDOUR_fov_crop.json"
$ToolkitLeaf = "XR_APILAYER_MBUCCHIA_toolkit.json"
$LeDourCfg   = Join-Path $env:LOCALAPPDATA "XR_APILAYER_MLEDOUR_fov_crop"
$TkRegKey    = "HKCU:\Software\OpenXR_Toolkit\AcEvo"
$TkRegPath   = "HKCU\Software\OpenXR_Toolkit\AcEvo"
$VcMinVersion = [version]"14.44"
$UninstallPaths = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*", "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*")
$AllModules = @("Cheeky", "Dlss", "Toolkit", "Helmet")

function Get-Uninstall([string]$displayPattern) {
    Get-ItemProperty $UninstallPaths -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -and $_.DisplayName -match $displayPattern } | Select-Object -First 1
}
function Run-Installer([string]$exe, [string[]]$argList, [int[]]$okCodes = @(0, 3010)) {
    Log "    lance : $(Split-Path $exe -Leaf) $($argList -join ' ')"
    $p = Start-Process $exe -ArgumentList $argList -Wait -PassThru
    if ($okCodes -notcontains $p.ExitCode) { Fail "$(Split-Path $exe -Leaf) a renvoye le code $($p.ExitCode)" }
    if ($p.ExitCode -eq 3010) { Log "    INFO un redemarrage de Windows sera necessaire" "Yellow" }
    $p.ExitCode
}
# Desinstallation silencieuse d'un programme (installateurs Inno Setup : Cheeky, Le Dour, NLSG).
function Run-Uninstall([string]$displayPattern, [string]$label) {
    $u = Get-Uninstall $displayPattern
    if (-not $u) { Log "    $label : deja desinstalle"; return }
    $cmd = $u.UninstallString
    if ($cmd -match '^"([^"]+)"\s*(.*)$') { $exe = $Matches[1]; $rest = $Matches[2] } else { $exe = $cmd; $rest = "" }
    $args2 = @()
    if ($rest) { $args2 += $rest }
    if ($exe -match 'unins\d+\.exe$') { $args2 += "/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART" }
    Log "    desinstallation de $label : $exe $($args2 -join ' ')"
    $p = Start-Process $exe -ArgumentList $args2 -Wait -PassThru
    if ($p.ExitCode -ne 0) { Log "    ATTENTION desinstalleur de $label : code $($p.ExitCode)" "Yellow" }
}
function Vc-Version {
    $f = Join-Path $env:windir "System32\msvcp140.dll"
    foreach ($n in "vcruntime140.dll", "vcruntime140_1.dll", "msvcp140.dll") { if (-not (Test-Path (Join-Path $env:windir "System32\$n"))) { return $null } }
    $v = (Get-Item $f).VersionInfo
    [version]("{0}.{1}.{2}" -f $v.FileMajorPart, $v.FileMinorPart, $v.FileBuildPart)
}

# --- Couches OpenXR ---------------------------------------------------------------------------
function Get-LayerEntries {
    $r = @()
    foreach ($k in $LayerKeys) {
        $item = Get-Item $k -ErrorAction SilentlyContinue
        if (-not $item) { continue }
        $i = 0
        foreach ($n in $item.GetValueNames()) {
            $r += [pscustomobject]@{ Key = $k; Name = $n; Leaf = (Split-Path $n -Leaf); Value = $item.GetValue($n); Index = $i; Machine = ($k -like "HKLM*") }
            $i++
        }
    }
    $r
}
# Chemin attendu du manifeste d'une couche : dossier d'installation reel (entree de desinstallation), sinon dossier par defaut.
function Expected-LayerJson([string]$displayName, [string]$defaultDir, [string]$leaf) {
    $u = Get-Uninstall ("^" + [regex]::Escape($displayName) + "$")
    $dir = if ($u -and $u.InstallLocation) { $u.InstallLocation.TrimEnd('\') } else { Join-Path $env:ProgramFiles $defaultDir }
    Join-Path $dir $leaf
}
function CheekyJson  { Expected-LayerJson "Cheeky OpenXR Support" "CheekyFoveatedDLSS\OpenXR" $CheekyLeaf }
function LeDourJson  { Expected-LayerJson "XR_APILAYER_MLEDOUR_fov_crop" "OpenXR-Layer-fov-crop" $LeDourLeaf }
function ToolkitJson {
    $e = @(Get-LayerEntries | Where-Object { $_.Machine -and $_.Leaf -ieq $ToolkitLeaf } | Select-Object -First 1)
    if ($e.Count) { $e[0].Name } else { Join-Path $env:ProgramFiles "OpenXR-Toolkit\$ToolkitLeaf" }
}
function ToolkitDll { Join-Path (Split-Path (ToolkitJson)) "XR_APILAYER_MBUCCHIA_toolkit.dll" }
function Layer-Entry([string]$json) { @(Get-LayerEntries | Where-Object { $_.Machine -and $_.Name -ieq $json }) | Select-Object -First 1 }
function Layer-Problems([string]$label, [string]$json, [string]$dllName) {
    $p = @()
    $e = Layer-Entry $json
    if (-not (Test-Path $json)) { $p += "$label : manifeste absent a l'emplacement attendu $json" }
    if (-not (Test-Path (Join-Path (Split-Path $json) $dllName))) { $p += "$label : $dllName absent dans $(Split-Path $json)" }
    if (-not $e) { $p += "$label : couche non inscrite dans le registre ($json)" }
    elseif ($e.Value -ne 0) { $p += "$label : couche inscrite mais desactivee (valeur $($e.Value))" }
    $p
}
function Enable-Layer([string]$json) {
    $e = Layer-Entry $json
    if ($e -and $e.Value -ne 0) { Set-ItemProperty -Path $e.Key -Name $e.Name -Value 0; Log "    couche reactivee : $json" }
}
# Couches Cheeky en double ou obsoletes (autre dossier, HKCU, anciennes versions) actives.
function Stale-CheekyLayers {
    $good = CheekyJson
    @(Get-LayerEntries | Where-Object { $_.Name -match 'cheeky' -and $_.Value -eq 0 -and -not ($_.Machine -and $_.Name -ieq $good) })
}
# Reecrit une cle de couches dans l'ordre voulu (le chargeur OpenXR suit l'ordre d'inscription).
function Rebuild-LayerKey([string]$key, $desired) {
    $item = Get-Item $key -ErrorAction SilentlyContinue
    if (-not $item) { New-Item -Path $key -Force | Out-Null; $item = Get-Item $key }
    $current = [ordered]@{}
    foreach ($n in $item.GetValueNames()) { $current[$n] = $item.GetValue($n) }
    $final = New-Object System.Collections.ArrayList
    $seen = @{}
    foreach ($d in $desired) { if ((Test-Path -LiteralPath $d.name) -and -not $seen.ContainsKey($d.name.ToLower())) { [void]$final.Add(@($d.name, [int]$d.value)); $seen[$d.name.ToLower()] = 1 } }
    foreach ($n in $current.Keys) { if (-not $seen.ContainsKey($n.ToLower())) { [void]$final.Add(@($n, [int]$current[$n])); $seen[$n.ToLower()] = 1 } }
    foreach ($n in @($current.Keys)) { Remove-ItemProperty -Path $key -Name $n }
    foreach ($f in $final) { New-ItemProperty -Path $key -Name $f[0] -Value $f[1] -PropertyType DWord | Out-Null }
}

# --- Quarantaine reversible --------------------------------------------------------------------
$script:QSession = $null
function Get-QSession {
    if (-not $script:QSession) {
        $d = Join-Path $QuarRoot $Stamp
        New-Item -ItemType Directory -Force "$d\files", "$d\reg" | Out-Null
        $script:QSession = @{ Dir = $d; Manifest = (Join-Path $d "manifest.json"); Items = (New-Object System.Collections.ArrayList) }
    }
    $script:QSession
}
function Save-QManifest {
    $q = Get-QSession
    Write-Json ([ordered]@{ stamp = $Stamp; kitVersion = $KitVersion; created = (Get-Date -Format "yyyy-MM-dd HH:mm"); operation = $Mode; restored = $false; items = @($q.Items) }) $q.Manifest
}
function Move-Any([string]$src, [string]$dst) {
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    if ((Get-Item -LiteralPath $src -Force).PSIsContainer) { Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force; Remove-Item -LiteralPath $src -Recurse -Force }
    else { Move-Item -LiteralPath $src -Destination $dst -Force }
}
function Quarantine-Path([string]$p, [string]$reason) {
    if (-not (Test-Path -LiteralPath $p)) { return }
    $q = Get-QSession
    $dst = Join-Path "$($q.Dir)\files" (($p -replace ':', '') -replace '^\\+', '')
    if (Test-Path -LiteralPath $dst) { $dst = "$dst.$(Get-Random)" }
    $isDir = (Get-Item -LiteralPath $p -Force).PSIsContainer
    $size = if ($isDir) { Dir-Size $p } else { (Get-Item -LiteralPath $p -Force).Length }
    Move-Any $p $dst
    [void]$q.Items.Add([ordered]@{ kind = $(if ($isDir) { "dir" } else { "file" }); original = $p; stored = $dst; reason = $reason; size = [int64]$size })
    Save-QManifest
    Log ("    QUARANTAINE {0} ({1:N1} Mo) : {2}" -f $p, ($size / 1MB), $reason) "Yellow"
}
function Quarantine-RegValue([string]$key, [string]$valueName, [string]$reason) {
    $item = Get-Item $key -ErrorAction SilentlyContinue
    if (-not $item -or (@($item.GetValueNames()) -notcontains $valueName)) { return }
    $q = Get-QSession
    [void]$q.Items.Add([ordered]@{ kind = "regvalue"; key = $key; name = $valueName; valueKind = $item.GetValueKind($valueName).ToString(); data = $item.GetValue($valueName); reason = $reason })
    Remove-ItemProperty -Path $key -Name $valueName
    Save-QManifest
    Log "    QUARANTAINE registre $key -> $valueName : $reason" "Yellow"
}
function Quarantine-RegKey([string]$psKey, [string]$regPath, [string]$reason) {
    if (-not (Test-Path $psKey)) { return }
    $q = Get-QSession
    $f = Join-Path "$($q.Dir)\reg" ("cle_{0}.reg" -f ($q.Items.Count + 1))
    Invoke-Reg @("export", $regPath, $f, "/y") "sauvegarde avant quarantaine" | Out-Null
    Remove-Item -Path $psKey -Recurse -Force
    [void]$q.Items.Add([ordered]@{ kind = "regkey"; key = $psKey; regPath = $regPath; file = $f; reason = $reason })
    Save-QManifest
    Log "    QUARANTAINE cle de registre $regPath : $reason" "Yellow"
}
# reg.exe ecrit "L'operation a reussi" sur la sortie d'erreur : on capture ses sorties et on ne les montre qu'en cas d'echec.
function Invoke-Reg([string[]]$regArgs, [string]$what) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "reg.exe"; $psi.Arguments = ($regArgs | ForEach-Object { if ($_ -match '\s') { "`"$_`"" } else { $_ } }) -join " "
    $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $oem = [Text.Encoding]::GetEncoding([Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage); $psi.StandardOutputEncoding = $oem; $psi.StandardErrorEncoding = $oem
    $p = [Diagnostics.Process]::Start($psi)
    $out = $p.StandardOutput.ReadToEnd(); $err = $p.StandardError.ReadToEnd(); $p.WaitForExit()
    if ($p.ExitCode -ne 0) { Log ("    ATTENTION reg.exe {0} ({1}) : code {2} {3}" -f $regArgs[0], $what, $p.ExitCode, (($out + " " + $err) -replace '\s+', ' ').Trim()) "Yellow" }
    $p.ExitCode
}function Put-Aside([string]$p, [string]$why) { Quarantine-Path $p $why }

# --- Verifications de depart (selon l'operation) ----------------------------------------------
function Check-Integrity {
    $shaFile = KitFile "SHA256.txt"
    if (-not (Test-Path $shaFile)) { Fail "SHA256.txt absent du kit (le kit est-il bien extrait du zip ?)" }
    $bad = @()
    foreach ($l in Get-Content $shaFile) {
        if ($l -match '^([0-9A-F]{64})\s+(\d+)\s+(.+)$') {
            $rel = $Matches[3].Trim()
            if ($rel -like "*.md") { continue }
            if (-not (Test-Path (KitFile $rel))) { $bad += "$rel (ABSENT)" }
            elseif ((Hash (KitFile $rel)) -ne $Matches[1]) { $bad += "$rel (modifie)" }
        }
    }
    if ($bad.Count) {
        $msg = "fichiers du kit modifies ou manquants : " + ($bad -join ", ")
        if ($bad -match 'ABSENT') { $msg += ". Fichier absent apres extraction du zip = $AvHint" }
        Fail $msg
    }
    Log "OK  integrite du kit (SHA256)" "Green"
    if ($Op -eq "Install" -and -not $DryRun) {
        Get-ChildItem $KitRoot -Recurse -File | Unblock-File -ErrorAction SilentlyContinue
        Log "OK  fichiers du kit debloques (marque Internet retiree)" "Green"
    }
}
function Find-AcePath {
    $steam = (Get-ItemProperty "HKCU:\Software\Valve\Steam" -ErrorAction SilentlyContinue).SteamPath
    if (-not $steam) { $steam = (Get-ItemProperty "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam" -ErrorAction SilentlyContinue).InstallPath }
    if (-not $steam) { return $null }
    $libs = @($steam -replace '/', '\')
    $vdf = Join-Path $libs[0] "steamapps\libraryfolders.vdf"
    if (Test-Path $vdf) {
        foreach ($m in [regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"')) { $libs += ($m.Groups[1].Value -replace '\\\\', '\') }
    }
    foreach ($lib in ($libs | Select-Object -Unique)) {
        $acf = Join-Path $lib "steamapps\appmanifest_3058630.acf"
        if (Test-Path $acf) {
            $dir = [regex]::Match((Get-Content $acf -Raw), '"installdir"\s+"([^"]+)"').Groups[1].Value
            $p = Join-Path $lib "steamapps\common\$dir"
            if (Test-Path (Join-Path $p "AssettoCorsaEVO.exe")) { return $p }
        }
    }
    return $null
}
function Resolve-AcePath([switch]$Optional) {
    $p = $AcePath
    if (-not $p -and $State.acePath -and (Test-Path (Join-Path $State.acePath "AssettoCorsaEVO.exe"))) { $p = $State.acePath }
    if (-not $p) { $p = Find-AcePath }
    if (-not $p -or -not (Test-Path (Join-Path $p "AssettoCorsaEVO.exe"))) {
        if ($Optional) { Log "INFO dossier ACE introuvable" "Yellow"; return $null }
        if ($Interactive -and $Op -eq "Install" -and -not $DryRun) {
            $p = (Read-Host "Dossier ACE introuvable. Colle le chemin du dossier qui contient AssettoCorsaEVO.exe").Trim('"', ' ')
        }
        if (-not $p -or -not (Test-Path (Join-Path $p "AssettoCorsaEVO.exe"))) { Fail "dossier ACE introuvable (choisir le dossier qui contient AssettoCorsaEVO.exe, ou -AcePath)" }
    }
    Log "OK  dossier ACE : $p" "Green"
    $p
}
function Check-AceClosed([switch]$InfoOnly) {
    if (Get-Process -Name "AssettoCorsaEVO" -ErrorAction SilentlyContinue) {
        if ($InfoOnly) { Log "INFO ACE est ouvert (sans consequence pour une verification)" "Yellow" }
        else { Fail "ACE est ouvert : le fermer puis relancer" }
    } else { Log "OK  ACE est ferme" "Green" }
}
function Check-Runtime {
    $rt = (Get-ItemProperty "HKLM:\SOFTWARE\Khronos\OpenXR\1" -ErrorAction SilentlyContinue).ActiveRuntime
    if ($rt -match 'PiOpenXR|Pimax') { Log "OK  runtime OpenXR : $rt" "Green" }
    else {
        Log "ATTENTION runtime OpenXR actif : '$rt' (attendu : Pimax). Activer Pimax OpenXR dans Pimax Play." "Yellow"
        if ($Op -eq "Install" -and -not $DryRun -and -not (Confirm-Action "Continuer quand meme ?")) { Fail "runtime OpenXR non Pimax" }
    }
    $rt
}
function Detect-Headset {
    $h = ""
    if ($HeadsetName) { $h = $HeadsetName; Log "INFO casque simule par -HeadsetName : $HeadsetName" "Yellow" }
    else { try { $h = (Get-PnpDevice -PresentOnly -Class MEDIA -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match 'VID_34A4' } | Select-Object -First 1).FriendlyName } catch {} }
    # Le nom USB peut n'etre que "Pimax" (Crystal Light, 3e PC le 17/10) : le journal Le Dour donne le modele
    # annonce par le runtime OpenXR au dernier lancement d'ACE. On le garde s'il est compatible avec le nom USB.
    $script:HeadsetModel = $h
    $lg = Join-Path $LeDourCfg "acevo.log"
    if ($h -and -not $HeadsetName -and (Test-Path $lg)) {
        $s = Select-String -LiteralPath $lg -Pattern 'Using OpenXR system: (.+)$' | Select-Object -Last 1
        if ($s) {
            $xr = $s.Matches[0].Groups[1].Value.Trim(); $short = ($h -replace '^Pimax\s*', '').Trim()
            if (-not $short -or $xr -match [regex]::Escape($short)) { $script:HeadsetModel = $xr }
        }
    }
    # L'avertissement "a calibrer" est donne plus loin, seulement si aucune mesure ne correspond a ce casque.
    if (-not $h) { Log "ATTENTION casque Pimax non detecte (branche et allume ?). Valeurs Dream Air par defaut, ou mesure existante." "Yellow" }
    else { Log ("OK  casque : {0}{1}" -f $script:HeadsetModel, $(if ($script:HeadsetModel -ne $h) { " (nom USB : $h)" } else { "" })) "Green" }
    $h
}
# Antivirus tiers : sur le PC de reference, Kaspersky supprime le version.dll de Cheeky des son extraction.
$ThirdPartyAv = @()
try { $ThirdPartyAv = @(Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction Stop | Where-Object { $_.displayName -notmatch 'Defender' } | ForEach-Object { $_.displayName }) } catch {}
$MissingHint = if ($Op -eq "Verify") { "non installe, ou supprime par l'antivirus" } else { "" }
$AvHint = if ($ThirdPartyAv.Count) { "probablement supprime par l'antivirus ($($ThirdPartyAv -join ', ')) : ajouter une exclusion pour le dossier ACE et le dossier du kit, puis relancer" } else { "probablement supprime par l'antivirus (Windows Defender ?) : ajouter une exclusion pour le dossier ACE et le dossier du kit, puis relancer" }
function Check-Av {
    if ($ThirdPartyAv.Count) { Log "ATTENTION antivirus tiers actif : $($ThirdPartyAv -join ', '). Il peut supprimer les DLL de Cheeky ou les DLL non signees. En cas d'echec sur un fichier absent : exclusion du dossier ACE et du dossier du kit." "Yellow" }
    else { Log "OK  pas d'antivirus tiers detecte" "Green" }
}

# --- Carte graphique -> profil -----------------------------------------------------------------
# Facteur par cote applique au supersampling de reference RTX 5090 (le cout GPU suit le nombre de pixels).
# 5090 = 152 % d'une 5080 en 4K (TechPowerUp, via TechFuelHQ) ; la 4090 recoit le profil 5080 (prudent).
$GpuTable = [ordered]@{
    "RTX5090" = @{ Label = "RTX 5090 (reference)"; Factor = 1.0 }
    "RTX5080" = @{ Label = "RTX 5080"; Factor = [math]::Sqrt(1 / 1.52) }
    "RTX4090" = @{ Label = "RTX 4090 (profil 5080)"; Factor = [math]::Sqrt(1 / 1.52) }
}
function Resolve-Gpu {
    $gpus = @()
    if ($GpuName) { $gpus = @($GpuName); Log "INFO carte simulee par -GpuName : $GpuName" "Yellow" }
    else {
        try { $gpus = @(& nvidia-smi --query-gpu=name --format=csv,noheader 2>$null) } catch {}
        if (-not $gpus) { try { $gpus = @(Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name }) } catch {} }
    }
    $gpus = @($gpus | Where-Object { $_ } | ForEach-Object { $_.Trim() })
    $rtx = @($gpus | Where-Object { $_ -match 'NVIDIA' -and $_ -match 'RTX' })
    if (-not $rtx.Count) { Fail ("aucune carte NVIDIA RTX detectee (" + ($gpus -join ", ") + ") : Cheeky et le DLSS exigent une carte NVIDIA RTX") }
    $detected = $rtx[0]
    $choice = if ($GpuProfile) { $GpuProfile } elseif ($State.gpuChoice) { $State.gpuChoice } else { "Auto" }
    $pct = if ($GpuPercent) { $GpuPercent } elseif ($State.gpuPercent) { [int]$State.gpuPercent } else { 66 }
    if ($choice -eq "Custom") {
        if ($pct -lt 10 -or $pct -gt 150) { Fail "pourcentage de carte personnalise invalide : $pct (10 a 150)" }
        $g = @{ Name = "Custom"; Label = "Personnalise ($pct % des pixels de la 5090)"; Factor = [math]::Sqrt($pct / 100); Percent = $pct; Detected = $detected; Source = "manuel" }
    } elseif ($choice -ne "Auto" -and $GpuTable.Contains($choice)) {
        $g = @{ Name = $choice; Label = $GpuTable[$choice].Label; Factor = $GpuTable[$choice].Factor; Percent = $null; Detected = $detected; Source = "manuel" }
    } else {
        $n = if ($detected -match '5090') { "RTX5090" } elseif ($detected -match '5080') { "RTX5080" } elseif ($detected -match '4090') { "RTX4090" } else { "" }
        if ($n) { $g = @{ Name = $n; Label = $GpuTable[$n].Label; Factor = $GpuTable[$n].Factor; Percent = $null; Detected = $detected; Source = "auto" } }
        else {
            $g = @{ Name = "RTX5080"; Label = $GpuTable["RTX5080"].Label + " (par defaut)"; Factor = $GpuTable["RTX5080"].Factor; Percent = $null; Detected = $detected; Source = "auto (carte non prevue)" }
            Log "ATTENTION carte non prevue : $detected -> profil RTX5080 applique par defaut (choix manuel possible)" "Yellow"
        }
    }
    Log ("OK  carte : {0} -> profil {1} ({2}, facteur {3:N3} par cote)" -f $detected, $g.Label, $g.Source, $g.Factor) "Green"
    $g
}

# --- Crop et resolution : reference, mesure du casque, formule PrimaShock -----------------------
# Reference validee le 17/10 (Dream Air mesure a 0,777 rad en haut et en bas, RTX 5090) : crop Toolkit 31/75,
# regle a la main en jeu pour s'arreter au bord du casque Le Dour (plus aucun pixel calcule derriere), et
# supersampling PrimaShock 110 % -> 5709x2430 par oeil.
# Toolkit (mode avance) multiplie l'ANGLE par fov_up/100 (code source d'OpenXR Toolkit) : sur tout autre casque
# on garde les MEMES ANGLES ABSOLUS (13,8 deg en haut, 33,4 deg en bas), la visiere Le Dour etant a angle fixe.
$RefCropUp = 31; $RefCropDown = 75; $RefSs = 110
$DreamAir = [ordered]@{ headset = "Pimax Dream Air"; native_width = 5190; native_height = 4168; angle_up_rad = 0.777; angle_down_rad = 0.777 }
$Deg = 180 / [math]::PI
$DefaultAngleUp   = $RefCropUp / 100 * $DreamAir.angle_up_rad * $Deg
$DefaultAngleDown = $RefCropDown / 100 * $DreamAir.angle_down_rad * $Deg
function Round-Half([double]$x) { [int][math]::Round($x, [MidpointRounding]::AwayFromZero) }
# Formule du "performance crop" de PrimaShock, retrouvee sur deux sessions ACE du 17/10 (SS 130 % -> 6747x2872,
# SS 110 % -> 5709x2430) : largeur = native x SS ; hauteur = native x (haut + bas) / 200 x SS.
function Crop-Resolution([int]$nw, [int]$nh, [int]$up, [int]$down, [double]$ss) {
    @{ w = (Round-Half ($nw * $ss / 100)); h = (Round-Half ($nh * ($up + $down) / 200 * $ss / 100)) }
}
# Le cout GPU suit le nombre de pixels : la carte fixe le supersampling par defaut (5090 = 110 %, 5080 = 89 %).
function Default-Ss($gpu) { Round-Half ($RefSs * $gpu.Factor) }
function Angle-Fov([double]$keptDeg, [double]$headsetRad) { [math]::Min(100, (Round-Half (100 * ($keptDeg / $Deg) / $headsetRad))) }
function Get-Calibration { Read-Json $CalibFile }
function Profile-File([string]$n) { Join-Path $ProfDir ((($n -replace '[\\/:*?"<>|]', '_').Trim()) + ".json") }
# Mesure du casque (calibration.json) si elle correspond au casque branche, sinon valeurs du Dream Air.
function Get-Measurement([string]$headset) {
    $c = Get-Calibration
    if ($c -and $headset -and $c.headset_usb -and ($c.headset_usb -ne $headset)) {
        Log "ATTENTION mesure faite pour '$($c.headset)', casque branche '$headset' : mesure ignoree, mesurer ce casque (onglet Crop et resolution)" "Yellow"
        $c = $null
    }
    if ($c -and $c.native_width -and $c.angle_up_rad) {
        # Mesure du kit 3.0 (sans "format") : ses angles gardes etaient l'ancienne reference 30,5/34,5 -> nouvelle reference.
        $new = ([int]$c.format -ge 2)
        if (-not $new) { Log "INFO mesure du casque faite par le kit 3.0 : angles gardes remis a la reference du 17/10 (13,8 / 33,4 deg)" }
        return [ordered]@{ headset = $c.headset; native_width = [int]$c.native_width; native_height = [int]$c.native_height
            angle_up_rad = [double]$c.angle_up_rad; angle_down_rad = [double]$c.angle_down_rad; date = $c.date; measured = $true
            kept_up_deg = $(if ($new -and $c.kept_up_deg) { [double]$c.kept_up_deg } else { $DefaultAngleUp })
            kept_down_deg = $(if ($new -and $c.kept_down_deg) { [double]$c.kept_down_deg } else { $DefaultAngleDown }) }
    }
    $m = [ordered]@{}; foreach ($k in $DreamAir.Keys) { $m[$k] = $DreamAir[$k] }
    $m.date = ""; $m.measured = $false; $m.kept_up_deg = $DefaultAngleUp; $m.kept_down_deg = $DefaultAngleDown
    $m
}
# Valeurs Toolkit attendues : profil actif, sinon reglage manuel du crop, sinon calcul (mesure ou Dream Air).
function Get-Expected($gpu, [string]$headset) {
    $m = Get-Measurement $headset
    if ($State.activeProfile) {
        $p = Read-Json (Profile-File $State.activeProfile)
        if ($p -and $p.toolkit) {
            $ss = if ($p.toolkit.performance_crop_supersampling) { [int]$p.toolkit.performance_crop_supersampling.value } else { $null }
            return @{ fov_up = [int]$p.toolkit.fov_up.value; fov_down = [int]$p.toolkit.fov_down.value; w = [int]$p.toolkit.resolution_width.value; h = [int]$p.toolkit.resolution_height.value
                ss = $ss; source = "profil '$($State.activeProfile)'"; profile = $p; calibrated = $m.measured; manual = $false; m = $m }
        }
        Log "ATTENTION profil actif '$($State.activeProfile)' introuvable : valeurs calculees utilisees" "Yellow"
    }
    $cc = $State.crop
    if ($cc -and $cc.headset -and ($cc.headset -ne $m.headset)) { Log "ATTENTION reglage manuel du crop fait pour '$($cc.headset)', casque mesure '$($m.headset)' : ignore" "Yellow"; $cc = $null }
    if ($cc) {
        $r = if ($cc.width -and $cc.height) { @{ w = [int]$cc.width; h = [int]$cc.height } } else { Crop-Resolution $m.native_width $m.native_height ([int]$cc.up) ([int]$cc.down) ([int]$cc.ss) }
        return @{ fov_up = [int]$cc.up; fov_down = [int]$cc.down; ss = [int]$cc.ss; w = $r.w; h = $r.h; source = "reglage manuel du $($cc.date)"; profile = $null; calibrated = $m.measured; manual = $true; m = $m }
    }
    $up = Angle-Fov $m.kept_up_deg $m.angle_up_rad; $down = Angle-Fov $m.kept_down_deg $m.angle_down_rad; $ss = Default-Ss $gpu
    $r = Crop-Resolution $m.native_width $m.native_height $up $down $ss
    $src = if ($m.measured) { "mesure $($m.headset) du $($m.date)" } else { "reference Dream Air du kit" }
    @{ fov_up = $up; fov_down = $down; ss = $ss; w = $r.w; h = $r.h; source = $src; profile = $null; calibrated = $m.measured; manual = $false; m = $m }
}
function Apply-ToolkitValues($e) {
    if (-not (Test-Path $TkRegKey)) { New-Item -Path $TkRegKey -Force | Out-Null }
    $vals = @(@("fov_type", 1), @("fov_up", $e.fov_up), @("fov_down", $e.fov_down), @("override_resolution", 1), @("resolution_width", $e.w), @("resolution_height", $e.h))
    # Cles PrimaShock : son menu en jeu recalcule la resolution a partir de la resolution native et du supersampling.
    if ($e.ss) { $vals += , @("performance_crop_supersampling", $e.ss) }
    if ($e.m) { $vals += , @("performance_crop_native_width", $e.m.native_width); $vals += , @("performance_crop_native_height", $e.m.native_height) }
    foreach ($kv in $vals) { Set-ItemProperty -Path $TkRegKey -Name $kv[0] -Value ([int]$kv[1]) -Type DWord }
}
# Met a jour les seules valeurs de crop d'un profil (le reste du profil, Cheeky compris, ne bouge pas).
function Update-ProfileCrop([string]$n, $e) {
    $f = Profile-File $n; $p = Read-Json $f
    if (-not $p -or -not $p.toolkit) { return $false }
    $set = [ordered]@{ fov_type = 1; fov_up = $e.fov_up; fov_down = $e.fov_down; override_resolution = 1; resolution_width = $e.w; resolution_height = $e.h
        performance_crop_supersampling = $e.ss; performance_crop_native_width = $e.m.native_width; performance_crop_native_height = $e.m.native_height }
    foreach ($k in $set.Keys) {
        $o = [pscustomobject][ordered]@{ kind = "DWord"; value = [int]$set[$k] }
        if ($p.toolkit.PSObject.Properties[$k]) { $p.toolkit.$k = $o } else { $p.toolkit | Add-Member -NotePropertyName $k -NotePropertyValue $o }
    }
    $p | Add-Member -NotePropertyName updated -NotePropertyValue (Get-Date -Format "yyyy-MM-dd HH:mm") -Force
    Write-Json $p $f
    $true
}

# --- Casque de pilote virtuel (helmet_overlay de Le Dour) --------------------------------------
# Le Dour lit helmet_overlay.enabled au lancement d'ACE : desactive a ce moment-la, il ne prepare pas le casque
# ("staying inert"), et live_edit ne recharge en jeu que distance/largeur/hauteur. D'ou "effet au prochain lancement".
function Get-HelmetState {
    $f = Join-Path $LeDourCfg "acevo_settings.json"
    $j = Read-Json $f
    [ordered]@{
        installed   = [bool](Test-Path (LeDourJson))
        file        = $f
        fileExists  = [bool](Test-Path $f)
        readable    = [bool]$j
        enabled     = $(if ($j -and $j.helmet_overlay) { [bool]$j.helmet_overlay.enabled } else { $null })
        lastSession = (Get-HelmetLastSession)
    }
}
# Ce que Le Dour a reellement fait au dernier lancement d'ACE (preuve que la case a ete prise en compte).
function Get-HelmetLastSession {
    $lg = Join-Path $LeDourCfg "acevo.log"
    if (-not (Test-Path $lg)) { return $null }
    $s = Select-String -LiteralPath $lg -Pattern 'HelmetOverlay: (armed\.|disabled by config|.*(will not arm|will not run|staying inert|cannot arm|bypassing))' | Select-Object -Last 1
    if (-not $s) { return $null }
    $state = if ($s.Line -match 'HelmetOverlay: armed\.') { "affiche" } elseif ($s.Line -match 'disabled by config') { "masque" } else { "echec" }
    [ordered]@{ time = ($s.Line -split ' \+')[0].Trim(); state = $state; detail = ($s.Line -replace '^.*?HelmetOverlay: ', '').Trim() }
}

# --- Profils de reglages (Toolkit + casque Le Dour + Cheeky en option) --------------------------
function Read-CurrentSettings([string]$ace, [switch]$Cheeky) {
    $tk = [ordered]@{}
    $k = Get-Item $TkRegKey -ErrorAction SilentlyContinue
    if ($k) { foreach ($n in $k.GetValueNames()) { if ($n -in "module", "first_run2" -or $n -like "elhydro*") { continue }; $tk[$n] = [ordered]@{ kind = $k.GetValueKind($n).ToString(); value = $k.GetValue($n) } } }
    $helmet = $null
    $a = Read-Json (Join-Path $LeDourCfg "acevo_settings.json")
    if ($a) { $helmet = [ordered]@{ live_edit = $a.live_edit; helmet_overlay = $a.helmet_overlay } }
    $ck = $null
    # ReadAllText et pas Get-Content : Get-Content attache PSDrive/PSProvider au texte, que ConvertTo-Json serialise sans fin.
    if ($Cheeky -and $ace) { $ini = Join-Path $ace "CheekyFoveatedDLSS\CheekyFoveatedDLSS.ini"; if (Test-Path $ini) { $ck = [IO.File]::ReadAllText($ini) } }
    [ordered]@{ toolkit = $tk; helmet = $helmet; cheeky = $ck }
}
function Save-Profile([string]$n, [string]$desc, [string]$ace, [switch]$Cheeky, $gpu, [string]$headset) {
    $cur = Read-CurrentSettings $ace -Cheeky:$Cheeky
    if (-not $cur.toolkit.Count) { Fail "aucun reglage Toolkit pour ACE a enregistrer ($TkRegKey absent)" }
    $p = [ordered]@{
        name = $n; description = $desc; created = (Get-Date -Format "yyyy-MM-dd HH:mm"); kitVersion = $KitVersion
        gpuProfile = $(if ($gpu) { $gpu.Label } else { "" }); headset = $headset
        toolkit = $cur.toolkit; helmet = $cur.helmet; cheeky = $cur.cheeky
    }
    Write-Json $p (Profile-File $n)
    Log "OK  profil enregistre : $n ($(Profile-File $n))" "Green"
}
function Apply-Profile($p, [string]$ace, [switch]$Cheeky) {
    foreach ($pr in $p.toolkit.PSObject.Properties) {
        $kind = $pr.Value.kind; $v = $pr.Value.value
        if (-not (Test-Path $TkRegKey)) { New-Item -Path $TkRegKey -Force | Out-Null }
        if ($kind -eq "DWord") { Set-ItemProperty -Path $TkRegKey -Name $pr.Name -Value ([int]$v) -Type DWord }
        elseif ($kind -eq "QWord") { Set-ItemProperty -Path $TkRegKey -Name $pr.Name -Value ([int64]$v) -Type QWord }
        else { Set-ItemProperty -Path $TkRegKey -Name $pr.Name -Value ([string]$v) -Type String }
    }
    Log "    Toolkit : $(@($p.toolkit.PSObject.Properties).Count) valeurs appliquees"
    if ($p.helmet) {
        $f = Join-Path $LeDourCfg "acevo_settings.json"
        $j = Read-Json $f
        if (-not $j) { $j = Get-Content (KitFile "3_Helmet_LeDour\config\acevo_settings.json") -Raw | ConvertFrom-Json }
        $j.helmet_overlay = $p.helmet.helmet_overlay
        if ($null -ne $p.helmet.live_edit) { $j.live_edit = $p.helmet.live_edit }
        foreach ($c in "crop_left_percent", "crop_right_percent", "crop_top_percent", "crop_bottom_percent") { $j.$c = 0 }  # le crop reste fait par Toolkit
        Write-Json $j $f
        Log "    casque Le Dour : reglages appliques (crop Le Dour force a 0)"
    }
    if ($Cheeky -and $p.cheeky -and $ace) {
        $ini = Join-Path $ace "CheekyFoveatedDLSS\CheekyFoveatedDLSS.ini"
        if (Test-Path $ini) { Quarantine-Path $ini "ini Cheeky remplace par le profil '$($p.name)'" }
        New-Item -ItemType Directory -Force (Split-Path $ini) | Out-Null
        Set-Content -LiteralPath $ini -Value $p.cheeky -NoNewline -Encoding ASCII
        Log "    Cheeky : ini du profil applique"
    }
}
function Diff-Profile($p, [string]$ace) {
    $cur = Read-CurrentSettings $ace -Cheeky
    $rows = New-Object System.Collections.ArrayList
    foreach ($pr in $p.toolkit.PSObject.Properties) {
        $cv = if ($cur.toolkit.Contains($pr.Name)) { $cur.toolkit[$pr.Name].value } else { "(absent)" }
        if ("$cv" -ne "$($pr.Value.value)") { [void]$rows.Add([ordered]@{ section = "Toolkit"; key = $pr.Name; current = "$cv"; profile = "$($pr.Value.value)" }) }
    }
    if ($p.helmet -and $cur.helmet) {
        foreach ($pr in $p.helmet.helmet_overlay.PSObject.Properties) {
            $cv = $cur.helmet.helmet_overlay.($pr.Name)
            if ("$cv" -ne "$($pr.Value)") { [void]$rows.Add([ordered]@{ section = "Casque"; key = $pr.Name; current = "$cv"; profile = "$($pr.Value)" }) }
        }
    }
    if ($p.cheeky) {
        $same = $cur.cheeky -and (($cur.cheeky -replace '\r', '') -eq ($p.cheeky -replace '\r', ''))
        if (-not $same) { [void]$rows.Add([ordered]@{ section = "Cheeky"; key = "CheekyFoveatedDLSS.ini"; current = "different"; profile = "contenu du profil" }) }
    }
    $rows
}

# --- Sauvegarde complete avant modification (format v3, avec manifeste) ------------------------
function New-Backup([string]$ace, [switch]$CanBeOrigin) {
    $bk = Join-Path $BackupRoot $Stamp
    New-Item -ItemType Directory -Force "$bk\files" | Out-Null
    $targets = @()
    if ($ace) {
        foreach ($f in "dxgi.dll", "dxgi2.dll", "version.dll", "nvngx_dlss.dll", "nvngx_dlssnr.dll", "CheekyFoveatedDLSS\CheekyFoveatedDLSSHost.dll", "CheekyFoveatedDLSS\CheekyFoveatedDLSSRuntime.dll", "CheekyFoveatedDLSS\CheekyFoveatedDLSS.ini", "CheekyFoveatedDLSS\Vulkan\Cheeky.json") { $targets += (Join-Path $ace $f) }
        Get-ChildItem $ace -Filter "CheekyFoveatedDLSS*.addon*" -ErrorAction SilentlyContinue | ForEach-Object { $targets += $_.FullName }
    }
    $targets += (ToolkitDll)
    $targets += (Join-Path $LeDourCfg "settings.json"), (Join-Path $LeDourCfg "acevo_settings.json")
    $files = @()
    foreach ($t in $targets) {
        $existed = Test-Path -LiteralPath $t
        $stored = $null
        if ($existed) { $stored = Join-Path "files" (($t -replace ':', '') -replace '^\\+', ''); $d = Join-Path $bk $stored; New-Item -ItemType Directory -Force (Split-Path $d) | Out-Null; Copy-Item -LiteralPath $t $d }
        $files += [ordered]@{ path = $t; existed = $existed; stored = $stored }
    }
    $tkExisted = Test-Path $TkRegKey
    if ($tkExisted) { Invoke-Reg @("export", $TkRegPath, "$bk\toolkit_AcEvo.reg", "/y") "sauvegarde Toolkit" | Out-Null }
    $layers = @(Get-LayerEntries | ForEach-Object { [ordered]@{ key = $_.Key; name = $_.Name; value = $_.Value } })
    $m = [ordered]@{
        stamp = $Stamp; created = (Get-Date -Format "yyyy-MM-dd HH:mm"); kitVersion = $KitVersion; acePath = $ace; format = 3
        components = [ordered]@{ cheeky = [bool](Get-Uninstall '^Cheeky OpenXR Support$'); ledour = [bool](Get-Uninstall '^XR_APILAYER_MLEDOUR_fov_crop$'); toolkit = [bool](Get-Uninstall '^OpenXR-Toolkit$') }
        toolkitKey = $tkExisted; files = $files; layers = $layers
    }
    Write-Json $m (Join-Path $bk "backup.json")
    if ($CanBeOrigin -and -not $State.originBackup) { $State.originBackup = $Stamp; Save-State $State; Log "OK  sauvegarde de reference de l'etat d'origine : $bk" "Green" }
    else { Log "OK  sauvegarde faite : $bk" "Green" }
    $bk
}
function Resolve-BackupDir([string]$b) {
    if (-not $b -or $b -eq "origin") {
        if (-not $State.originBackup) { Fail "aucune sauvegarde d'origine enregistree sur ce PC (elle est creee a la premiere installation avec le kit 3.0)" }
        $b = $State.originBackup
    }
    if (Test-Path -LiteralPath $b) { return (Resolve-Path -LiteralPath $b).Path }
    $d = Join-Path $BackupRoot $b
    if (Test-Path $d) { return $d }
    Fail "sauvegarde introuvable : $b"
}

# --- Residus des anciennes versions -----------------------------------------------------------
function Scan-Residues([string]$ace) {
    $items = New-Object System.Collections.ArrayList
    function Add-Res($id, $cat, $label, $kind, $target, $reason, $default, $extra = $null) {
        [void]$items.Add([ordered]@{ id = $id; category = $cat; label = $label; kind = $kind; target = $target; reason = $reason; default = $default; extra = $extra })
    }
    if ($ace) {
        $v = Join-Path $ace "version.dll"
        if (Test-Path $v) { $who = if (Is-CheekyLoader $v) { "ancien chargeur Cheeky" } else { "autre mod" }; Add-Res "ace:version.dll" "Chargeurs" "version.dll ($who : $(FileId $v))" "file" $v "absent de la config validee (double chargement de Cheeky ou conflit)" $true }
        $d2 = Join-Path $ace "dxgi2.dll"
        if (Test-Path $d2) { Add-Res "ace:dxgi2.dll" "Chargeurs" "dxgi2.dll ($(FileId $d2))" "file" $d2 "serait charge en chaine par Cheeky" $true }
        $dx = Join-Path $ace "dxgi.dll"
        if ((Test-Path $dx) -and -not (Is-CheekyLoader $dx)) { Add-Res "ace:dxgi.dll" "Chargeurs" "dxgi.dll d'un autre mod ($(FileId $dx))" "file" $dx "la notice Cheeky interdit de l'ecraser : mis de cote" $true }
        foreach ($f in Get-ChildItem $ace -Filter "CheekyFoveatedDLSS*.addon*" -File -ErrorAction SilentlyContinue) { Add-Res "ace:$($f.Name)" "Cheeky ancien" $f.Name "file" $f.FullName "ancien add-on ReShade de Cheeky" $true }
        $vk = Join-Path $ace "CheekyVulkanLayer.dll"
        if (Test-Path $vk) { Add-Res "ace:CheekyVulkanLayer.dll" "Cheeky ancien" "CheekyVulkanLayer.dll" "file" $vk "couche Vulkan inutile pour ACE (D3D12)" $true }
        foreach ($n in "ReShade.ini", "ReShade.log", "ReShadePreset.ini", "ReShade32.log", "ReShade64.log") { $f = Join-Path $ace $n; if (Test-Path $f) { Add-Res "ace:$n" "ReShade / RenoDX" $n "file" $f "reste de l'ancien chemin ReShade + RenoDX DLSS 5" $true } }
        foreach ($n in "reshade-shaders", "reshade-presets") { $f = Join-Path $ace $n; if (Test-Path $f) { Add-Res "ace:$n" "ReShade / RenoDX" "$n\" "dir" $f "reste de l'ancien chemin ReShade + RenoDX DLSS 5" $true } }
        foreach ($f in Get-ChildItem $ace -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in ".addon64", ".addon32", ".addon" -and $_.Name -notlike "CheekyFoveatedDLSS*" }) { Add-Res "ace:$($f.Name)" "ReShade / RenoDX" $f.Name "file" $f.FullName "add-on ReShade orphelin" $true }
        if (Test-Path (Join-Path $ace "OptiScaler.ini")) {
            foreach ($n in "OptiScaler.ini", "OptiScaler.log", "OptiScaler.dll", "nvngx.dll") { $f = Join-Path $ace $n; if (Test-Path $f) { Add-Res "ace:$n" "OptiScaler" $n "file" $f "reste d'OptiScaler (conflit possible avec Cheeky)" $true } }
        }
        foreach ($d in Get-ChildItem $ace -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq "ACE_BACKUP_CHEEKY" -or $_.Name -like "_backup_dlss5vrfix_*" -or $_.Name -eq "_DISABLED_MODS" }) {
            Add-Res "ace:$($d.Name)" "Archives anciennes" ("{0}\ ({1:N1} Mo)" -f $d.Name, ((Dir-Size $d.FullName) / 1MB)) "dir" $d.FullName "archive d'une ancienne manipulation" $true
        }
        # Journaux Cheeky : seulement les GROS journaux (le Standalone depasse 100 Mo) et les diagnostics/rapports ANCIENS.
        # Les journaux recrees a chaque lancement d'ACE ne sont pas des residus.
        $ck = Join-Path $ace "CheekyFoveatedDLSS"
        $old = (Get-Date).AddDays(-7)
        $logs = @()
        $root = Join-Path $ace "CheekyFoveatedDLSS-Loader.log"; if (Test-Path $root) { $logs += Get-Item $root }
        if (Test-Path $ck) { $logs += @(Get-ChildItem $ck -File -Filter "*.log" -ErrorAction SilentlyContinue) }
        foreach ($f in $logs | Where-Object { $_.Length -gt 50MB }) { Add-Res "ace:log:$($f.Name)" "Journaux Cheeky" ("{0} ({1:N1} Mo)" -f $f.Name, ($f.Length / 1MB)) "file" $f.FullName "journal volumineux (regenere au prochain lancement)" $true }
        $dg = Join-Path $ck "CheekyFoveatedDLSS-diagnostics.json"
        if ((Test-Path $dg) -and (Get-Item $dg).LastWriteTime -lt $old) { Add-Res "ace:log:diagnostics" "Journaux Cheeky" ("CheekyFoveatedDLSS-diagnostics.json (du {0:dd/MM})" -f (Get-Item $dg).LastWriteTime) "file" $dg "diagnostic perime (plus de 7 jours)" $true }
        $sup = Join-Path $ck "support"
        if ((Test-Path $sup) -and (Get-Item $sup).LastWriteTime -lt $old) { Add-Res "ace:log:support" "Journaux Cheeky" "CheekyFoveatedDLSS\support\" "dir" $sup "rapports de support anciens (plus de 7 jours)" $true }
        foreach ($f in Get-ChildItem $ace -File -Filter "*.dlsss" -ErrorAction SilentlyContinue) { Add-Res "ace:$($f.Name)" "Sauvegardes DLSS Swapper" $f.Name "file" $f.FullName "sauvegarde de DLSS Swapper (utile pour revenir en arriere avec lui)" $false }
    }
    foreach ($e in Get-LayerEntries) {
        if (-not (Test-Path -LiteralPath $e.Name)) { Add-Res "layer:dead:$($e.Key):$($e.Name)" "Couches OpenXR" "couche morte (manifeste absent) : $($e.Name)" "regvalue" $e.Key "le fichier de la couche n'existe plus" $true $e.Name }
    }
    foreach ($e in Stale-CheekyLayers) {
        if (Test-Path -LiteralPath $e.Name) { Add-Res "layer:stale:$($e.Key):$($e.Name)" "Couches OpenXR" "couche Cheeky en double ou obsolete : $($e.Name)" "regvalue" $e.Key "Cheeky serait charge deux fois" $true $e.Name }
    }
    $k = Get-Item $TkRegKey -ErrorAction SilentlyContinue
    if ($k) { foreach ($n in $k.GetValueNames() | Where-Object { $_ -like "elhydro*" }) { Add-Res "reg:elhydro:$n" "Restes NLSG" "cle Toolkit $n" "regvalue" $TkRegKey "cle ajoutee par NLSG CC" $true $n } }
    $nlsg = Get-Uninstall 'NLSG'
    if ($nlsg) { Add-Res "uninstall:NLSG" "Restes NLSG" "NLSG CC installe ($($nlsg.DisplayName))" "uninstall" "NLSG" "remplace la DLL Toolkit et impose sa resolution" $true }
    foreach ($d in (Join-Path $env:LOCALAPPDATA "NLSG-CC"), (Join-Path $env:LOCALAPPDATA "ShenronZero"), (Join-Path (Split-Path (ToolkitJson)) "helmet_assets")) {
        if (Test-Path $d) { Add-Res "dir:$d" "Restes NLSG" "$d\" "dir" $d "dossier laisse par NLSG CC" $true }
    }
    $items
}
function Apply-Residues($items) {
    $done = 0
    foreach ($it in $items) {
        try {
            switch ($it.kind) {
                "file"      { Quarantine-Path $it.target "$($it.category) : $($it.reason)" }
                "dir"       { Quarantine-Path $it.target "$($it.category) : $($it.reason)" }
                "regvalue"  { Quarantine-RegValue $it.target $it.extra "$($it.category) : $($it.reason)" }
                "uninstall" { Run-Uninstall 'NLSG' "NLSG CC" }
            }
            $done++
        } catch { Log "    ATTENTION impossible de traiter '$($it.label)' : $($_.Exception.Message)" "Yellow" }
    }
    Log "OK  nettoyage : $done element(s) traite(s), tout est en quarantaine reversible" "Green"
}
function Show-Residues($items) {
    if (-not $items.Count) { Log "OK  aucun residu trouve" "Green"; return }
    foreach ($g in ($items | Group-Object { $_.category })) {
        Log "  [$($g.Name)]" "Cyan"
        foreach ($it in $g.Group) { Log ("    {0} {1}  -- {2}" -f $(if ($it.default) { "[x]" } else { "[ ]" }), $it.label, $it.reason) }
    }
}

# ==============================================================================================
Log "=== ACE VR Kit $KitVersion - $Mode - $(Get-Date) ===" "Cyan"
Log "Kit : $KitRoot   |   donnees du PC : $DataDir"

# --- Operations sans prerequis materiels -------------------------------------------------------
if ($Op -eq "Helmet") {
    $want = ($HelmetOverlay -eq "On")
    $txt = if ($want) { "affiche" } else { "masque" }
    $h = Get-HelmetState
    Log "    reglages du casque : $($h.file)"
    if (-not $h.installed) { Fail "casque Le Dour non installe ($(LeDourJson)) : installer le module Casque d'abord (onglet Installation ou INSTALLER.bat)" }
    $tpl = Get-Content (KitFile "3_Helmet_LeDour\config\acevo_settings.json") -Raw | ConvertFrom-Json
    if (-not $h.fileExists) { $j = $tpl; Log "INFO reglages du casque absents : crees a partir du modele du kit (crop Le Dour a 0)" "Yellow" }
    elseif (-not $h.readable) { Fail "reglages du casque illisibles (JSON invalide) : $($h.file). Relancer INSTALLER.bat pour les recreer." }
    else { $j = Read-Json $h.file }
    if (-not $j.helmet_overlay) { $j | Add-Member -NotePropertyName helmet_overlay -NotePropertyValue $tpl.helmet_overlay; Log "INFO bloc helmet_overlay absent : repris du modele du kit" "Yellow" }
    if ($h.fileExists -and $h.enabled -eq $want) { Log "OK  casque de pilote virtuel deja $txt : rien a changer" "Green" }
    else {
        $before = if ($null -eq $h.enabled) { "inconnu" } elseif ($h.enabled) { "affiche" } else { "masque" }
        $j.helmet_overlay.enabled = $want
        Write-Json $j $h.file
        $after = Get-HelmetState
        if ($after.enabled -ne $want) { Fail "le changement n'a pas ete pris en compte dans $($h.file)" }
        Log "OK  casque de pilote virtuel : $before -> $txt" "Green"
    }
    $aceRunning = [bool](Get-Process -Name "AssettoCorsaEVO" -ErrorAction SilentlyContinue)
    if ($aceRunning) { Log "ATTENTION ACE est ouvert : Le Dour ne change pas le casque en cours de partie. Effet au prochain lancement d'ACE." "Yellow" }
    else { Log "INFO effet au prochain lancement d'ACE" }
    End-Script 0 ([ordered]@{ helmet = (Get-HelmetState); aceRunning = $aceRunning })
}
if ($Op -eq "ListBackups") {
    $list = @()
    foreach ($d in Get-ChildItem $BackupRoot -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending) {
        $m = Read-Json (Join-Path $d.FullName "backup.json")
        $list += [ordered]@{ stamp = $d.Name; created = $(if ($m) { $m.created } else { $d.CreationTime.ToString("yyyy-MM-dd HH:mm") }); kitVersion = $(if ($m) { $m.kitVersion } else { "" }); origin = ($d.Name -eq $State.originBackup); sizeMB = [math]::Round((Dir-Size $d.FullName) / 1MB, 1); path = $d.FullName }
        Log ("  {0} {1}  {2,6} Mo  kit {3}" -f $(if ($d.Name -eq $State.originBackup) { "*" } else { " " }), $d.Name, [math]::Round((Dir-Size $d.FullName) / 1MB, 1), $(if ($m) { $m.kitVersion } else { "?" }))
    }
    if (-not $list.Count) { Log "INFO aucune sauvegarde sur ce PC" }
    Log "(* = etat d'origine, avant la premiere installation par le kit 3.0)"
    End-Script 0 ([ordered]@{ backups = $list })
}
if ($Op -eq "ListQuarantine") {
    $list = @()
    foreach ($d in Get-ChildItem $QuarRoot -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending) {
        $m = Read-Json (Join-Path $d.FullName "manifest.json")
        $n = if ($m) { @($m.items).Count } else { 0 }
        $list += [ordered]@{ stamp = $d.Name; created = $(if ($m) { $m.created } else { "" }); operation = $(if ($m) { $m.operation } else { "" }); count = $n; restored = $(if ($m) { [bool]$m.restored } else { $false }); sizeMB = [math]::Round((Dir-Size $d.FullName) / 1MB, 1); items = $(if ($m) { @($m.items | ForEach-Object { $_.reason + " -> " + $(if ($_.original) { $_.original } elseif ($_.name) { $_.name } else { $_.regPath }) }) } else { @() }) }
        Log ("  {0}  {1,3} element(s)  {2,7} Mo  {3}{4}" -f $d.Name, $n, [math]::Round((Dir-Size $d.FullName) / 1MB, 1), $(if ($m) { $m.operation } else { "" }), $(if ($m -and $m.restored) { "  (restauree)" } else { "" }))
    }
    if (-not $list.Count) { Log "INFO quarantaine vide" }
    End-Script 0 ([ordered]@{ quarantine = $list })
}
if ($Op -eq "QEmpty") {
    $targets = if ($QuarantineEmpty -eq "all") { @(Get-ChildItem $QuarRoot -Directory -ErrorAction SilentlyContinue) } else { @(Get-Item (Join-Path $QuarRoot $QuarantineEmpty) -ErrorAction SilentlyContinue) }
    if (-not $targets.Count) { Fail "quarantaine introuvable : $QuarantineEmpty" }
    $mb = ($targets | ForEach-Object { Dir-Size $_.FullName } | Measure-Object -Sum).Sum / 1MB
    if (-not (Confirm-Action ("Supprimer definitivement {0} session(s) de quarantaine ({1:N1} Mo) ?" -f $targets.Count, $mb))) { Fail "annule" }
    foreach ($t in $targets) { Remove-Item -LiteralPath $t.FullName -Recurse -Force; Log "OK  quarantaine supprimee definitivement : $($t.Name)" "Green" }
    End-Script 0
}
if ($Op -eq "QRestore") {
    $d = Join-Path $QuarRoot $QuarantineRestore
    $m = Read-Json (Join-Path $d "manifest.json")
    if (-not $m) { Fail "quarantaine introuvable : $QuarantineRestore" }
    if ($m.restored) { Fail "cette quarantaine a deja ete restauree" }
    Check-AceClosed
    $items = @($m.items); [array]::Reverse($items)
    foreach ($it in $items) {
        switch ($it.kind) {
            { $_ -in "file", "dir" } {
                if (Test-Path -LiteralPath $it.original) { Quarantine-Path $it.original "remplace par la restauration de la quarantaine $QuarantineRestore" }
                Move-Any $it.stored $it.original; Log "OK  restaure : $($it.original)" "Green"
            }
            "regvalue" {
                if (-not (Test-Path $it.key)) { New-Item -Path $it.key -Force | Out-Null }
                $val = if ($it.valueKind -eq "DWord") { [int]$it.data } elseif ($it.valueKind -eq "QWord") { [int64]$it.data } else { [string]$it.data }
                New-ItemProperty -Path $it.key -Name $it.name -Value $val -PropertyType $it.valueKind -Force | Out-Null
                Log "OK  restaure : $($it.key) -> $($it.name)" "Green"
            }
            "regkey" {
                if (Test-Path $it.key) { Quarantine-RegKey $it.key $it.regPath "remplace par la restauration de la quarantaine $QuarantineRestore" }
                Invoke-Reg @("import", $it.file) "restauration de quarantaine" | Out-Null
                Log "OK  restaure : $($it.regPath)" "Green"
            }
        }
    }
    $m.restored = $true; Write-Json $m (Join-Path $d "manifest.json")
    Log "OK  quarantaine $QuarantineRestore restauree (elle reste sur le disque, marquee restauree)" "Green"
    End-Script 0
}

# --- Profils -----------------------------------------------------------------------------------
if ($Op -eq "Profile") {
    switch ($ProfileOp) {
        "List" {
            $list = @()
            foreach ($f in Get-ChildItem $ProfDir -Filter "*.json" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending) {
                $p = Read-Json $f.FullName; if (-not $p) { continue }
                $tk = $p.toolkit
                $list += [ordered]@{ name = $p.name; description = $p.description; created = $p.created; gpuProfile = $p.gpuProfile; headset = $p.headset; hasCheeky = [bool]$p.cheeky; hasHelmet = [bool]$p.helmet; active = ($p.name -eq $State.activeProfile)
                    summary = $(if ($tk) { "crop {0}/{1}, {2}x{3}" -f $tk.fov_up.value, $tk.fov_down.value, $tk.resolution_width.value, $tk.resolution_height.value } else { "" }); file = $f.FullName }
                Log ("  {0} {1}  ({2})  {3}" -f $(if ($p.name -eq $State.activeProfile) { "*" } else { " " }), $p.name, $p.created, $p.description)
            }
            if (-not $list.Count) { Log "INFO aucun profil enregistre" }
            End-Script 0 ([ordered]@{ profiles = $list; activeProfile = $State.activeProfile })
        }
        "Save" {
            if (-not $Name) { Fail "nom de profil manquant (-Name)" }
            if ((Test-Path (Profile-File $Name)) -and -not (Confirm-Action "Le profil '$Name' existe deja. Le remplacer ?")) { Fail "annule" }
            $ace = Resolve-AcePath -Optional
            $hs = ""; try { $hs = (Get-PnpDevice -PresentOnly -Class MEDIA -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match 'VID_34A4' } | Select-Object -First 1).FriendlyName } catch {}
            $gn = ""; try { $gn = (@(& nvidia-smi --query-gpu=name --format=csv,noheader 2>$null) | Select-Object -First 1) } catch {}; $gpu = @{ Label = $(if ($State.gpuChoice -and $State.gpuChoice -ne "Auto") { "$($State.gpuChoice) (manuel)" } else { "$gn (auto)" }) }
            Save-Profile $Name $Description $ace -Cheeky:$WithCheeky $gpu $hs
            End-Script 0
        }
        "Apply" {
            $p = Read-Json (Profile-File $Name); if (-not $p) { Fail "profil introuvable : $Name" }
            Check-AceClosed
            $ace = Resolve-AcePath -Optional
            Save-Profile ("_auto_avant_" + $Stamp) "sauvegarde automatique avant application de '$Name'" $ace -Cheeky:([bool]$p.cheeky) $null ""
            Apply-Profile $p $ace -Cheeky:$WithCheeky
            $State.activeProfile = $p.name; Save-State $State
            Log "OK  profil '$($p.name)' applique et marque actif (INSTALLER et VERIFIER le reprennent). Retour arriere : profil '_auto_avant_$Stamp'" "Green"
            End-Script 0
        }
        "Diff" {
            $p = Read-Json (Profile-File $Name); if (-not $p) { Fail "profil introuvable : $Name" }
            $ace = Resolve-AcePath -Optional
            $rows = @(Diff-Profile $p $ace)
            if (-not $rows.Count) { Log "OK  aucune difference entre la configuration actuelle et le profil '$Name'" "Green" }
            foreach ($r in $rows) { Log ("  [{0}] {1} : actuel '{2}' -> profil '{3}'" -f $r.section, $r.key, $r.current, $r.profile) }
            End-Script 0 ([ordered]@{ diff = $rows })
        }
        "Delete" {
            $f = Profile-File $Name; if (-not (Test-Path $f)) { Fail "profil introuvable : $Name" }
            Remove-Item $f -Force
            if ($State.activeProfile -eq $Name) { $State.activeProfile = $null; Save-State $State; Log "INFO c'etait le profil actif : les valeurs calculees (calibration / Dream Air) reprennent la main" "Yellow" }
            Log "OK  profil supprime : $Name" "Green"; End-Script 0
        }
        "Rename" {
            $p = Read-Json (Profile-File $Name); if (-not $p) { Fail "profil introuvable : $Name" }
            if (-not $NewName) { Fail "nouveau nom manquant (-NewName)" }
            if (Test-Path (Profile-File $NewName)) { Fail "un profil '$NewName' existe deja" }
            $p.name = $NewName; Write-Json $p (Profile-File $NewName); Remove-Item (Profile-File $Name) -Force
            if ($State.activeProfile -eq $Name) { $State.activeProfile = $NewName; Save-State $State }
            Log "OK  profil renomme : $Name -> $NewName" "Green"; End-Script 0
        }
        "Export" {
            $f = Profile-File $Name; if (-not (Test-Path $f)) { Fail "profil introuvable : $Name" }
            if (-not $Path) { Fail "destination manquante (-Path)" }
            $dst = if (Test-Path $Path -PathType Container) { Join-Path $Path (Split-Path $f -Leaf) } else { $Path }
            Copy-Item $f $dst -Force; Log "OK  profil exporte : $dst" "Green"; End-Script 0
        }
        "Import" {
            $p = Read-Json $Path; if (-not $p -or -not $p.toolkit) { Fail "fichier de profil invalide : $Path" }
            $n = if ($Name) { $Name } else { $p.name }
            if (Test-Path (Profile-File $n)) { $n = "$n (importe $Stamp)" }
            $p.name = $n; Write-Json $p (Profile-File $n)
            Log "OK  profil importe : $n" "Green"; End-Script 0
        }
    }
}

# --- Verifications communes --------------------------------------------------------------------
Log "`n--- Verifications de depart ---" "Cyan"
if ($Op -in "Install", "Verify") { Check-Integrity }
$AcePathResolved = if ($Op -in "Calibrate", "CalibPreview", "Scan", "Crop" -or $Uninstall -eq "Residues") { Resolve-AcePath -Optional } else { Resolve-AcePath }
$AcePath = $AcePathResolved
if ($Op -in "Verify", "CalibPreview", "Scan" -or $DryRun -or ($Op -eq "Crop" -and $Crop -in "Preview", "Adopt")) { Check-AceClosed -InfoOnly } else { Check-AceClosed }
$nlsgInstalled = [bool](Get-Uninstall 'NLSG')
if ($nlsgInstalled) {
    if ($Op -eq "Install" -and -not $Clean -and -not $DryRun) { Fail "NLSG CC est installe : il remplace la DLL Toolkit. Le desinstaller d'abord, ou lancer une installation propre (elle le desinstalle)." }
    Log "ATTENTION NLSG CC est installe (il sera desinstalle par le nettoyage des residus)" "Yellow"
} else { Log "OK  NLSG CC absent" "Green" }
$Runtime = Check-Runtime
$headset = Detect-Headset
Check-Av

# --- Analyse des residus ------------------------------------------------------------------------
if ($Op -eq "Scan") {
    Log "`n--- Residus des anciennes versions ---" "Cyan"
    $res = @(Scan-Residues $AcePath)
    Show-Residues $res
    End-Script 0 ([ordered]@{ residues = $res })
}

# --- Desinstallation -----------------------------------------------------------------------------
if ($Op -eq "Uninstall") {
    if ($Uninstall -eq "Residues") {
        Log "`n--- Nettoyage des residus ---" "Cyan"
        $res = @(Scan-Residues $AcePath)
        if ($ItemsFile) { $ids = @((Get-Content $ItemsFile -Raw | ConvertFrom-Json)); $res = @($res | Where-Object { $ids -contains $_.id }) }
        else { $res = @($res | Where-Object { $_.default }) }
        Show-Residues $res
        if (-not $res.Count -or $DryRun) { End-Script 0 ([ordered]@{ residues = $res }) }
        if (-not (Confirm-Action "Mettre ces $($res.Count) element(s) en quarantaine ?")) { Fail "annule" }
        Apply-Residues $res
        End-Script 0 ([ordered]@{ residues = $res; quarantine = $(if ($script:QSession) { $script:QSession.Dir } else { $null }) })
    }
    if ($Uninstall -eq "Full") {
        Log "`n--- Desinstallation complete ---" "Cyan"
        Log "  Cheeky : fichiers du jeu + couche OpenXR ; casque Le Dour ; reglages Toolkit d'ACE ; DLSS d'origine si une sauvegarde d'origine existe."
        Log "  OpenXR Toolkit reste installe (utilise par d'autres jeux)$(if ($RestoreToolkitDll) { ', DLL d''origine remise' } else { ', DLL PrimaShock conservee' })."
        if ($DryRun) { End-Script 0 }
        if (-not (Confirm-Action "Lancer la desinstallation complete ?")) { Fail "annule" }
        New-Backup $AcePath | Out-Null
        foreach ($n in "dxgi.dll", "version.dll") { $f = Join-Path $AcePath $n; if (Is-CheekyLoader $f) { Quarantine-Path $f "desinstallation : chargeur Cheeky" } }
        Quarantine-Path (Join-Path $AcePath "CheekyFoveatedDLSS") "desinstallation : dossier Cheeky"
        Quarantine-Path (Join-Path $AcePath "CheekyFoveatedDLSS-Loader.log") "desinstallation : journal Cheeky"
        Run-Uninstall '^Cheeky OpenXR Support$' "Cheeky OpenXR Support"
        foreach ($e in Stale-CheekyLayers) { Quarantine-RegValue $e.Key $e.Name "desinstallation : couche Cheeky restante" }
        Run-Uninstall '^XR_APILAYER_MLEDOUR_fov_crop$' "casque Le Dour"
        foreach ($n in "acevo_settings.json", "acevo.log") { Quarantine-Path (Join-Path $LeDourCfg $n) "desinstallation : reglages du casque pour ACE" }
        Quarantine-RegKey $TkRegKey $TkRegPath "desinstallation : reglages Toolkit d'ACE"
        if ($RestoreToolkitDll) {
            $orig = Join-Path (Split-Path (ToolkitJson)) "XR_APILAYER_MBUCCHIA_toolkit_original.dll"
            if (Test-Path $orig) { Quarantine-Path (ToolkitDll) "desinstallation : DLL PrimaShock"; Copy-Item $orig (ToolkitDll); Log "OK  DLL Toolkit d'origine remise" "Green" }
            else { Log "ATTENTION DLL Toolkit d'origine introuvable ($orig) : DLL PrimaShock conservee" "Yellow" }
        }
        $ob = if ($State.originBackup) { Read-Json (Join-Path (Join-Path $BackupRoot $State.originBackup) "backup.json") } else { $null }
        $restored = $false
        if ($ob) {
            foreach ($f in @($ob.files | Where-Object { $_.path -match 'nvngx_dlss(nr)?\.dll$' -and $_.existed })) {
                if (Test-Path $f.path) { Quarantine-Path $f.path "desinstallation : DLSS du kit" }
                Copy-Item (Join-Path (Join-Path $BackupRoot $State.originBackup) $f.stored) $f.path; $restored = $true; Log "OK  DLSS d'origine remis : $($f.path)" "Green"
            }
        }
        if (-not $restored) { Log "INFO DLSS du kit laisse en place (pas de sauvegarde d'origine). Pour retrouver le DLSS d'ACE : Steam > Verifier l'integrite. ATTENTION si un mod manager (Ronin) a modifie le jeu, la verification ecrasera ses changements." "Yellow" }
        $State.modules = @(); $State.activeProfile = $null; $State.installed = $false; Save-State $State
        Log "`n=== DESINSTALLATION TERMINEE ===" "Green"
        Log "Tout ce qui a ete retire est en quarantaine : $(if ($script:QSession) { $script:QSession.Dir } else { '(rien)' })"
        End-Script 0
    }
    if ($Uninstall -eq "Restore") {
        $bk = Resolve-BackupDir $Backup
        $m = Read-Json (Join-Path $bk "backup.json")
        Log "`n--- Retour a la sauvegarde $bk ---" "Cyan"
        if ($DryRun) {
            if ($m) { foreach ($f in $m.files) { Log ("    {0} : {1}" -f $f.path, $(if ($f.existed) { "remis tel qu'il etait" } else { "absent a l'epoque : mis en quarantaine s'il existe" })) } }
            else { Log "    sauvegarde au format ancien : les fichiers presents seront remis, rien ne sera supprime" }
            End-Script 0
        }
        if (-not (Confirm-Action "Revenir a l'etat de cette sauvegarde ?")) { Fail "annule" }
        New-Backup $AcePath | Out-Null
        if ($m) {
            if (-not $m.components.cheeky) { Run-Uninstall '^Cheeky OpenXR Support$' "Cheeky OpenXR Support" }
            if (-not $m.components.ledour) { Run-Uninstall '^XR_APILAYER_MLEDOUR_fov_crop$' "casque Le Dour" }
            if ($m.components.cheeky -and -not (Get-Uninstall '^Cheeky OpenXR Support$')) { Log "ATTENTION Cheeky etait installe a l'epoque mais ne l'est plus : relancer INSTALLER pour le reinstaller" "Yellow" }
            foreach ($f in $m.files) {
                if ($f.existed) {
                    $src = Join-Path $bk $f.stored
                    if ((Test-Path -LiteralPath $f.path) -and (SameFile $src $f.path)) { continue }
                    if (Test-Path -LiteralPath $f.path) { Quarantine-Path $f.path "remplace par la sauvegarde $($m.stamp)" }
                    New-Item -ItemType Directory -Force (Split-Path $f.path) | Out-Null
                    Copy-Item -LiteralPath $src $f.path; Log "OK  remis : $($f.path)" "Green"
                } elseif (Test-Path -LiteralPath $f.path) { Quarantine-Path $f.path "absent dans la sauvegarde $($m.stamp)" }
            }
            Quarantine-RegKey $TkRegKey $TkRegPath "remplace par la sauvegarde $($m.stamp)"
            if ($m.toolkitKey) { Invoke-Reg @("import", "$bk\toolkit_AcEvo.reg") "retour a la sauvegarde" | Out-Null; Log "OK  reglages Toolkit d'ACE remis" "Green" }
            foreach ($key in $LayerKeys) { Rebuild-LayerKey $key @($m.layers | Where-Object { $_.key -eq $key }) }
            Log "OK  couches OpenXR remises dans l'ordre de la sauvegarde" "Green"
        } else {
            Log "INFO sauvegarde au format ancien (kit avant 3.0) : restauration des fichiers presents, sans suppression" "Yellow"
            if ($AcePath) { foreach ($f in Get-ChildItem (Join-Path $bk "ACE") -Recurse -File -ErrorAction SilentlyContinue) { $rel = $f.FullName.Substring((Join-Path $bk "ACE").Length + 1); $dst = Join-Path $AcePath $rel; if (Test-Path $dst) { Quarantine-Path $dst "remplace par l'ancienne sauvegarde" }; New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null; Copy-Item $f.FullName $dst; Log "OK  remis : $dst" "Green" } }
            foreach ($f in Get-ChildItem (Join-Path $bk "LeDour") -File -ErrorAction SilentlyContinue) { $dst = Join-Path $LeDourCfg $f.Name; if (Test-Path $dst) { Quarantine-Path $dst "remplace par l'ancienne sauvegarde" }; Copy-Item $f.FullName $dst; Log "OK  remis : $dst" "Green" }
            foreach ($f in Get-ChildItem (Join-Path $bk "Toolkit") -File -Filter "*.dll" -ErrorAction SilentlyContinue) { $dst = ToolkitDll; if (Test-Path $dst) { Quarantine-Path $dst "remplace par l'ancienne sauvegarde" }; Copy-Item $f.FullName $dst; Log "OK  remis : $dst" "Green" }
            $tr = Get-ChildItem $bk -Filter "toolkit_AcEvo*.reg" -File | Select-Object -First 1
            if ($tr) { Quarantine-RegKey $TkRegKey $TkRegPath "remplace par l'ancienne sauvegarde"; Invoke-Reg @("import", $tr.FullName) "ancienne sauvegarde" | Out-Null; Log "OK  reglages Toolkit d'ACE remis" "Green" }
        }
        $State.activeProfile = $null; Save-State $State
        Log "`n=== RETOUR A LA SAUVEGARDE TERMINE ===" "Green"
        End-Script 0
    }
}

# --- Carte et valeurs attendues ------------------------------------------------------------------
$Gpu = Resolve-Gpu
$Exp = Get-Expected $Gpu $headset
if ($State.activeProfile -and $Exp.profile) { Log "OK  profil de reglages actif : $($State.activeProfile)" "Green" }
elseif ($Exp.manual -or $Exp.calibrated) { Log "OK  crop et resolution : $($Exp.source)" "Green" }
$ResW = $Exp.w; $ResH = $Exp.h
$NeedsCalibration = [bool]($headset -and ($script:HeadsetModel -notmatch 'Dream Air') -and -not $Exp.calibrated -and -not $Exp.profile)
if ($NeedsCalibration) { Log "ATTENTION casque $($script:HeadsetModel) pas encore mesure : valeurs du Dream Air en attendant. Lancer ACE en VR jusqu'au menu, quitter, puis onglet Crop et resolution > Mesurer le casque (ou CALIBRER.bat)." "Yellow" }

# --- Choix d'installation : modules, version DLSS -------------------------------------------------
$SelModules = if ($Modules) { @($Modules -split '[,; ]+' | Where-Object { $_ }) } elseif ($State.modules -and @($State.modules).Count) { @($State.modules) } else { $AllModules }
foreach ($mm in $SelModules) { if ($AllModules -notcontains $mm) { Fail "module inconnu : $mm (Cheeky, Dlss, Toolkit, Helmet)" } }
$DlssVersions = @(Get-ChildItem (KitFile "4_DLSS") -Directory -Filter "SR_*" | ForEach-Object { $_.Name.Substring(3) })
$DlssSel = if ($DlssVersion) { $DlssVersion } elseif ($State.dlssVersion) { $State.dlssVersion } else { "310.9.16" }
if ($DlssVersions -notcontains $DlssSel) { Fail "version DLSS inconnue : $DlssSel (disponibles : $($DlssVersions -join ', '))" }
$DlssSrc = KitFile "4_DLSS\SR_$DlssSel\nvngx_dlss.dll"
# NR (DLSS 5 Neural Rendering, chargee par Cheeky depuis le dossier d'ACE) : 310.9.16 compat-fp16 par defaut
# depuis le 17/10 (choix de la configuration de reference, provenance consignee dans le kit ; non signee), 310.8 en secours.
$NrVersions = @(Get-ChildItem (KitFile "4_DLSS") -Directory -Filter "NR_*" | ForEach-Object { $_.Name.Substring(3) })
$NrSel = if ($NrVersion) { $NrVersion } elseif ($State.nrVersion) { $State.nrVersion } else { "310.9.16" }
if ($NrVersions -notcontains $NrSel) { Fail "version NR inconnue : $NrSel (disponibles : $($NrVersions -join ', '))" }
$NrSrc = KitFile "4_DLSS\NR_$NrSel\nvngx_dlssnr.dll"
$RegFile = KitFile "5_Registre\RTX5090_toolkit_AcEvo.reg"
Log ("OK  modules : {0} ; DLSS SR {1} + NR {2}" -f ($SelModules -join ", "), $DlssSel, $NrSel) "Green"

# --- Mode calibration (CALIBRER.bat) ----------------------------------------------------------
if ($Op -in "Calibrate", "CalibPreview") {
    Log "`n--- Calibration du casque ---" "Cyan"
    $ord = @(Get-LayerEntries | Where-Object { $_.Machine })
    $tk = $ord | Where-Object { $_.Leaf -ieq $ToolkitLeaf } | Select-Object -First 1
    $ld = $ord | Where-Object { $_.Leaf -ieq $LeDourLeaf } | Select-Object -First 1
    if (-not $ld) { Fail "casque Le Dour non installe : lancer INSTALLER.bat d'abord (c'est lui qui mesure le casque)" }
    if ($tk -and $tk.Index -gt $ld.Index) { Fail "Toolkit est apres Le Dour dans la chaine OpenXR : les mesures seraient faussees. Lancer INSTALLER.bat d'abord" }
    $howTo = "lancer ACE en VR jusqu'au menu, attendre 10 secondes, quitter ACE, puis relancer la calibration"
    $logPath = if ($CalibLog) { $CalibLog } else { Join-Path $LeDourCfg "acevo.log" }
    if (-not (Test-Path $logPath)) { Fail "aucune mesure : $logPath absent. Il faut $howTo" }
    $txt = Get-Content $logPath
    $sysLine = $txt | Select-String 'Using OpenXR system: (.+)$' | Select-Object -Last 1
    $resLine = $txt | Select-String 'View\[0\] resolution: (\d+)x(\d+) ->' | Select-Object -Last 1
    $fovLine = $txt | Select-String 'View\[0\] FOV: L=(-?[\d.]+) R=(-?[\d.]+) U=(-?[\d.]+) D=(-?[\d.]+) ->' | Select-Object -Last 1
    if (-not $resLine -or -not $fovLine) { Fail "mesures incompletes dans $logPath. Il faut $howTo" }
    $sysName = if ($sysLine) { $sysLine.Matches[0].Groups[1].Value.Trim() } else { "casque inconnu" }
    $when = ($fovLine.Line -split ' \+')[0]
    $nw = [int]$resLine.Matches[0].Groups[1].Value
    $nh = [int]$resLine.Matches[0].Groups[2].Value
    $U = [double]::Parse($fovLine.Matches[0].Groups[3].Value, [Globalization.CultureInfo]::InvariantCulture)
    $D = [math]::Abs([double]::Parse($fovLine.Matches[0].Groups[4].Value, [Globalization.CultureInfo]::InvariantCulture))
    if ($nw -lt 1000 -or $nh -lt 1000 -or $U -lt 0.3 -or $U -gt 1.4 -or $D -lt 0.3 -or $D -gt 1.4) { Fail "mesures incoherentes (resolution ${nw}x${nh}, angles haut $U bas $D rad) dans $logPath" }
    if ($headset -and ($sysName -notmatch [regex]::Escape(($headset -replace '^Pimax\s*', '')))) {
        Log "ATTENTION la mesure concerne '$sysName' alors que le casque branche est '$headset' : relancer ACE avec ce casque avant de calibrer" "Yellow"
    }
    $tUp = if ($AngleUp -gt 0) { $AngleUp } else { $DefaultAngleUp }
    $tDown = if ($AngleDown -gt 0) { $AngleDown } else { $DefaultAngleDown }
    if ($tUp -lt 5 -or $tUp -gt 80 -or $tDown -lt 5 -or $tDown -gt 80) { Fail "angles gardes invalides (5 a 80 degres)" }
    $fovUp = Angle-Fov $tUp $U; $fovDown = Angle-Fov $tDown $D
    $ss = if ($Supersampling) { $Supersampling } else { Default-Ss $Gpu }
    if ($ss -lt 30 -or $ss -gt 200) { Fail "supersampling invalide : $ss (30 a 200 %)" }
    $r = Crop-Resolution $nw $nh $fovUp $fovDown $ss
    $mm = [ordered]@{ native_width = $nw; native_height = $nh }
    $new = @{ fov_up = $fovUp; fov_down = $fovDown; ss = $ss; w = $r.w; h = $r.h; m = $mm }
    Log "    casque mesure          : $sysName (mesure du $when)"
    Log ("    resolution native/oeil : {0}x{1}" -f $nw, $nh)
    Log ("    angles du casque       : haut {0:N1} deg, bas {1:N1} deg" -f ($U * $Deg), ($D * $Deg))
    Log ("    angles gardes          : haut {0:N1} deg, bas {1:N1} deg (reference : {2:N1} / {3:N1})" -f ($fovUp / 100 * $U * $Deg), ($fovDown / 100 * $D * $Deg), $DefaultAngleUp, $DefaultAngleDown)
    if ($fovUp -ge 100) { Log "    INFO casque moins haut que l'angle demande : pas de crop en haut" "Yellow" }
    if ($fovDown -ge 100) { Log "    INFO casque moins bas que l'angle demande : pas de crop en bas" "Yellow" }
    Log "    Toolkit                : fov_up=$fovUp fov_down=$fovDown (pourcentage de l'angle), supersampling $ss % ($($Gpu.Label))"
    Log ("    resolution forcee      : {0}x{1}" -f $new.w, $new.h)
    $cur = Get-ItemProperty $TkRegKey -ErrorAction SilentlyContinue
    if ($cur) { Log ("    avant -> apres         : fov {0}/{1} -> {2}/{3}, resolution {4}x{5} -> {6}x{7}" -f $cur.fov_up, $cur.fov_down, $fovUp, $fovDown, $cur.resolution_width, $cur.resolution_height, $new.w, $new.h) }
    $preview = [ordered]@{ headset = $sysName; measuredAt = $when; nativeWidth = $nw; nativeHeight = $nh; angleUpDeg = [math]::Round($U * $Deg, 1); angleDownDeg = [math]::Round($D * $Deg, 1)
        keptUpDeg = [math]::Round($fovUp / 100 * $U * $Deg, 1); keptDownDeg = [math]::Round($fovDown / 100 * $D * $Deg, 1); fov_up = $fovUp; fov_down = $fovDown; ss = $ss; width = $new.w; height = $new.h; gpu = $Gpu.Label
        current = $(if ($cur) { [ordered]@{ fov_up = $cur.fov_up; fov_down = $cur.fov_down; ss = $cur.performance_crop_supersampling; width = $cur.resolution_width; height = $cur.resolution_height } } else { $null })
        activeProfile = $State.activeProfile }
    if ($Op -eq "CalibPreview" -or $DryRun) { Log "`nApercu seulement : rien n'est ecrit." "Green"; End-Script 0 ([ordered]@{ calibration = $preview }) }

    if (-not (Test-Path $TkRegKey)) { Fail "reglages Toolkit d'ACE absents ($TkRegKey) : lancer INSTALLER.bat d'abord" }
    $bkDir = Join-Path $BackupRoot "$Stamp-calibration"; New-Item -ItemType Directory -Force $bkDir | Out-Null
    Invoke-Reg @("export", $TkRegPath, "$bkDir\toolkit_AcEvo_avant_calibration.reg", "/y") "sauvegarde avant calibration" | Out-Null
    Apply-ToolkitValues $new
    # format 2 (kit 3.1) : mesure + angles gardes ; le crop et la resolution sont recalcules a chaque lancement du kit.
    Write-Json ([ordered]@{
        format = 2; headset = $sysName; headset_usb = $headset; date = (Get-Date -Format "yyyy-MM-dd HH:mm"); measured_at = $when
        native_width = $nw; native_height = $nh; angle_up_rad = $U; angle_down_rad = $D; kept_up_deg = [math]::Round($tUp, 3); kept_down_deg = [math]::Round($tDown, 3)
        fov_up = $fovUp; fov_down = $fovDown }) $CalibFile
    if ($State.crop) { Log "INFO le reglage manuel du crop est remplace par le calcul de la mesure" "Yellow"; $State.Remove("crop") }
    if ($State.activeProfile) { Log "INFO le profil actif '$($State.activeProfile)' est desactive : la calibration reprend la main (le profil reste enregistre)" "Yellow"; $State.activeProfile = $null }
    # Une carte choisie a la main pour la calibration devient le choix memorise (sinon VERIFIER comparerait au mauvais profil).
    if ($GpuProfile) { $State.gpuChoice = $GpuProfile; if ($GpuProfile -eq "Custom") { $State.gpuPercent = $Gpu.Percent } }
    Save-State $State
    $chk = Get-ItemProperty $TkRegKey
    if ($chk.fov_up -ne $fovUp -or $chk.fov_down -ne $fovDown -or $chk.resolution_width -ne $new.w -or $chk.resolution_height -ne $new.h) { Fail "les valeurs relues dans le registre ne correspondent pas" }
    Log "`n=== CALIBRATION TERMINEE ===" "Green"
    Log "Sauvegarde des anciennes valeurs : $bkDir\toolkit_AcEvo_avant_calibration.reg"
    Log "Calibration enregistree : $CalibFile (reprise par INSTALLER et VERIFIER)"
    Log ("Relancer ACE, puis verifier dans le log ACE : 'recommended {0}x{1}' sur la ligne Pixel Density." -f $new.w, $new.h) "Yellow"
    End-Script 0 ([ordered]@{ calibration = $preview })
}

# --- Crop et resolution choisis a la main (onglet "Crop et resolution") -------------------------
# Preview : calcul seul ; Apply : ecrit les valeurs donnees ; Adopt : reprend ce qui a ete regle dans le menu
# Toolkit en jeu ; Reset : revient au calcul (mesure du casque ou reference). Le choix est memorise dans
# state.json : INSTALLER et VERIFIER le respectent au lieu de l'ecraser.
if ($Op -eq "Crop") {
    Log "`n--- Crop et resolution ---" "Cyan"
    $m = $Exp.m
    $cur = Get-ItemProperty $TkRegKey -ErrorAction SilentlyContinue
    $ssDefault = Default-Ss $Gpu
    $refUp = Angle-Fov $m.kept_up_deg $m.angle_up_rad; $refDown = Angle-Fov $m.kept_down_deg $m.angle_down_rad
    $explicit = $false
    switch ($Crop) {
        "Adopt" {
            if (-not $cur -or -not $cur.fov_up -or -not $cur.resolution_width) { Fail "aucun reglage Toolkit d'ACE a reprendre ($TkRegKey)" }
            $up = [int]$cur.fov_up; $down = [int]$cur.fov_down
            $ss = if ($cur.performance_crop_supersampling) { [int]$cur.performance_crop_supersampling } else { Round-Half (100 * $cur.resolution_width / $m.native_width) }
        }
        "Reset" { $up = $refUp; $down = $refDown; $ss = $ssDefault }
        default {
            $up = if ($CropUp) { $CropUp } else { $Exp.fov_up }
            $down = if ($CropDown) { $CropDown } else { $Exp.fov_down }
            # Profil d'avant le kit 3.1 : pas de cle supersampling, on la deduit de sa largeur.
            $ss = if ($Supersampling) { $Supersampling } elseif ($Exp.ss) { $Exp.ss } elseif ($Exp.profile) { Round-Half (100 * $Exp.w / $m.native_width) } else { $ssDefault }
        }
    }
    if ($up -lt 10 -or $up -gt 100 -or $down -lt 10 -or $down -gt 100) { Fail "crop invalide : haut $up %, bas $down % (10 a 100)" }
    if ($ss -lt 30 -or $ss -gt 200) { Fail "supersampling invalide : $ss % (30 a 200)" }
    $res = Crop-Resolution $m.native_width $m.native_height $up $down $ss
    # Apercu sans valeurs donnees : on montre les valeurs attendues telles quelles (profil, resolution reglee a la main).
    if ($Crop -eq "Preview" -and -not ($CropUp -or $CropDown -or $Supersampling)) { $res = @{ w = $Exp.w; h = $Exp.h } }
    if ($Crop -eq "Adopt" -and ([math]::Abs($cur.resolution_width - $res.w) -gt 1 -or [math]::Abs($cur.resolution_height - $res.h) -gt 1)) {
        Log ("INFO resolution {0}x{1} reglee a la main dans Toolkit (le calcul PrimaShock donnerait {2}x{3}) : gardee telle quelle" -f $cur.resolution_width, $cur.resolution_height, $res.w, $res.h) "Yellow"
        $res = @{ w = [int]$cur.resolution_width; h = [int]$cur.resolution_height }; $explicit = $true
    }
    $mp = $res.w * $res.h / 1e6
    $preview = [ordered]@{
        headset = $m.headset; measured = $m.measured; measuredAt = $m.date; nativeWidth = $m.native_width; nativeHeight = $m.native_height
        angleUpDeg = [math]::Round($m.angle_up_rad * $Deg, 1); angleDownDeg = [math]::Round($m.angle_down_rad * $Deg, 1)
        up = $up; down = $down; ss = $ss; ssDefault = $ssDefault; refUp = $refUp; refDown = $refDown
        keptUpDeg = [math]::Round($up / 100 * $m.angle_up_rad * $Deg, 1); keptDownDeg = [math]::Round($down / 100 * $m.angle_down_rad * $Deg, 1)
        width = $res.w; height = $res.h; megapixels = [math]::Round($mp, 2); pctNative = [math]::Round(100 * $res.w * $res.h / ($m.native_width * $m.native_height), 1)
        current = $(if ($cur) { [ordered]@{ fov_up = $cur.fov_up; fov_down = $cur.fov_down; ss = $cur.performance_crop_supersampling; width = $cur.resolution_width; height = $cur.resolution_height } } else { $null })
        source = $Exp.source; manual = $Exp.manual; activeProfile = $State.activeProfile; gpu = $Gpu.Label }
    Log ("    casque                 : {0} ({1}), natif {2}x{3}, angles {4:N1} / {5:N1} deg" -f $m.headset, $(if ($m.measured) { "mesure du $($m.date)" } else { "valeurs du kit" }), $m.native_width, $m.native_height, ($m.angle_up_rad * $Deg), ($m.angle_down_rad * $Deg))
    Log ("    crop                   : haut {0} % ({1:N1} deg), bas {2} % ({3:N1} deg) ; reference pour ce casque {4}/{5}" -f $up, $preview.keptUpDeg, $down, $preview.keptDownDeg, $refUp, $refDown)
    Log ("    supersampling          : {0} % (defaut {1} : {2} %)" -f $ss, $Gpu.Label, $ssDefault)
    Log ("    resolution par oeil    : {0}x{1} ({2:N1} Mpx, {3:N1} % des pixels natifs)" -f $res.w, $res.h, $mp, $preview.pctNative)
    if ($cur) { Log ("    actuel dans Toolkit    : {0}/{1}, SS {2}, {3}x{4}" -f $cur.fov_up, $cur.fov_down, $(if ($cur.performance_crop_supersampling) { "$($cur.performance_crop_supersampling) %" } else { "-" }), $cur.resolution_width, $cur.resolution_height) }
    if ($Crop -eq "Preview" -or $DryRun) { Log "`nApercu seulement : rien n'est ecrit." "Green"; End-Script 0 ([ordered]@{ crop = $preview }) }

    $e = @{ fov_up = $up; fov_down = $down; ss = $ss; w = $res.w; h = $res.h; m = $m }
    if ($Crop -ne "Adopt") {
        if (-not (Test-Path $TkRegKey)) { Fail "reglages Toolkit d'ACE absents ($TkRegKey) : lancer l'installation d'abord" }
        $bkDir = Join-Path $BackupRoot "$Stamp-crop"; New-Item -ItemType Directory -Force $bkDir | Out-Null
        Invoke-Reg @("export", $TkRegPath, "$bkDir\toolkit_AcEvo_avant_crop.reg", "/y") "sauvegarde avant changement du crop" | Out-Null
        Apply-ToolkitValues $e
        $chk = Get-ItemProperty $TkRegKey
        if ($chk.fov_up -ne $up -or $chk.fov_down -ne $down -or $chk.resolution_width -ne $res.w -or $chk.resolution_height -ne $res.h -or $chk.performance_crop_supersampling -ne $ss) { Fail "les valeurs relues dans le registre ne correspondent pas" }
        Log "OK  Toolkit : crop $up/$down, supersampling $ss %, resolution $($res.w)x$($res.h) (anciennes valeurs : $bkDir)" "Green"
    } else { Log "OK  reglages actuels du Toolkit repris : crop $up/$down, supersampling $ss %, $($res.w)x$($res.h)" "Green" }
    if ($Crop -eq "Reset") { $State.Remove("crop"); Log "OK  reglage manuel oublie : retour au calcul ($(if ($m.measured) { "mesure $($m.headset)" } else { 'reference Dream Air' }))" "Green" }
    else {
        $cc = [ordered]@{ up = $up; down = $down; ss = $ss; headset = $m.headset; headset_usb = $headset; date = (Get-Date -Format "yyyy-MM-dd HH:mm"); source = $Crop }
        if ($explicit) { $cc.width = $res.w; $cc.height = $res.h }
        $State.crop = $cc
        Log "OK  choix memorise sur ce PC : INSTALLER et VERIFIER le respectent" "Green"
    }
    if ($State.activeProfile) {
        if ($UpdateActiveProfile -and (Update-ProfileCrop $State.activeProfile $e)) { Log "OK  profil actif '$($State.activeProfile)' mis a jour (crop, supersampling, resolution ; le reste du profil ne change pas)" "Green" }
        else { Log "INFO le profil actif '$($State.activeProfile)' est desactive (il garde ses anciennes valeurs, il reste enregistre)" "Yellow"; $State.activeProfile = $null }
    }
    Save-State $State
    Log "Relancer ACE, puis verifier dans le log ACE : 'recommended $($res.w)x$($res.h)' sur la ligne Pixel Density." "Yellow"
    End-Script 0 ([ordered]@{ crop = $preview })
}

# --- Definition des etapes : description + action + controle ----------------------------------
$CheekyGameFiles = @("dxgi.dll", "CheekyFoveatedDLSS\CheekyFoveatedDLSSHost.dll", "CheekyFoveatedDLSS\CheekyFoveatedDLSSRuntime.dll", "CheekyFoveatedDLSS\Vulkan\Cheeky.json")
$PrimaDll = KitFile "2_OpenXR-Toolkit\XR_APILAYER_MBUCCHIA_toolkit.dll"

$StepDefs = [ordered]@{}
$StepDefs["prereq"] = @{
    Name = "0 Prerequis Visual C++ 2015-2022 x64 (>= $VcMinVersion)"
    Describe = { $v = Vc-Version; if ($v -and $v -ge $VcMinVersion) { Log "    deja installe (version $v)" } else { Log "    version actuelle '$v' : vc_redist.x64.exe /install /quiet" } }
    Action = {
        $v = Vc-Version
        if ($v -and $v -ge $VcMinVersion) { Log "    deja installe (version $v)" }
        else { Run-Installer (KitFile "0_Prerequis\vc_redist.x64.exe") @("/install", "/quiet", "/norestart") @(0, 1638, 3010) | Out-Null }
    }
    Verify = {
        $v = Vc-Version
        if (-not $v) { "Visual C++ Redistributable x64 absent (requis par Toolkit et Le Dour)" }
        elseif ($v -lt $VcMinVersion) { "Visual C++ Redistributable x64 trop ancien : $v (minimum $VcMinVersion)" }
    }
}
$StepDefs["cheeky"] = @{
    Name = "1 Cheeky 0.5.5"
    Describe = {
        $dx = Join-Path $AcePath "dxgi.dll"
        $foreignDxgi = (Test-Path $dx) -and -not (Is-CheekyLoader $dx)
        foreach ($f in $CheekyGameFiles) {
            $d = Join-Path $AcePath $f
            $state = if ($f -eq "dxgi.dll" -and $foreignDxgi) { "autre mod ($(FileId $dx)) : mis en quarantaine, puis Cheeky copie" }
                     elseif (SameFile (KitFile "1_Cheeky\jeu\$f") $d) { "deja identique" } elseif (Test-Path $d) { "sera remplace (sauvegarde)" } else { "sera cree" }
            Log "    $f : $state"
        }
        if (Test-Path (Join-Path $AcePath "dxgi2.dll")) { Log "    dxgi2.dll : mis en quarantaine (Cheeky le chargerait en chaine)" "Yellow" }
        $v = Join-Path $AcePath "version.dll"
        if (Is-CheekyLoader $v) { Log "    version.dll : ancien chargeur Cheeky ($(FileId $v)), mis en quarantaine" "Yellow" }
        elseif (Test-Path $v) { Log "    version.dll : autre mod ($(FileId $v)), mis en quarantaine (absent de la config validee)" "Yellow" }
        Get-ChildItem $AcePath -Filter "CheekyFoveatedDLSS*.addon*" -ErrorAction SilentlyContinue | ForEach-Object { Log "    $($_.Name) : ancien add-on ReShade de Cheeky, mis en quarantaine" "Yellow" }
        $ini = Join-Path $AcePath "CheekyFoveatedDLSS\CheekyFoveatedDLSS.ini"
        Log ("    CheekyFoveatedDLSS.ini : " + $(if (Test-Path $ini) { "conserve (deja present)" } else { "sera cree" }))
        Log "    CheekyOpenXRSetup.exe /VERYSILENT"
        Stale-CheekyLayers | ForEach-Object { Log "    couche obsolete ou en double, desactivee : $($_.Name)" "Yellow" }
    }
    Action = {
        # Notice Cheeky : ne jamais ecraser le dxgi.dll d'un autre mod ; un seul chargeur Cheeky.
        $dx = Join-Path $AcePath "dxgi.dll"
        if ((Test-Path $dx) -and -not (Is-CheekyLoader $dx)) { Put-Aside $dx "dxgi.dll d'un autre mod ($(FileId $dx))" }
        $dx2 = Join-Path $AcePath "dxgi2.dll"
        if (Test-Path $dx2) { Put-Aside $dx2 "dxgi2.dll ($(FileId $dx2)), serait charge en chaine par Cheeky" }
        # version.dll : absent de la config validee (ancien chargeur Cheeky = double chargement ; autre mod = conflit).
        $v = Join-Path $AcePath "version.dll"
        if (Is-CheekyLoader $v) { Put-Aside $v "ancien chargeur Cheeky ($(FileId $v)), deux chargeurs interdits" }
        elseif (Test-Path $v) { Put-Aside $v "version.dll d'un autre mod ($(FileId $v)), absent de la config validee" }
        Get-ChildItem $AcePath -Filter "CheekyFoveatedDLSS*.addon*" -ErrorAction SilentlyContinue | ForEach-Object { Put-Aside $_.FullName "ancien add-on ReShade de Cheeky" }

        Copy-Item (KitFile "1_Cheeky\jeu\dxgi.dll") $AcePath -Force
        $dst = Join-Path $AcePath "CheekyFoveatedDLSS"
        New-Item -ItemType Directory -Force "$dst\Vulkan" | Out-Null
        Copy-Item (KitFile "1_Cheeky\jeu\CheekyFoveatedDLSS\CheekyFoveatedDLSSHost.dll"), (KitFile "1_Cheeky\jeu\CheekyFoveatedDLSS\CheekyFoveatedDLSSRuntime.dll") $dst -Force
        Copy-Item (KitFile "1_Cheeky\jeu\CheekyFoveatedDLSS\Vulkan\Cheeky.json") "$dst\Vulkan" -Force
        if (-not (Test-Path "$dst\CheekyFoveatedDLSS.ini")) { Copy-Item (KitFile "1_Cheeky\jeu\CheekyFoveatedDLSS\CheekyFoveatedDLSS.ini") $dst }
        # Laisser a l'antivirus le temps d'agir : un fichier supprime ici doit etre signale clairement.
        Start-Sleep -Seconds 3
        foreach ($f in $CheekyGameFiles) { $d = Join-Path $AcePath $f; if (-not (Test-Path $d)) { Fail "$d a disparu juste apres la copie : $AvHint" } }

        Run-Installer (KitFile "1_Cheeky\CheekyOpenXRSetup.exe") @("/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART") | Out-Null
        Log "    couche Cheeky attendue : $(CheekyJson)"
        Enable-Layer (CheekyJson)
        foreach ($e in Stale-CheekyLayers) { Set-ItemProperty -Path $e.Key -Name $e.Name -Value 1; Log "    couche Cheeky obsolete ou en double desactivee : $($e.Name)" "Yellow" }
    }
    Verify = {
        foreach ($f in $CheekyGameFiles) {
            $d = Join-Path $AcePath $f
            if (-not (Test-Path $d)) { "fichier jeu absent : $d ($(if ($MissingHint) { $MissingHint } else { $AvHint }))" }
            elseif (-not (SameFile (KitFile "1_Cheeky\jeu\$f") $d)) { "fichier jeu different du kit : $d" }
        }
        $v = Join-Path $AcePath "version.dll"
        if (Is-CheekyLoader $v) { "ancien chargeur Cheeky version.dll present dans ACE ($(FileId $v)) : Cheeky serait charge deux fois" }
        elseif (Test-Path $v) { "version.dll d'un autre mod present dans ACE ($(FileId $v)) : absent de la config validee, risque de conflit avec Cheeky" }
        if (Test-Path (Join-Path $AcePath "dxgi2.dll")) { "dxgi2.dll present dans ACE (un autre mod serait charge en chaine par Cheeky)" }
        Layer-Problems "Cheeky" (CheekyJson) "CheekyOpenXRLayer.dll"
        Stale-CheekyLayers | ForEach-Object { "couche Cheeky obsolete ou en double active : $($_.Name)" }
    }
}
$StepDefs["dlss"] = @{
    Name = "2 DLSS (SR $DlssSel + NR $NrSel)"
    Describe = {
        foreach ($pair in @(@($DlssSrc, "nvngx_dlss.dll"), @($NrSrc, "nvngx_dlssnr.dll"))) {
            $d = Join-Path $AcePath $pair[1]
            $s = if (SameFile $pair[0] $d) { "deja identique" } elseif (Test-Path $d) { "sera remplace (sauvegarde) : actuel $(FileId $d)" } else { "sera cree" }
            Log "    $($pair[1]) : $s"
        }
    }
    Action = { Copy-Item $DlssSrc (Join-Path $AcePath "nvngx_dlss.dll") -Force; Copy-Item $NrSrc (Join-Path $AcePath "nvngx_dlssnr.dll") -Force }
    Verify = {
        foreach ($pair in @(@($DlssSrc, "nvngx_dlss.dll"), @($NrSrc, "nvngx_dlssnr.dll"))) {
            $d = Join-Path $AcePath $pair[1]
            if (-not (Test-Path $d)) { "$d absent ($(if ($MissingHint) { $MissingHint } else { $AvHint }))" }
            elseif (-not (SameFile $pair[0] $d)) { "$d different de la version choisie ($(FileId $d))" }
        }
    }
}
$StepDefs["toolkit"] = @{
    Name = "3 OpenXR Toolkit 1.3.2 + DLL PrimaShock"
    Describe = {
        Log ("    MSI : " + $(if (Get-Uninstall '^OpenXR-Toolkit$') { "Toolkit deja installe, MSI saute" } else { "msiexec /i OpenXR-Toolkit-1.3.2.msi /qn" }))
        Log ("    DLL ($(ToolkitDll)) : " + $(if (SameFile $PrimaDll (ToolkitDll)) { "PrimaShock deja en place" } else { "remplacee par PrimaShock (l'actuelle sauvegardee)" }))
    }
    Action = {
        if (-not (Get-Uninstall '^OpenXR-Toolkit$')) { Run-Installer "msiexec.exe" @("/i", "`"$(KitFile '2_OpenXR-Toolkit\OpenXR-Toolkit-1.3.2.msi')`"", "/qn", "/norestart") | Out-Null }
        else { Log "    Toolkit deja installe, MSI saute" }
        $json = ToolkitJson
        $dir = Split-Path $json
        Log "    dossier Toolkit : $dir"
        if (-not (Test-Path $dir)) { Fail "dossier Toolkit introuvable apres installation : $dir" }
        $dll = Join-Path $dir "XR_APILAYER_MBUCCHIA_toolkit.dll"
        if (-not (SameFile $PrimaDll $dll)) {
            $orig = Join-Path $dir "XR_APILAYER_MBUCCHIA_toolkit_original.dll"
            if ((Test-Path $dll) -and -not (Test-Path $orig)) { Copy-Item $dll $orig }
            Copy-Item $PrimaDll $dll -Force
        }
        Enable-Layer $json
    }
    Verify = {
        if (-not (SameFile $PrimaDll (ToolkitDll))) { "DLL Toolkit en place ($(ToolkitDll)) n'est pas la DLL PrimaShock" }
        Layer-Problems "Toolkit" (ToolkitJson) "XR_APILAYER_MBUCCHIA_toolkit.dll"
    }
}
$StepDefs["helmet"] = @{
    Name = "4 Casque Le Dour 0.5.0"
    Describe = {
        Log "    Setup /VERYSILENT"
        foreach ($f in "settings.json", "acevo_settings.json") { $s = if (SameFile (KitFile "3_Helmet_LeDour\config\$f") (Join-Path $LeDourCfg $f)) { "deja identique" } elseif ($f -eq "acevo_settings.json" -and (Test-Path (Join-Path $LeDourCfg $f))) { "conserve (reglages du casque deja presents)" } else { "sera cree ou remplace (sauvegarde)" }; Log "    %LOCALAPPDATA%\...\$f : $s" }
    }
    Action = {
        Run-Installer (KitFile "3_Helmet_LeDour\XR_APILAYER_MLEDOUR_fov_crop-0.5.0-x64-Setup.exe") @("/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART") | Out-Null
        Log "    couche Le Dour attendue : $(LeDourJson)"
        Enable-Layer (LeDourJson)
        New-Item -ItemType Directory -Force $LeDourCfg | Out-Null
        Copy-Item (KitFile "3_Helmet_LeDour\config\settings.json") $LeDourCfg -Force
        # Les reglages du casque deja presents (distance, image...) sont conserves ; seul le crop Le Dour est remis a 0.
        $a = Join-Path $LeDourCfg "acevo_settings.json"
        $j = Read-Json $a
        if ($j) {
            foreach ($c in "crop_left_percent", "crop_right_percent", "crop_top_percent", "crop_bottom_percent") { $j.$c = 0 }
            if (-not $j.enabled) { $j.enabled = $true }
            Write-Json $j $a
        } else {
            if (Test-Path $a) { Quarantine-Path $a "reglages du casque illisibles (JSON invalide), remplaces par le modele du kit" }
            Copy-Item (KitFile "3_Helmet_LeDour\config\acevo_settings.json") $LeDourCfg -Force
        }
    }
    Verify = {
        Layer-Problems "Le Dour" (LeDourJson) "XR_APILAYER_MLEDOUR_fov_crop.dll"
        $g = Join-Path $LeDourCfg "settings.json"
        if (-not (Test-Path $g) -or (Get-Content $g -Raw | ConvertFrom-Json).enabled) { "settings.json global absent ou ACTIF (couperait tous les jeux VR) : $g" }
        $a = Join-Path $LeDourCfg "acevo_settings.json"
        if (-not (Test-Path $a)) { "acevo_settings.json absent : $a" }
        else {
            $j = Get-Content $a -Raw | ConvertFrom-Json
            if (($j.crop_top_percent + $j.crop_bottom_percent + $j.crop_left_percent + $j.crop_right_percent) -ne 0) { "acevo_settings.json : crop Le Dour non nul (double crop avec Toolkit)" }
            if (-not $j.helmet_overlay.enabled) { "INFO casque de pilote virtuel masque (choix de l'utilisateur, case du tableau de bord)" }
        }
    }
}
$StepDefs["registry"] = @{
    Name = "5 Registre Toolkit ($($Gpu.Label), crop $($Exp.fov_up)/$($Exp.fov_down)$(if ($Exp.ss) { ", SS $($Exp.ss) %" }), ${ResW}x${ResH})"
    Describe = {
        Log "    reg import $(Split-Path $RegFile -Leaf) (couleurs, nettete, overlay)"
        if ($Exp.profile) { Log "    puis profil '$($State.activeProfile)' applique (toutes ses valeurs)" }
        else { Log "    puis crop fov_up=$($Exp.fov_up) fov_down=$($Exp.fov_down), supersampling $($Exp.ss) %, resolution ${ResW}x${ResH} : $($Exp.source)" }
    }
    Action = {
        $rc = Invoke-Reg @("import", $RegFile) "reglages Toolkit"
        if ($rc -ne 0) { Fail "import du registre Toolkit echoue (code $rc)" }
        if ($Exp.profile) { Apply-Profile $Exp.profile $AcePath; Log "    profil '$($State.activeProfile)' applique" }
        else { Apply-ToolkitValues $Exp; Log "    crop et resolution appliques : $($Exp.source)" }
    }
    Verify = {
        $k = Get-ItemProperty $TkRegKey -ErrorAction SilentlyContinue
        if (-not $k) { "cle $TkRegKey absente" }
        else {
            $expect = [ordered]@{ fov_type = 1; fov_up = $Exp.fov_up; fov_down = $Exp.fov_down; override_resolution = 1; resolution_width = $ResW; resolution_height = $ResH }
            if ($Exp.ss) { $expect.performance_crop_supersampling = $Exp.ss }
            $diff = @(foreach ($n in $expect.Keys) { if ($k.$n -ne $expect[$n]) { "$n = $($k.$n) (attendu $($expect[$n]), $($Exp.source))" } })
            $diff
            # Ecart typique : crop ou supersampling regles dans le menu Toolkit en jeu (CTRL+F2).
            if ($diff.Count) { "INFO reglages changes dans le menu Toolkit en jeu ? Pour les garder : onglet Crop et resolution > Reprendre les reglages actuels du Toolkit (ou install.ps1 -Crop Adopt)" }
            foreach ($n in $k.PSObject.Properties.Name) { if ($n -like "elhydro*") { "cle NLSG residuelle : $n" } }
        }
        if ($NeedsCalibration) { "INFO casque '$($script:HeadsetModel)' pas encore mesure : valeurs Dream Air appliquees en attendant. Lancer ACE en VR jusqu'au menu, quitter, puis onglet Crop et resolution > Mesurer le casque" }
    }
}
$StepDefs["order"] = @{
    Name = "6 Ordre des couches (Toolkit, puis Le Dour, puis Cheeky)"
    Describe = { $p = @(& $StepDefs["order"].Verify); Log ("    ordre actuel : " + $(if ($p.Count) { "Le Dour puis Cheeky seront reinscrits en dernier" } else { "deja correct" })) }
    Action = {
        # Le chargeur OpenXR suit l'ordre d'inscription : on reinscrit Le Dour puis Cheeky en dernier.
        foreach ($json in (LeDourJson), (CheekyJson)) {
            $e = Layer-Entry $json
            if (-not $e) { Fail "couche absente du registre : $json" }
            Remove-ItemProperty -Path $e.Key -Name $e.Name
            New-ItemProperty -Path $e.Key -Name $e.Name -Value 0 -PropertyType DWord | Out-Null
        }
    }
    Verify = {
        $t = Layer-Entry (ToolkitJson); $l = Layer-Entry (LeDourJson); $c = Layer-Entry (CheekyJson)
        if (-not $l -or -not $c) { "couche Le Dour ou Cheeky absente du registre" }
        elseif ($l.Index -gt $c.Index) { "Cheeky est AVANT Le Dour : ACE plantera au demarrage VR" }
        if ($t -and $l -and $t.Index -gt $l.Index) { "Toolkit est APRES Le Dour (ordre different de la config validee)" }
    }
}
# Etapes retenues selon les modules choisis.
$StepIds = @()
if ($SelModules -contains "Toolkit" -or $SelModules -contains "Helmet") { $StepIds += "prereq" }
if ($SelModules -contains "Cheeky") { $StepIds += "cheeky" }
if ($SelModules -contains "Dlss") { $StepIds += "dlss" }
if ($SelModules -contains "Toolkit") { $StepIds += "toolkit" }
if ($SelModules -contains "Helmet") { $StepIds += "helmet" }
if ($SelModules -contains "Toolkit") { $StepIds += "registry" }
if ($SelModules -contains "Cheeky" -and $SelModules -contains "Helmet") { $StepIds += "order" }
$Steps = @($StepIds | ForEach-Object { $StepDefs[$_] })

# --- Mode verification ------------------------------------------------------------------------
if ($Op -eq "Verify") {
    Log "`n--- Controle de l'etat du PC ---" "Cyan"
    $allOk = $true; $stepResults = @()
    foreach ($s in $Steps) {
        $probs = @(& $s.Verify)
        $real = @($probs | Where-Object { $_ -notlike "INFO*" })
        if ($real.Count) { $allOk = $false; Log "ECART  $($s.Name)" "Red"; $probs | ForEach-Object { Log "       - $_" "Red" } }
        else { Log "OK     $($s.Name)" "Green"; $probs | ForEach-Object { Log "       - $_" "Yellow" } }
        $stepResults += [ordered]@{ name = $s.Name; ok = (-not $real.Count); problems = @($probs) }
    }
    if ($allOk) { Log "`nRESULTAT : le PC correspond au kit." "Green" } else { Log "`nRESULTAT : ecarts trouves (voir ci-dessus). Relancer INSTALLER.bat pour corriger." "Red" }
    $c = Get-Calibration
    End-Script 0 ([ordered]@{
        ok = $allOk; acePath = $AcePath; runtime = $Runtime; headset = $headset; headsetModel = $script:HeadsetModel; antivirus = @($ThirdPartyAv)
        gpu = [ordered]@{ detected = $Gpu.Detected; profile = $Gpu.Name; label = $Gpu.Label; factor = $Gpu.Factor; source = $Gpu.Source; percent = $Gpu.Percent; ssDefault = (Default-Ss $Gpu) }
        expected = [ordered]@{ fov_up = $Exp.fov_up; fov_down = $Exp.fov_down; ss = $Exp.ss; width = $ResW; height = $ResH; source = $Exp.source; manual = $Exp.manual }
        calibration = $c; needsCalibration = $NeedsCalibration; activeProfile = $State.activeProfile; crop = $State.crop; helmet = (Get-HelmetState)
        modules = @($SelModules); dlssVersion = $DlssSel; dlssVersions = @($DlssVersions); nrVersion = $NrSel; nrVersions = @($NrVersions); originBackup = $State.originBackup; steps = $stepResults })
}

# --- Installation propre : nettoyage des residus d'abord --------------------------------------
if ($Clean) {
    Log "`n--- Installation propre : residus des anciennes versions ---" "Cyan"
    $res = @(Scan-Residues $AcePath | Where-Object { $_.default })
    Show-Residues $res
}

# --- Mode essai a blanc -----------------------------------------------------------------------
if ($DryRun) {
    Log "`n--- Ce qui serait fait (rien n'est modifie) ---" "Cyan"
    Log "Sauvegarde dans : $(Join-Path $BackupRoot $Stamp)$(if (-not $State.originBackup) { ' (deviendra la sauvegarde de l''etat d''origine)' })"
    foreach ($s in $Steps) { Log "`n[$($s.Name)]" "Cyan"; & $s.Describe }
    Log "`nFin de l'essai a blanc. Journal : $LogFile" "Green"
    End-Script 0
}

# --- Installation -------------------------------------------------------------------------------
Log "`n--- Sauvegarde ---" "Cyan"
$Bk = New-Backup $AcePath -CanBeOrigin
if ($Clean -and $res.Count) { Log "`n--- Nettoyage des residus ---" "Cyan"; Apply-Residues $res }
foreach ($s in $Steps) {
    Log "`n[$($s.Name)]" "Cyan"
    try { & $s.Action } catch { Fail "$($s.Name) : $($_.Exception.Message)" }
    $probs = @(& $s.Verify)
    $real = @($probs | Where-Object { $_ -notlike "INFO*" })
    if ($real.Count) { $real | ForEach-Object { Log "    - $_" "Red" }; Fail "controle de l'etape '$($s.Name)'" }
    $probs | ForEach-Object { Log "    - $_" "Yellow" }
    Log "OK  $($s.Name)" "Green"
}
$State.acePath = $AcePath; $State.modules = @($SelModules); $State.dlssVersion = $DlssSel; $State.nrVersion = $NrSel; $State.installed = $true
$State.lastInstall = (Get-Date -Format "yyyy-MM-dd HH:mm"); $State.kitVersion = $KitVersion
if ($GpuProfile) { $State.gpuChoice = $GpuProfile; if ($GpuProfile -eq "Custom") { $State.gpuPercent = $Gpu.Percent } }
Save-State $State

Log "`n=== INSTALLATION TERMINEE : $($Steps.Count)/$($Steps.Count) etapes OK ===" "Green"
Log "Sauvegarde de l'etat precedent : $Bk"
if ($script:QSession) { Log "Fichiers mis en quarantaine (reversible) : $($script:QSession.Dir)" }
Log "`nIl reste l'etape 7, a faire a la main dans ACE (menu VR) :" "Yellow"
Log "  - Pixel Density : 90 %" "Yellow"
Log "  - DLSS : Balanced" "Yellow"
Log "  - Eye tracked foveated rendering : active" "Yellow"
Log "Puis verifier dans le log ACE : 'recommended ${ResW}x${ResH}' sur la ligne Pixel Density."
if ($NeedsCalibration) {
    Log "`nCASQUE '$($script:HeadsetModel)' : les valeurs appliquees sont celles du Dream Air, a mesurer :" "Yellow"
    Log "  1. lancer ACE en VR jusqu'au menu, attendre 10 secondes, quitter ACE" "Yellow"
    Log "  2. onglet Crop et resolution > Mesurer le casque (ou CALIBRER.bat)" "Yellow"
}
if ($DlssSel -eq "310.9.16") { Log "INFO DLSS SR 310.9.16 : version plus recente que celle validee le 13/10 (310.9.1). Si un probleme apparait avec Cheeky, reinstaller avec la 310.9.1." "Yellow" }
if ($NrSel -eq "310.9.16") { Log "INFO DLSS 5 NR 310.9.16 (compat-fp16, non signee) : a valider en jeu avec Cheeky (F8 > NR). En cas de souci, reinstaller avec la NR 310.8." "Yellow" }
End-Script 0
