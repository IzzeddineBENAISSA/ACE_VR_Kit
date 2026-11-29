$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'quadview-core.ps1')
$id=[guid]::NewGuid().ToString('N');$dir=Join-Path $env:TEMP ('ace-qv-guards-'+$id)
$reg='HKCU:\Software\ACE_VR_Kit_Test_'+$id
[IO.Directory]::CreateDirectory($dir)|Out-Null
function Assert($OK,[string]$Msg){if(-not $OK){throw "FAIL $Msg"};Write-Output "PASS $Msg"}
function Reject([scriptblock]$Code,[string]$Msg){$bad=$false;try{& $Code|Out-Null}catch{$bad=$true};Assert $bad $Msg}
try {
    Qv-CheckLaunchUser $false
    Reject {Qv-CheckLaunchUser $true} 'elevated VR launch rejected before modifying modules'
    $proofDir=Join-Path $dir 'proof';[IO.Directory]::CreateDirectory($proofDir)|Out-Null
    Assert (-not (Qv-RenderProof $proofDir).confirmed) 'missing QuadView log is not a successful VR session'
    [IO.File]::WriteAllText((Join-Path $proofDir 'ace.log'),"xrBeginSession viewConfig=1 result=0`n")
    Assert (-not (Qv-RenderProof $proofDir).confirmed) 'OpenXR startup alone does not prove QuadView composition'
    [IO.File]::AppendAllText((Join-Path $proofDir 'ace.log'),"atlas-fix v2: source 9340x1875, allocation 9340x1875`n")
    Assert (Qv-RenderProof $proofDir).confirmed 'OpenXR session and composed frame confirm rendering path'
    [IO.File]::WriteAllText((Join-Path $proofDir 'ace.log'),"xrBeginSession viewConfig=1 result=-1`natlas-fix v2: source 9340x1875`n")
    Assert (-not (Qv-RenderProof $proofDir).confirmed) 'failed OpenXR session never marked successful'
    foreach($mode in @('SR','NR','SR_NR')){Reject {Qv-Validate ([pscustomobject]@{enabled=$true;cheekyMode=$mode})} "QuadView rejects $mode"}
    Reject {Qv-Validate ([pscustomobject]@{cheekyMode='NR';nrFoveated=$true;nrUseSr=$true})} 'NR-only cannot depend on disabled SR foveation'
    Reject {Qv-Validate ([pscustomobject]@{cheekyMode='bogus'})} 'unknown render mode rejected'
    Reject {Qv-Validate ([pscustomobject]@{nrOrder='bad'})} 'unknown processing order rejected'
    Reject {Qv-Validate ([pscustomobject]@{nrScale=101})} 'NR resolution bounded'
    $caps=[pscustomobject]@{width=5190;height=4168;maxWidth=16384;maxHeight=16384;known=$true;source='test'}
    $c=Qv-Defaults;$c.enabled=$true;$previous=0
    foreach($p in @('Performance','Balanced','Quality')){
        $pc=Qv-Preset $p $c;$cost=Qv-PixelCost $pc $caps
        Assert ($cost.fits -and $cost.viewRatio -gt $previous) "$p fits Dream Air and has increasing pixel cost"
        Assert ($pc.outer -eq ($pc.density*$pc.width/100) -and $pc.width -eq $pc.height) "$p uses equally sized views"
        $previous=$cost.viewRatio
    }
    $c.outer=100;$c.density=250;$c.width=60;$c.height=60
    $r=Qv-Resolve $c $caps
    Assert ($r.adjusted -and $r.cost.fits -and $c.outer -eq 100 -and $c.density -eq 250) 'oversize corrected without mutating requested values'
    $c.autoFit=$false;Reject {Qv-Resolve $c $caps} 'oversize blocked with automatic fitting off'
    $large=[pscustomobject]@{width=9000;height=5000;maxWidth=16384;maxHeight=16384;known=$true;source='test'}
    $c.autoFit=$true;Reject {Qv-Resolve $c $large} 'native stereo output cannot be fixed by reducing QuadView input views'
    $helmet=[pscustomobject]@{crop_left_percent=0;crop_right_percent=0;crop_top_percent=0;crop_bottom_percent=0}
    Qv-CheckHelmet $helmet
    $helmet.crop_top_percent=10;Reject {Qv-CheckHelmet $helmet} 'Le Dour double crop blocked in all managed modes'
    Reject {Qv-CheckHelmet ([pscustomobject]@{enabled=$true})} 'incomplete Le Dour configuration rejected'
    $rng=New-Object Random(478)
    for($i=0;$i -lt 200;$i++){
        $c.autoFit=$true;$c.outer=$rng.Next(10,101);$c.density=$rng.Next(25,251);$c.width=$rng.Next(10,61);$c.height=$rng.Next(10,61)
        $r=Qv-Resolve $c $caps
        if(-not $r.cost.fits -or $r.settings.outer -gt $c.outer -or $r.settings.density -gt $c.density){throw 'FAIL resolution fit invariant'}
    }
    Assert $true '200 boundary/random profiles stay inside texture limits without increasing resolutions'
    $c=Qv-Defaults;$c.enabled=$true;$c.gpuTiming=$true
    $ini=Qv-Ini (Join-Path (Split-Path $PSScriptRoot) '8_QuadView\defaults.ini') $c 'D:\ACE'
    Assert ($ini -match '(?m)^gpu_frame_timing=1\r?$' -and $ini -match '(?m)^capture_every_s=0\r?$') 'GPU timing independent of expensive captures'
    $exe=Join-Path $dir 'AssettoCorsaEVO.exe';[IO.File]::WriteAllText($exe,'fixture')
    Qv-CheckGameBuild $dir (Get-FileHash $exe).Hash
    Reject {Qv-CheckGameBuild $dir ('0'*64)} 'game update blocks incompatible QuadView'
    $proxy=Join-Path $dir 'dxgi.dll';[IO.File]::WriteAllText($proxy,'CheekyFoveatedDLSS fixture')
    Qv-CheckProxies $dir $true
    [IO.File]::WriteAllText((Join-Path $dir 'version.dll'),'CheekyFoveatedDLSS duplicate')
    Reject {Qv-CheckProxies $dir $true} 'duplicate Cheeky loader rejected'
    [IO.File]::WriteAllText((Join-Path $dir 'version.dll'),'other mod')
    Reject {Qv-CheckProxies $dir $false} 'unrecognized proxy rejected before launch'
    Remove-Item -LiteralPath (Join-Path $dir 'version.dll')
    $cheeky=Join-Path $dir 'CheekyFoveatedDLSS';[IO.Directory]::CreateDirectory($cheeky)|Out-Null
    $cf=Join-Path $cheeky 'CheekyFoveatedDLSS.ini'
    Copy-Item (Join-Path (Split-Path $PSScriptRoot) '1_Cheeky\jeu\CheekyFoveatedDLSS\CheekyFoveatedDLSS.ini') $cf
    foreach($f in @('CheekyFoveatedDLSS\CheekyFoveatedDLSSHost.dll','CheekyFoveatedDLSS\CheekyFoveatedDLSSRuntime.dll','nvngx_dlss.dll')){[IO.File]::WriteAllText((Join-Path $dir $f),'fixture')}
    $c=Qv-Defaults;$c.cheekyMode='NR'
    Reject {Qv-CheekyPlan $dir $c} 'missing NR DLL blocks NR'
    [IO.File]::WriteAllText((Join-Path $dir 'nvngx_dlssnr.dll'),'fixture')
    $p=Qv-CheekyPlan $dir $c;$hash=(Get-FileHash $cf).Hash
    Assert ((Qv-IniValue $p.text 'Enabled') -eq '0' -and (Qv-IniValue $p.text 'NrEnabled') -eq '1' -and (Qv-IniValue $p.text 'NrProcessingOrder') -eq '1') 'NR-only disables SR while selecting NR before upscale'
    $journal=Join-Path $dir 'journal.json'
    New-Item $reg|Out-Null
    New-ItemProperty $reg -Name fov_up -Value 31 -PropertyType DWord|Out-Null
    New-ItemProperty $reg -Name vrs -Value 1 -PropertyType DWord|Out-Null
    Qv-BeginSession -Journal $journal -Game $dir -Toolkit $true -RegistryKey $reg -SuspendCheeky $false -FullToolkitGuard $false
    Qv-ApplyCheeky $journal $p
    Assert ((Test-Path $proxy) -and (Get-ItemProperty $reg).fov_up -eq 31 -and (Get-ItemProperty $reg).vrs -eq 0) 'Cheeky session keeps loader and Toolkit crop, neutralizes VRS'
    Qv-RestoreSession $journal
    Assert ((Get-FileHash $cf).Hash -eq $hash -and (Get-ItemProperty $reg).vrs -eq 1) 'Cheeky INI restored byte-for-byte'
    Qv-BeginSession $journal $dir $false $reg $false
    Qv-ApplyCheeky $journal (Qv-CheekyPlan $dir $c)
    $text=[IO.File]::ReadAllText($cf);$text=Qv-SetIniValue $text 'Width' '0.42';$text=Qv-SetIniValue $text 'NrWorkingScale' '0.750000012'
    [IO.File]::WriteAllText($cf,$text)
    Qv-RestoreSession $journal
    $text=[IO.File]::ReadAllText($cf)
    Assert ((Qv-IniValue $text 'Width') -eq '0.42' -and (Qv-IniValue $text 'NrEnabled') -eq '0') 'unmanaged edits preserved and float serialization tolerated on recovery'
    Qv-BeginSession $journal $dir $false $reg $false
    Qv-ApplyCheeky $journal (Qv-CheekyPlan $dir $c)
    $text=Qv-SetIniValue ([IO.File]::ReadAllText($cf)) 'NrIntensity' '0.90';[IO.File]::WriteAllText($cf,$text)
    Qv-RestoreSession $journal
    Assert (-not (Test-Path $journal) -and (Qv-IniValue ([IO.File]::ReadAllText($cf)) 'NrIntensity') -eq '0.90') 'F8 intensity change preserved without blocking next launch'
    Assert ((Qv-IniValue ([IO.File]::ReadAllText($cf)) 'NrEnabled') -eq '0') 'untouched NR enable restored alongside user intensity edit'
    $saved=Get-ChildItem (Join-Path $dir 'restored-sessions') -Filter '*.before-restore' -Recurse
    Assert ($saved.Count -eq 1 -and (Test-Path (Join-Path $saved[0].DirectoryName 'session.json'))) 'original journal and edited INI archived before merge'
    # Exact regression: NR was already on before launch, then user switches it off in F8.
    $text=Qv-SetIniValue ([IO.File]::ReadAllText($cf)) 'NrEnabled' '1';[IO.File]::WriteAllText($cf,$text)
    Qv-BeginSession $journal $dir $false $reg $false
    Qv-ApplyCheeky $journal (Qv-CheekyPlan $dir $c)
    $text=Qv-SetIniValue ([IO.File]::ReadAllText($cf)) 'NrEnabled' '0';[IO.File]::WriteAllText($cf,$text)
    Qv-RestoreSession $journal
    Assert (-not (Test-Path $journal) -and (Qv-IniValue ([IO.File]::ReadAllText($cf)) 'NrEnabled') -eq '0') 'NR on-to-off edit no longer leaves a blocking journal'
    $mergedHash=(Get-FileHash $cf).Hash;Qv-RestoreSession $journal
    Assert ((Get-FileHash $cf).Hash -eq $mergedHash) 'repeat restore leaves merged settings unchanged'
    Qv-BeginSession $journal $dir $false $reg $false
    Qv-ApplyCheeky $journal (Qv-CheekyPlan $dir $c)
    $good=[IO.File]::ReadAllText($cf);[IO.File]::AppendAllText($cf,"`nNrEnabled=1`n")
    $badHash=(Get-FileHash $cf).Hash
    Reject {Qv-RestoreSession $journal} 'ambiguous duplicate key still requires recovery'
    Assert ((Test-Path $journal) -and (Get-FileHash $cf).Hash -eq $badHash) 'malformed configuration remains untouched with journal retained'
    [IO.File]::WriteAllText($cf,$good);Qv-RestoreSession $journal
    Write-Output 'ALL GUARD TESTS PASSED'
} finally {
    if($reg -match '^HKCU:\\Software\\ACE_VR_Kit_Test_[0-9a-f]{32}$' -and (Test-Path $reg)){Remove-Item -LiteralPath $reg -Recurse}
    Write-Output "Fixture files retained: $dir"
}
