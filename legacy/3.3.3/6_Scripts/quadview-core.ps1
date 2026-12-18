# QuadView helpers. No side effects when dot-sourced. PowerShell 5.1.
function Qv-ReadJson([string]$File) {
    if (Test-Path -LiteralPath $File) { return ([IO.File]::ReadAllText($File) | ConvertFrom-Json) }
    return $null
}
function Qv-WriteJson($Value, [string]$File) {
    [IO.Directory]::CreateDirectory((Split-Path $File)) | Out-Null
    $temp = $File + '.tmp'
    [IO.File]::WriteAllText($temp, ($Value | ConvertTo-Json -Depth 16), (New-Object Text.UTF8Encoding($false)))
    Move-Item -LiteralPath $temp -Destination $File -Force
}
function Qv-Defaults {
    [pscustomobject][ordered]@{ enabled=$false; gaze=$true; outer=45; density=150; width=30; height=30;
        feather=20; radius=13; border=$false; captures=$false; toolkit=$true; helmet=$true;
        preset='Custom'; autoFit=$true; gpuTiming=$false; cheekyMode='Disabled';
        nrScale=75; nrIntensity=22; nrOrder='Before'; nrFoveated=$false; nrUseSr=$false; nrWidth=56; nrHeight=56 }
}
function Qv-Validate($Value) {
    $result=Qv-Defaults
    foreach($key in @('enabled','gaze','border','captures','toolkit','helmet','autoFit','gpuTiming','nrFoveated','nrUseSr')) {
        if($null -ne $Value -and $null -ne $Value.PSObject.Properties[$key]) {
            if($Value.$key -isnot [bool]) { throw "QuadView : $key doit etre un booleen." }
            $result.$key=$Value.$key
        }
    }
    $limits=@{outer=@(10,100);density=@(25,250);width=@(10,60);height=@(10,60);feather=@(0,50);radius=@(0,100);
        nrScale=@(25,100);nrIntensity=@(0,100);nrWidth=@(10,100);nrHeight=@(10,100)}
    foreach($key in $limits.Keys) {
        if($null -ne $Value -and $null -ne $Value.PSObject.Properties[$key]) {
            $n=0
            if(-not [int]::TryParse([string]$Value.$key,[ref]$n) -or $n -lt $limits[$key][0] -or $n -gt $limits[$key][1]) { throw "QuadView : valeur $key hors limites ($($limits[$key] -join '..'))." }
            $result.$key=$n
        }
    }
    $choices=@{preset=@('Custom','Performance','Balanced','Quality');cheekyMode=@('Disabled','SR','NR','SR_NR');nrOrder=@('Before','After')}
    foreach($key in $choices.Keys) {
        if($null -ne $Value -and $null -ne $Value.PSObject.Properties[$key]) {
            if($Value.$key -isnot [string] -or $Value.$key -cnotin $choices[$key]) {throw "Reglage $key non reconnu."}
            $result.$key=$Value.$key
        }
    }
    if($result.enabled -and $result.cheekyMode -ne 'Disabled') {throw 'QuadView + Cheeky SR/Neural Rendering non valide : choisir un seul mode de rendu.'}
    if($result.cheekyMode -eq 'NR' -and $result.nrFoveated -and $result.nrUseSr) {throw 'NR seul : choisir une zone NR independante, ou activer SR + NR.'}
    return $result
}
function Qv-ReadConfig([string]$Root) { Qv-Validate (Qv-ReadJson (Join-Path $Root 'settings.json')) }
function Qv-Ini([string]$Template,$Config,[string]$Game) {
    if($Game -match '[\r\n]') { throw 'Chemin ACE invalide.' }
    $text=[IO.File]::ReadAllText($Template)
    $values=@{mode='views4';gaze=[int]$Config.gaze;eye_scale=$Config.outer;periphery_scale=$Config.outer;
        focus_density=$Config.density;focus_percent=$Config.width;focus_height_percent=$Config.height;
        feather_percent=$Config.feather;corner_radius_percent=$Config.radius;debug_border=[int]$Config.border;
        capture_every_s=$(if($Config.captures){20}else{0});game_dir=$Game;off_layers='';views4_source_auto=1;
        views4_source_numerator=1;views4_source_denominator=1;gpu_frame_timing=[int]$Config.gpuTiming}
    foreach($key in $values.Keys) {
        $line=$key+'='+[string]$values[$key]
        $pattern='(?m)^'+[regex]::Escape($key)+'=[^\r\n]*'
        if(-not [regex]::IsMatch($text,$pattern)) { throw "Cle manquante dans defaults.ini : $key" }
        $text=[regex]::Replace($text,$pattern,[Text.RegularExpressions.MatchEvaluator]{param($m) $line})
    }
    return $text
}
function Qv-Registrations {
    foreach($key in @('HKLM:\SOFTWARE\Khronos\OpenXR\1\ApiLayers\Implicit','HKCU:\SOFTWARE\Khronos\OpenXR\1\ApiLayers\Implicit')) {
        if(Test-Path $key) {
            $reg=Get-Item $key
            foreach($name in $reg.GetValueNames()) { [pscustomobject]@{ path=$name; enabled=($reg.GetValue($name) -eq 0) } }
        }
    }
}
function Qv-LayerPlan($Registrations,$Config) {
    $envs=[ordered]@{}; $chosen=@{}; $notes=New-Object Collections.Generic.List[string]
    $names=@{toolkit='XR_APILAYER_MBUCCHIA_toolkit';helmet='XR_APILAYER_MLEDOUR_fov_crop';cheeky='XR_APILAYER_CHEEKY_foveated_dlss'}
    $useCheeky=-not $Config.enabled -and $Config.cheekyMode -in @('SR','NR','SR_NR')
    foreach($r in $Registrations) {
        if(-not (Test-Path -LiteralPath $r.path)) { if($r.enabled){throw "Manifeste actif introuvable : $($r.path)"}; continue }
        $j=Qv-ReadJson $r.path; $layer=$j.api_layer
        if(-not $layer.name) { if($r.enabled){throw "Manifeste invalide : $($r.path)"}; continue }
        $name=[string]$layer.name
        $wanted=($name -eq $names.toolkit -and $Config.toolkit) -or ($name -eq $names.helmet -and $Config.helmet) -or ($name -eq $names.cheeky -and $useCheeky)
        $isOther=$name -notin @($names.toolkit,$names.helmet,'XR_APILAYER_ACE_quadview','XR_APILAYER_CHEEKY_foveated_dlss','XR_APILAYER_DIENERTECH_VECTORXR','XR_APILAYER_MBUCCHIA_quad_views_foveated')
        # Unselected registered layers are silenced, including copies disabled in the registry.
        $disable=[string]$layer.disable_environment
        if($disable -notmatch '^[A-Za-z_][A-Za-z0-9_]*$') {
            if($r.enabled) { throw "Ordre non garanti : $name ne peut pas etre desactive par lancement." }
            continue
        }
        $envs[$disable]='1'
        if($isOther -and $r.enabled) {
            $notes.Add("$name suspendu pour cette session (compatibilite non verifiee).")
        }
        if(-not $wanted) { continue }
        $lib=[Environment]::ExpandEnvironmentVariables([string]$layer.library_path)
        if(-not [IO.Path]::IsPathRooted($lib)) { $lib=Join-Path (Split-Path $r.path) $lib }
        $lib=[IO.Path]::GetFullPath($lib)
        if(-not (Test-Path -LiteralPath $lib)) { throw "DLL $name introuvable : $lib" }
        if($chosen.ContainsKey($name)) {
            if($chosen[$name].library -ine $lib) { throw "Deux installations de $name : corriger le doublon avant de lancer QuadView." }
            continue
        }
        $layer.library_path=$lib
        $layer.PSObject.Properties.Remove('disable_environment'); $layer.PSObject.Properties.Remove('enable_environment')
        $chosen[$name]=[pscustomobject]@{name=$name;library=$lib;manifest=$j}
    }
    $ordered=@()
    foreach($name in @($names.toolkit,$names.helmet,$names.cheeky)) { if($chosen.ContainsKey($name)) { $ordered+=$chosen[$name] } }
    foreach($key in @('toolkit','helmet')) { if($Config.$key -and -not $chosen.ContainsKey($names[$key])) { $notes.Add("$key demande mais non installe : couche omise.") } }
    if($useCheeky -and -not $chosen.ContainsKey($names.cheeky)) {throw 'Couche OpenXR Cheeky absente : installer le module Cheeky du kit.'}
    $chain=@('ACE') + @($(if($Config.enabled){'QuadView'})) + @($ordered | ForEach-Object {$_.name}) + @('runtime')
    [pscustomobject]@{ layers=$ordered; environment=$envs; notes=@($notes.ToArray()); chain=($chain -join ' -> ') }
}
function Qv-IsCheeky([string]$File) {
    (Test-Path -LiteralPath $File) -and ([Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($File)) -match 'CheekyFoveatedDLSS')
}
function Qv-CheckClosed {
    if(Get-Process -Name AssettoCorsaEVO,ace-quadview-launcher -ErrorAction SilentlyContinue) { throw 'Fermez ACE et les launchers QuadView avant cette action.' }
}
function Qv-LegacyState([string]$Game) {
    # Shared read-only decision for preflight and recovery; a duplicate is not a second loader.
    $legacy=Join-Path $Game 'dxgi.dll.ace-qv-disabled'; $dst=Join-Path $Game 'dxgi.dll'
    $state='Absent';$hash=''
    if(Test-Path -LiteralPath $legacy){
        $hash=(Get-FileHash -LiteralPath $legacy).Hash
        if($hash -ne 'D9401877C6609106BD0D121EED5C29ECC5261E2C99378B1321EE16AD19AD3B0C'){throw 'Ancien proxy Cheeky non reconnu : fichiers conserves, verifier la sauvegarde manuellement.'}
        $state='Restore'
        if(Test-Path -LiteralPath $dst){
            if((Get-FileHash -LiteralPath $dst).Hash -ne $hash){throw 'Ancienne sauvegarde Cheeky et dxgi.dll differents : fichiers conserves, choisir manuellement la version a garder.'}
            $state='Duplicate'
        }
    }
    [pscustomobject]@{state=$state;legacy=$legacy;destination=$dst;hash=$hash}
}
function Qv-LegacyRestore([string]$Game,[string]$ArchiveRoot='') {
    $s=Qv-LegacyState $Game
    if($s.state -eq 'Restore'){Move-Item -LiteralPath $s.legacy -Destination $s.destination}
    elseif($s.state -eq 'Duplicate'){
        if(-not $ArchiveRoot){$ArchiveRoot=Join-Path $env:LOCALAPPDATA 'ACE_VR_Kit\quadview\legacy-backups'}
        $folder=Join-Path $ArchiveRoot ((Get-Date -Format 'yyyyMMdd-HHmmss-fff')+'-'+[guid]::NewGuid().ToString('N'))
        $archive=Join-Path $folder 'dxgi.dll.ace-qv-disabled'
        # Record the origin before moving; never overwrite or replace the installed DLL.
        Qv-WriteJson ([ordered]@{reason='Identical legacy Cheeky duplicate';source=$s.legacy;active=$s.destination;archive=$archive;sha256=$s.hash}) (Join-Path $folder 'origin.json')
        Move-Item -LiteralPath $s.legacy -Destination $archive
        Write-Output "OK Ancienne sauvegarde Cheeky identique archivee : $archive. dxgi.dll conserve."
    }
}
function Qv-BeginSession([string]$Journal,[string]$Game,[bool]$Toolkit,[string]$RegistryKey='HKCU:\Software\OpenXR_Toolkit\AcEvo',[bool]$SuspendCheeky=$true,[bool]$FullToolkitGuard=$true) {
    if(Test-Path -LiteralPath $Journal) { throw 'Une session doit etre restauree avant un nouveau lancement.' }
    $state=[pscustomobject]@{version=2;game=$Game;files=@();editedFiles=@();registry=@();registryKey=$RegistryKey;keyExisted=(Test-Path $RegistryKey)}
    Qv-WriteJson $state $Journal
    foreach($name in @('dxgi.dll','version.dll')) {
        $file=Join-Path $Game $name
        if($SuspendCheeky -and (Qv-IsCheeky $file)) {
            $dest=$file+'.acevrkit-qv-disabled'
            if(Test-Path -LiteralPath $dest) { throw "Sauvegarde deja presente : $dest" }
            $state.files+= [pscustomobject]@{source=$file;backup=$dest;hash=(Get-FileHash -LiteralPath $file).Hash}
            Qv-WriteJson $state $Journal
            Move-Item -LiteralPath $file -Destination $dest
        }
    }
    if($Toolkit) {
        # Preserve color/overlay/helmet functionality. Geometry and resolution belong to QuadView.
        $values=@{scaling_type=0;vrs=0;override_resolution=0;fov_type=0;fov=100;fov_up=100;fov_down=100;fov_left=100;fov_right=100;
            stereo_projection_shift=0;performance_crop_apply_resolution=0;helmet_crop_mode=0;turbo=0}
        if(-not $FullToolkitGuard){$values=@{scaling_type=0;vrs=0;turbo=0}}
        foreach($name in $values.Keys) {
            $key=Get-Item $RegistryKey -ErrorAction SilentlyContinue
            $exists=$key -and ($key.GetValueNames() -contains $name)
            $entry=[pscustomobject]@{name=$name;existed=[bool]$exists;value=$(if($exists){$key.GetValue($name)}else{$null});kind=$(if($exists){$key.GetValueKind($name).ToString()}else{'DWord'});applied=$values[$name]}
            $state.registry+= $entry; Qv-WriteJson $state $Journal
            if(-not (Test-Path $RegistryKey)) { New-Item -Path $RegistryKey -Force | Out-Null }
            New-ItemProperty -LiteralPath $RegistryKey -Name $name -Value $values[$name] -PropertyType DWord -Force | Out-Null
        }
    }
}
function Qv-RestoreSession([string]$Journal) {
    $s=Qv-ReadJson $Journal
    if(-not $s) { return }
    # Keep the original journal before merging any F8 edits or removing recovery state.
    $archive=''
    if(@($s.editedFiles).Count -gt 0){
        $archive=Join-Path (Split-Path $Journal) ('restored-sessions\'+[guid]::NewGuid().ToString('N'))
        [IO.Directory]::CreateDirectory($archive)|Out-Null
        Copy-Item -LiteralPath $Journal -Destination (Join-Path $archive 'session.json')
    }
    $problems=New-Object Collections.Generic.List[string]
    foreach($f in $s.files) {
        if(Test-Path -LiteralPath $f.backup) {
            if((Test-Path -LiteralPath $f.source) -or (Get-FileHash -LiteralPath $f.backup).Hash -ne $f.hash) { $problems.Add("Conflit de restauration : $($f.source)");continue }
            Move-Item -LiteralPath $f.backup -Destination $f.source
        } elseif(-not (Test-Path -LiteralPath $f.source) -or (Get-FileHash -LiteralPath $f.source).Hash -ne $f.hash) { $problems.Add("Proxy manquant ou modifie : $($f.source)") }
    }
    foreach($r in $s.registry) {
        $key=Get-Item $s.registryKey -ErrorAction SilentlyContinue
        $exists=$key -and ($key.GetValueNames() -contains $r.name)
        $already=($r.existed -and $exists -and "$($key.GetValue($r.name))" -eq "$($r.value)") -or (-not $r.existed -and -not $exists)
        if($already) { continue }
        if(-not $exists -or "$($key.GetValue($r.name))" -ne "$($r.applied)") { $problems.Add("Valeur Toolkit modifiee pendant la session : $($r.name)");continue }
        if($r.existed) { New-ItemProperty -LiteralPath $s.registryKey -Name $r.name -Value $r.value -PropertyType $r.kind -Force | Out-Null }
        else { Remove-ItemProperty -LiteralPath $s.registryKey -Name $r.name }
    }
    foreach($f in $s.editedFiles) {
        try {Qv-RestoreIni $f $archive} catch {$problems.Add($_.Exception.Message)}
    }
    if($problems.Count) { throw ($problems -join '; ') }
    if(-not $s.keyExisted -and (Test-Path $s.registryKey)) {
        $key=Get-Item $s.registryKey
        if($key.ValueCount -eq 0 -and $key.SubKeyCount -eq 0) { Remove-Item -LiteralPath $s.registryKey }
    }
    Remove-Item -LiteralPath $Journal
}

. (Join-Path $PSScriptRoot 'quadview-guards.ps1')
