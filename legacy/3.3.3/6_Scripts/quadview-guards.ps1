# Pure planning/validation helpers and journaled Cheeky settings. PowerShell 5.1.
function Qv-CheckLaunchUser([bool]$Elevated) {
    if($Elevated){throw 'Fermer le kit et le rouvrir normalement (sans Executer en tant qu''administrateur). OpenXR ignore les chemins des couches dans un processus eleve ; ACE risque de demarrer sur ecran.'}
}
function Qv-RenderProof([string]$Run) {
    $file=Join-Path $Run 'ace.log'
    $session=$false;$composed=$false
    if(Test-Path -LiteralPath $file){
        $reader=New-Object IO.StreamReader($file)
        try {
            while($null -ne ($line=$reader.ReadLine())){
                if($line -match 'xrBeginSession viewConfig=\d+ result=0(?:\D|$)'){$session=$true}
                if($line -match 'atlas-fix v2: source \d+x\d+'){$composed=$true}
                if($session -and $composed){break}
            }
        } finally {$reader.Dispose()}
    }
    [pscustomobject]@{openxrSession=$session;quadviewComposed=$composed;confirmed=($session -and $composed)}
}
function Qv-Preset([string]$Name,$Config) {
    $c=Qv-Validate $Config
    $p=switch($Name){
        'Performance' {@{outer=30;density=100;width=30;height=30;nrScale=50}}
        'Balanced' {@{outer=40;density=125;width=32;height=32;nrScale=75}}
        'Quality' {@{outer=60;density=150;width=40;height=40;nrScale=100}}
        default {throw 'Profil inconnu.'}
    }
    foreach($k in $p.Keys){$c.$k=$p[$k]}
    $c.preset=$Name;$c.border=$false;$c.captures=$false;$c.gpuTiming=$false
    $c.feather=20;$c.radius=13
    return $c
}
function Qv-Capabilities([string]$Root) {
    $c=Qv-ReadJson (Join-Path $env:LOCALAPPDATA 'ACE_VR_Kit\calibration.json')
    $w=0;$h=0;$mw=16384;$mh=16384;$source='Casque non mesure';$runtimeMeasured=$false
    if($c -and $c.native_width -gt 0 -and $c.native_height -gt 0){
        $w=[int]$c.native_width;$h=[int]$c.native_height;$source="Calibration $($c.headset) du $($c.date) ; plafond D3D12, limite runtime non mesuree"
    }
    $last=Get-ChildItem (Join-Path $Root 'runs') -Filter 'runtime.ini' -Recurse -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if($last){
        $t=[IO.File]::ReadAllText($last.FullName);$v=@{}
        foreach($k in @('recommended_width','recommended_height','max_width','max_height')){
            $m=[regex]::Match($t,'(?m)^'+$k+'=(\d+)\s*$');if($m.Success){$v[$k]=[int]$m.Groups[1].Value}
        }
        # A newer headset calibration invalidates old session measurements.
        $calDate=[datetime]::MinValue
        if($c -and $c.date){[void][datetime]::TryParse([string]$c.date,[ref]$calDate)}
        if($v.Count -eq 4 -and $v.recommended_width -gt 0 -and $v.recommended_height -gt 0 -and $v.max_width -gt 0 -and $v.max_height -gt 0 -and $last.LastWriteTime -ge $calDate){
            $w=$v.recommended_width;$h=$v.recommended_height
            $mw=[Math]::Min(16384,$v.max_width);$mh=[Math]::Min(16384,$v.max_height)
            $runtimeMeasured=$true;$source='Derniere session QuadView : '+$last.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
        }
    }
    [pscustomobject]@{width=$w;height=$h;maxWidth=$mw;maxHeight=$mh;known=($w -gt 0 -and $h -gt 0);runtimeMeasured=$runtimeMeasured;source=$source}
}
function Qv-PixelCost($Config,$Caps) {
    $o=$Config.outer/100.0;$d=$Config.density/100.0;$fw=$d*$Config.width/100.0;$fh=$d*$Config.height/100.0
    $w=[int][Math]::Ceiling(2*$Caps.width*($o+$fw));$h=[int][Math]::Ceiling($Caps.height*[Math]::Max($o,$fh))
    [pscustomobject]@{width=$w;height=$h;viewRatio=($o*$o+$fw*$fh);atlasMP=($w*[double]$h/1e6);
        fits=($Caps.known -and $w -le $Caps.maxWidth -and $h -le $Caps.maxHeight)}
}
function Qv-Resolve($Config,$Caps) {
    $c=Qv-Validate $Config;$notes=New-Object Collections.Generic.List[string]
    # Composition always outputs native stereo, independently of the four input view scales.
    if($c.enabled -and $Caps.known -and (2*[double]$Caps.width -gt $Caps.maxWidth -or $Caps.height -gt $Caps.maxHeight)){
        throw 'La sortie stereo native depasse la taille maximale de texture. Reduire la resolution du runtime et remesurer le casque ; les curseurs QuadView ne reduisent pas cette sortie.'
    }
    $before=Qv-PixelCost $c $Caps
    if($c.enabled -and $Caps.known -and -not $before.fits){
        if(-not $c.autoFit){throw "Resolution estimee $($before.width)x$($before.height) hors limite $($Caps.maxWidth)x$($Caps.maxHeight). Activer l'ajustement automatique ou reduire les curseurs."}
        $ratio=[Math]::Min($Caps.maxWidth/[double]$before.width,$Caps.maxHeight/[double]$before.height)*0.995
        $c.outer=[Math]::Max(10,[int][Math]::Floor($c.outer*$ratio));$c.density=[Math]::Max(25,[int][Math]::Floor($c.density*$ratio))
        while(-not (Qv-PixelCost $c $Caps).fits -and ($c.outer -gt 10 -or $c.density -gt 25)){
            if($c.outer -gt 10){$c.outer--};if($c.density -gt 25){$c.density--}
        }
        if(-not (Qv-PixelCost $c $Caps).fits){throw 'Meme les valeurs minimales depassent la limite du runtime : verifier la resolution du casque.'}
        $c.preset='Custom';$notes.Add("Ajustement : peripherie $($Config.outer) -> $($c.outer) %, densite $($Config.density) -> $($c.density) %.")
    }
    $cost=Qv-PixelCost $c $Caps
    if($c.enabled){
        if($Caps.known){$notes.Add(('Estimation a 100 % dans ACE : {0}x{1}, {2:N1} MP, pixels des vues {3:P0} du stereo natif. Ce n''est pas un gain FPS mesure.' -f $cost.width,$cost.height,$cost.atlasMP,$cost.viewRatio))}
        else{$notes.Add('Mesurer le casque dans Crop et resolution avant de lancer QuadView.')}
        $notes.Add($Caps.source)
        if($c.captures){$notes.Add('Captures actives : saccades ponctuelles attendues. Desactiver pour mesurer les performances.')}
        if($c.width*$c.density -lt 100*$c.outer -or $c.height*$c.density -lt 100*$c.outer){$notes.Add('Vues de tailles differentes : la texture contient aussi des zones inutilisees.')}
    }
    [pscustomobject]@{settings=$c;cost=$cost;notes=@($notes.ToArray());adjusted=($c.outer -ne $Config.outer -or $c.density -ne $Config.density)}
}
function Qv-CheckHelmet($Config) {
    foreach($field in @('crop_left_percent','crop_right_percent','crop_top_percent','crop_bottom_percent')){
        if($null -eq $Config -or $null -eq $Config.PSObject.Properties[$field] -or [double]$Config.$field -ne 0){throw 'Le crop Le Dour doit etre a zero pour les profils geres. Corriger sa configuration ou decocher le module.'}
    }
}
function Qv-CheckGameBuild([string]$Game,[string]$Expected) {
    if($Expected -notmatch '^[A-Fa-f0-9]{64}$'){throw 'Empreinte de version ACE absente du paquet QuadView.'}
    if((Get-FileHash -LiteralPath (Join-Path $Game 'AssettoCorsaEVO.exe')).Hash -ine $Expected){throw 'Version ACE non prise en charge par ce patch QuadView (jeu mis a jour ?). Le lancement est bloque ; choisir le mode sans QuadView en attendant un patch adapte.'}
}
function Qv-CheckProxies([string]$Game,[bool]$NeedCheeky) {
    $count=0
    foreach($name in @('dxgi.dll','version.dll')){
        $f=Join-Path $Game $name
        if(Test-Path -LiteralPath $f){if(Qv-IsCheeky $f){$count++}else{throw "Proxy $name d'un autre mod : combinaison non verifiee. Retirer ce proxy manuellement avant ce lancement gere."}}
    }
    $legacy=Qv-LegacyState $Game
    if($legacy.state -eq 'Restore'){$count++}
    if($count -gt 1){throw 'Deux chargeurs Cheeky detectes : conserver un seul chargeur.'}
    foreach($name in @('dxgi2.dll','OptiScaler.asi','CheekyFoveatedDLSS.asi')){if(Test-Path (Join-Path $Game $name)){throw "Injection supplementaire $name non prise en charge par ce lancement gere."}}
    if($NeedCheeky -and $count -ne 1){throw 'Chargeur Cheeky absent : installer le module Cheeky du kit.'}
}
function Qv-CheekyValues($Config) {
    $inv=[Globalization.CultureInfo]::InvariantCulture
    [ordered]@{Enabled=[string][int]($Config.cheekyMode -in @('SR','SR_NR'));NrEnabled=[string][int]($Config.cheekyMode -in @('NR','SR_NR'));
        NrProcessingOrder=$(if($Config.nrOrder -eq 'Before'){'1'}else{'0'});NrWorkingScale=($Config.nrScale/100.0).ToString('0.00',$inv);
        NrIntensity=($Config.nrIntensity/100.0).ToString('0.00',$inv);NrFoveated=[string][int]$Config.nrFoveated;
        NrUseSrFoveation=[string][int]($Config.nrFoveated -and $Config.nrUseSr);NrWidth=($Config.nrWidth/100.0).ToString('0.00',$inv);
        NrHeight=($Config.nrHeight/100.0).ToString('0.00',$inv);NrAlignmentBorder='0'}
}
function Qv-IniValue([string]$Text,[string]$Key) {
    $m=[regex]::Matches($Text,'(?m)^'+[regex]::Escape($Key)+'=([^\r\n]*)')
    if($m.Count -ne 1){throw "Configuration Cheeky ambigue ou incomplete : $Key ($($m.Count) occurrence). Reinstaller ses reglages depuis le kit."}
    $m[0].Groups[1].Value
}
function Qv-SetIniValue([string]$Text,[string]$Key,[string]$Value) {
    [void](Qv-IniValue $Text $Key)
    $line=$Key+'='+$Value
    [regex]::Replace($Text,'(?m)^'+[regex]::Escape($Key)+'=[^\r\n]*',[Text.RegularExpressions.MatchEvaluator]{param($m)$line})
}
function Qv-SameIniValue([string]$A,[string]$B) {
    if($A -ceq $B){return $true}
    $da=0.0;$db=0.0;$inv=[Globalization.CultureInfo]::InvariantCulture;$style=[Globalization.NumberStyles]::Float
    if([double]::TryParse($A,$style,$inv,[ref]$da) -and [double]::TryParse($B,$style,$inv,[ref]$db)){return [Math]::Abs($da-$db) -le 0.000001}
    return $false
}
function Qv-CheekyPlan([string]$Game,$Config) {
    $files=@('CheekyFoveatedDLSS\CheekyFoveatedDLSSHost.dll','CheekyFoveatedDLSS\CheekyFoveatedDLSSRuntime.dll','nvngx_dlss.dll')
    if($Config.cheekyMode -in @('NR','SR_NR')){$files+='nvngx_dlssnr.dll'}
    foreach($file in $files){if(-not (Test-Path -LiteralPath (Join-Path $Game $file))){throw "Module manquant : $file. Installer les composants correspondants dans le kit."}}
    $path=Join-Path $Game 'CheekyFoveatedDLSS\CheekyFoveatedDLSS.ini'
    if(-not (Test-Path $path)){throw 'Configuration Cheeky absente.'}
    $text=[IO.File]::ReadAllText($path)
    if(@([regex]::Matches($text,'(?m)^\[[^\r\n]+\]')).Count -ne 1 -or $text -notmatch '\[CheekyFoveatedDLSS\]'){throw 'Format Cheeky non pris en charge.'}
    $values=Qv-CheekyValues $Config
    foreach($k in $values.Keys){$text=Qv-SetIniValue $text $k $values[$k]}
    [pscustomobject]@{path=$path;text=$text;values=$values;originalHash=(Get-FileHash -LiteralPath $path).Hash}
}
function Qv-ApplyCheeky([string]$Journal,$Plan) {
    $s=Qv-ReadJson $Journal
    if(-not $s){throw 'Journal de session absent.'}
    if((Get-FileHash -LiteralPath $Plan.path).Hash -ne $Plan.originalHash){throw 'Configuration Cheeky modifiee depuis la verification : relancer pour prendre en compte ces changements.'}
    $bytes=[IO.File]::ReadAllBytes($Plan.path);$old=[IO.File]::ReadAllText($Plan.path)
    $keys=@();foreach($k in $Plan.values.Keys){$keys+=[pscustomobject]@{name=$k;before=(Qv-IniValue $old $k);applied=$Plan.values[$k]}}
    $newBytes=(New-Object Text.UTF8Encoding($false)).GetBytes($Plan.text)
    $sha=[Security.Cryptography.SHA256]::Create()
    try{$hash=([BitConverter]::ToString($sha.ComputeHash($newBytes))).Replace('-','')}finally{$sha.Dispose()}
    $s.editedFiles+=[pscustomobject]@{path=$Plan.path;original=[Convert]::ToBase64String($bytes);appliedHash=$hash;keys=$keys}
    Qv-WriteJson $s $Journal
    [IO.File]::WriteAllBytes($Plan.path,$newBytes)
}
function Qv-RestoreIni($Entry,[string]$Archive) {
    if(-not (Test-Path -LiteralPath $Entry.path)){throw "Fichier de session manquant : $($Entry.path)"}
    if((Get-FileHash -LiteralPath $Entry.path).Hash -eq $Entry.appliedHash){[IO.File]::WriteAllBytes($Entry.path,[Convert]::FromBase64String($Entry.original));return}
    $text=[IO.File]::ReadAllText($Entry.path);$problems=@();$changed=$false
    foreach($k in $Entry.keys){
        $v=Qv-IniValue $text $k.name
        if(Qv-SameIniValue $v $k.before){continue}
        if(-not (Qv-SameIniValue $v $k.applied)){$problems+=$k.name;continue}
        $text=Qv-SetIniValue $text $k.name $k.before;$changed=$true
    }
    if($problems.Count){
        # A valid value changed in F8 belongs to the user. Restore only untouched keys.
        # Missing or duplicate keys still throw above, leaving the recovery journal intact.
        if(-not $Archive){throw 'Dossier de sauvegarde requis pour conserver les changements F8.'}
        Copy-Item -LiteralPath $Entry.path -Destination (Join-Path $Archive ([IO.Path]::GetFileName($Entry.path)+'.before-restore'))
        Write-Output "OK Reglages F8 conserves : $($problems -join ', '). Sauvegarde : $Archive"
    }
    if($changed){[IO.File]::WriteAllText($Entry.path,$text,(New-Object Text.UTF8Encoding($false)))}
}
