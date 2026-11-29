param(
    [ValidateSet('Status','Save','Plan','Launch','Restore')][string]$Action='Status',
    [string]$SettingsFile='', [string]$AcePath='', [string]$OutJson='',
    [string]$StateRoot='', # isolated state directory for integration tests / portable sessions
    [string]$OrigSid='', [switch]$NoPause, [switch]$NoElevate
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'quadview-core.ps1')
$root=if($StateRoot){[IO.Path]::GetFullPath($StateRoot)}else{Join-Path $env:LOCALAPPDATA 'ACE_VR_Kit\quadview'}
$payload=Join-Path (Split-Path $PSScriptRoot) '8_QuadView'
$journal=Join-Path $root 'active-session.json'
$lock=$null; $exitCode=0
function Qv-Result($Value) { if($OutJson){Qv-WriteJson $Value $OutJson} }
function Qv-Game {
    if($AcePath) { $candidate=$AcePath }
    else {
        $state=Qv-ReadJson (Join-Path $env:LOCALAPPDATA 'ACE_VR_Kit\state.json')
        $candidate=$state.acePath
        if(-not $candidate) {
            $steam=(Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
            if($steam) {
                $libs=@($steam)
                $vdf=Join-Path $steam 'steamapps\libraryfolders.vdf'
                if(Test-Path $vdf) { foreach($m in [regex]::Matches([IO.File]::ReadAllText($vdf),'"path"\s+"([^"]+)"')){$libs+=($m.Groups[1].Value -replace '\\\\','\')} }
                foreach($lib in $libs) { $test=Join-Path $lib 'steamapps\common\Assetto Corsa EVO'; if(Test-Path (Join-Path $test 'AssettoCorsaEVO.exe')){$candidate=$test;break} }
            }
        }
    }
    if(-not $candidate -or -not (Test-Path -LiteralPath (Join-Path $candidate 'AssettoCorsaEVO.exe'))) { throw 'Choisir le dossier ACE dans le tableau de bord.' }
    [IO.Path]::GetFullPath($candidate)
}
function Qv-PayloadCheck {
    $manifest=Qv-ReadJson (Join-Path $payload 'integrity.json')
    if(-not $manifest) { throw 'integrity.json QuadView absent.' }
    foreach($entry in $manifest.files) {
        $file=Join-Path $payload $entry.path
        if(-not (Test-Path -LiteralPath $file) -or (Get-FileHash -LiteralPath $file).Hash -ne $entry.sha256) { throw "Fichier QuadView absent ou modifie : $($entry.path)" }
    }
    return $manifest
}
try {
    $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $elevated=(New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if($OrigSid -and $OrigSid -ne $sid) { throw 'QuadView doit utiliser le meme compte Windows que le kit.' }
    if($Action -eq 'Launch'){Qv-CheckLaunchUser $elevated}
    # Recovery and saving a corrected form must still work if stored settings are damaged.
    $config=Qv-Defaults
    if($Action -eq 'Status' -or ($Action -in @('Plan','Launch') -and -not $SettingsFile)){$config=Qv-ReadConfig $root}
    $caps=if($Action -eq 'Restore'){$null}else{Qv-Capabilities $root}
    if($Action -eq 'Status') {
        $chain='';$notes=@();$errorPlan=''
        try{$plan=Qv-LayerPlan @(Qv-Registrations) $config;$chain=$plan.chain;$notes=$plan.notes}catch{$errorPlan=$_.Exception.Message}
        $last=Get-ChildItem (Join-Path $root 'runs') -Filter 'ace.log' -Recurse -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        $tracking='Pas encore mesure';$atlas='';$lastRun='';$gpu='Pas de mesure GPU dans le dernier journal.'
        if($last){$lastRun=$last.DirectoryName;$lines=Get-Content -LiteralPath $last.FullName;$atlas=($lines | Select-String 'atlas-fix v2:' | Select-Object -Last 1).Line;if($lines -match 'gaze: first tracked sample'){$tracking='Regard suivi au dernier lancement'}elseif($config.gaze){$tracking='Aucun regard suivi dans le dernier journal'}}
        if($last){$sample=($lines | Select-String 'views4 gpu:' | Select-Object -Last 1).Line;if($sample){$gpu=$sample}}
        $lastResult=Get-ChildItem (Join-Path $root 'runs') -Filter 'launch-result.json' -Recurse -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        $lastLaunch=if($lastResult){Qv-ReadJson $lastResult.FullName}else{$null}
        Qv-Result ([ordered]@{ok=$true;settings=$config;capabilities=$caps;pending=(Test-Path $journal);chain=$chain;notes=$notes;planError=$errorPlan;tracking=$tracking;gpu=$gpu;atlas=$atlas;lastRun=$lastRun;lastLaunch=$lastLaunch;elevated=$elevated;dataDir=$root})
    } else {
        [IO.Directory]::CreateDirectory($root) | Out-Null
        try{$lock=[IO.File]::Open((Join-Path $root 'session.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)}catch{throw 'Une operation QuadView est deja en cours. Fermer ACE pour terminer la session.'}
        Qv-CheckClosed
        if($Action -eq 'Launch' -and (Test-Path $journal)){Qv-RestoreSession $journal}
        if($Action -eq 'Save') {
            if(-not $SettingsFile -or -not (Test-Path -LiteralPath $SettingsFile)){throw 'Reglages manquants.'}
            $inputConfig=Qv-ReadJson $SettingsFile
            if(-not $inputConfig){throw 'Reglages vides.'}
            $resolved=Qv-Resolve (Qv-Validate $inputConfig) $caps;$config=$resolved.settings
            if(Test-Path $journal){Qv-RestoreSession $journal}
            if(-not $config.enabled) {
                Qv-RestoreSession $journal
                $game=Qv-Game; Qv-LegacyRestore $game (Join-Path $root 'legacy-backups')
            }
            Qv-WriteJson $config (Join-Path $root 'settings.json')
            Write-Output 'OK Reglages QuadView enregistres. Effet au prochain lancement depuis cet onglet.'
            $resolved.notes | ForEach-Object {Write-Output $_}
            Qv-Result @{ok=$true;settings=$config;notes=$resolved.notes}
        } elseif($Action -eq 'Restore') {
            Qv-RestoreSession $journal; $game=Qv-Game; Qv-LegacyRestore $game (Join-Path $root 'legacy-backups')
            Write-Output 'OK Cheeky et Toolkit restaures.'; Qv-Result @{ok=$true}
        } else {
            $game=Qv-Game
            if($SettingsFile){$inputConfig=Qv-ReadJson $SettingsFile;if(-not $inputConfig){throw 'Reglages manquants.'};$config=Qv-Validate $inputConfig}
            if(Test-Path $journal){throw 'Restaurer la session interrompue avant de verifier ce lancement.'}
            $resolved=Qv-Resolve $config $caps;$config=$resolved.settings
            $useCheeky=-not $config.enabled -and $config.cheekyMode -in @('SR','NR','SR_NR')
            Qv-CheckProxies $game $useCheeky
            $plan=Qv-LayerPlan @(Qv-Registrations) $config
            $cheekyPlan=$null
            if($useCheeky){$cheekyPlan=Qv-CheekyPlan $game $config}
            if(@($plan.layers.name) -contains 'XR_APILAYER_MLEDOUR_fov_crop'){
                $helmetConfig=Join-Path $env:LOCALAPPDATA 'XR_APILAYER_MLEDOUR_fov_crop\acevo_settings.json'
                if(-not (Test-Path $helmetConfig)){throw 'Configuration Le Dour pour ACE absente : installer le module du kit ou le decocher.'}
                Qv-CheckHelmet (Qv-ReadJson $helmetConfig)
            }
            if($Action -eq 'Launch' -and -not (Get-Process steam -ErrorAction SilentlyContinue)){throw 'Demarrer Steam avant ACE.'}
            if($config.enabled){
                $metadata=Qv-PayloadCheck
                Qv-CheckGameBuild $game $metadata.aceSha256
                if(-not $caps.known){throw 'Resolution du casque inconnue : utiliser Mesurer le casque dans Crop et resolution avant QuadView.'}
            }
            $run=Join-Path $root ('runs\'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff')+'-'+[guid]::NewGuid().ToString('N').Substring(0,6))
            [IO.Directory]::CreateDirectory($run) | Out-Null
            $psi=New-Object Diagnostics.ProcessStartInfo
            $psi.FileName=Join-Path $game 'AssettoCorsaEVO.exe';$psi.Arguments='-vr';$psi.WorkingDirectory=$game
            $psi.UseShellExecute=$false
            $psi.EnvironmentVariables['SteamAppId']='3058630';$psi.EnvironmentVariables['SteamGameId']='3058630'
            # Never inherit a prior diagnostic launch's explicit chain.
            foreach($key in @($psi.EnvironmentVariables.Keys)){if($key -like 'ACE_QV_*' -or $key -in @('XR_API_LAYER_PATH','XR_ENABLE_API_LAYERS')){$psi.EnvironmentVariables.Remove($key)}}
            $report=New-Object Collections.Generic.List[string]
            $report.Add('Commande ACE : "'+$psi.FileName+'" '+$psi.Arguments+' ; lancement utilisateur requis (sans administrateur).')
            if($elevated){$report.Add('ATTENTION kit actuellement eleve : le lancement sera refuse. Fermer et rouvrir normalement le kit.')}
            if((Qv-LegacyState $game).state -eq 'Duplicate'){$report.Add('Ancienne sauvegarde Cheeky identique : sera archivee au lancement, sans remplacer dxgi.dll.')}
            $report.Add($plan.chain);foreach($note in $plan.notes){$report.Add($note)}
            foreach($note in $resolved.notes){$report.Add($note)}
            foreach($l in $plan.layers){Qv-WriteJson $l.manifest (Join-Path $run ($l.name+'.json'))}
            foreach($key in $plan.environment.Keys){$psi.EnvironmentVariables[$key]=$plan.environment[$key]}
            $psi.EnvironmentVariables['DISABLE_XR_APILAYER_ACE_quadview']='1'
            $psi.EnvironmentVariables['XR_API_LAYER_PATH']=$run
            $layers=@($plan.layers|ForEach-Object{$_.name})
            if($config.enabled) {
                $ini=Join-Path $run 'ace-quadview.ini'
                [IO.File]::WriteAllText($ini,(Qv-Ini (Join-Path $payload 'defaults.ini') $config $game),(New-Object Text.UTF8Encoding($false)))
                $manifest=Qv-ReadJson (Join-Path $payload 'ace\XR_APILAYER_ACE_quadview.json')
                $manifest.api_layer.library_path=Join-Path $payload 'ace\ace-quadview.dll'
                $manifest.api_layer.PSObject.Properties.Remove('disable_environment')
                Qv-WriteJson $manifest (Join-Path $run 'XR_APILAYER_ACE_quadview.json')
                $layers=@('XR_APILAYER_ACE_quadview')+$layers
                $psi.EnvironmentVariables['ACE_QV_INI']=$ini
                $psi.EnvironmentVariables['ACE_QV_SETTINGS']=$ini
                $psi.EnvironmentVariables['ACE_QV_LOG']=Join-Path $run 'ace.log'
                $psi.EnvironmentVariables['ACE_QV_RUNTIME_INFO']=Join-Path $run 'runtime.ini'
                $report.Add('Cheeky SR et NR suspendus pendant QuadView, puis restaures. Dans ACE : DLSS OFF, foveation native OFF, densite 100 %, resolution dynamique OFF. Ces reglages internes ne sont pas verifies par le kit.')
                if(@($plan.layers.name) -contains 'XR_APILAYER_MBUCCHIA_toolkit'){$report.Add('Toolkit : couleurs et overlay conserves ; crop, resolution forcee, VRS et upscaling neutralises pendant la session.')}
                if(@($plan.layers.name) -contains 'XR_APILAYER_MLEDOUR_fov_crop'){$report.Add('Le Dour : overlay conserve ; crop a zero verifie.')}
            } elseif($useCheeky){
                $report.Add("Mode Cheeky $($config.cheekyMode) : parametres appliques pour la session, puis restaures. Activer le DLSS dans ACE, desactiver sa foveation native. Ces reglages internes ne sont pas verifies par le kit.")
                if($config.cheekyMode -in @('NR','SR_NR')){$report.Add("NR : echelle $($config.nrScale) %, intensite $($config.nrIntensity) %, ordre $($config.nrOrder). Installation presente ; fonctionnement reel a verifier dans F8 > NR.")}
                if(@($plan.layers.name) -contains 'XR_APILAYER_MBUCCHIA_toolkit'){$report.Add('Toolkit : VRS, upscaling et turbo neutralises ; crop, resolution et couleurs conserves.')}
                $report.Add('Les valeurs modifiees dans F8 sont conservees a la fermeture ; les autres valeurs temporaires sont restaurees. Le profil choisi sera reapplique au prochain lancement.')
            } else {$report.Add('Sans QuadView ni Cheeky : proxies Cheeky suspendus pour la session. Les modules coches restent charges.')}
            if($layers.Count){$psi.EnvironmentVariables['XR_ENABLE_API_LAYERS']=$layers -join ';'}
            Qv-WriteJson $config (Join-Path $run 'settings.json')
            [IO.File]::WriteAllLines((Join-Path $run 'launch.txt'),$report.ToArray())
            $report | ForEach-Object {Write-Output $_}
            if($Action -eq 'Plan'){Write-Output 'OK Controles du kit passes. Reglages ACE et rendu VR encore a verifier. Aucun jeu lance, aucun module modifie.';Qv-Result @{ok=$true;settings=$config;run=$run;chain=($report -join "`n")}}
            else {
                if(Test-Path $journal){Qv-RestoreSession $journal}
                Qv-LegacyRestore $game (Join-Path $root 'legacy-backups')
                Qv-WriteJson $config (Join-Path $root 'settings.json')
                try {
                    $guardToolkit=(@($plan.layers.name) -contains 'XR_APILAYER_MBUCCHIA_toolkit') -and ($config.enabled -or $useCheeky)
                    Qv-BeginSession -Journal $journal -Game $game -Toolkit $guardToolkit -SuspendCheeky (-not $useCheeky) -FullToolkitGuard $config.enabled
                    if($useCheeky){Qv-ApplyCheeky $journal $cheekyPlan}
                    Qv-WriteJson @{executable=$psi.FileName;arguments=$psi.Arguments;elevated=$elevated;layers=$layers;started=(Get-Date).ToString('o')} (Join-Path $run 'process.json')
                    $proc=[Diagnostics.Process]::Start($psi)
                    [IO.File]::AppendAllText((Join-Path $run 'launch.txt'),("`r`nACE pid="+$proc.Id))
                    Write-Output "OK ACE lance (pid $($proc.Id)). Fermer le jeu pour restaurer les modules."
                    $proc.WaitForExit();$gameCode=$proc.ExitCode;$proc.Dispose()
                } finally {Qv-RestoreSession $journal}
                Write-Output "OK Reglages et proxies restaures."
                $proof=if($config.enabled){Qv-RenderProof $run}else{$null}
                $message='Session terminee ; modules restaures.';$failure=''
                if($gameCode -ne 0){$failure="ACE termine avec le code $gameCode ; modules restaures."}
                elseif($config.enabled -and -not $proof.confirmed){$failure='ACE ferme sans rendu QuadView confirme dans le journal. Verifier que Pimax est pret et que le jeu est bien parti en VR ; un lancement sur ecran ou un arret avant initialisation ne valide pas QuadView.'}
                elseif($config.enabled){$message='Session OpenXR et composition QuadView confirmees dans le journal ; modules restaures.'}
                if($failure){Write-Output ('ATTENTION '+$failure);$exitCode=1;$message=$failure}else{Write-Output ('OK '+$message)}
                $result=@{ok=($exitCode -eq 0);run=$run;gameExitCode=$gameCode;proof=$proof;message=$message;error=$failure}
                Qv-WriteJson $result (Join-Path $run 'launch-result.json')
                Qv-Result $result
            }
        }
    }
} catch {
    $message=$_.Exception.Message;Write-Output "ERREUR : $message"
    Qv-Result @{ok=$false;error=$message};$exitCode=1
} finally {if($lock){$lock.Dispose()}}
exit $exitCode
