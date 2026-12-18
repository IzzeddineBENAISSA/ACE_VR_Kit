$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'quadview-core.ps1')
$testId=[guid]::NewGuid().ToString('N')
$testDir=Join-Path $env:TEMP ('ace-qv-tests-'+$testId)
$reg='HKCU:\Software\ACE_VR_Kit_Test_'+$testId
[IO.Directory]::CreateDirectory($testDir)|Out-Null
function Assert($Condition,[string]$Message){if(-not $Condition){throw "FAIL $Message"};Write-Output "PASS $Message"}
function Reject([scriptblock]$Code,[string]$Message){$rejected=$false;try{& $Code|Out-Null}catch{$rejected=$true};Assert $rejected $Message}
try {
    $c=Qv-Defaults;$c.enabled=$true
    Reject {Qv-Validate ([pscustomobject]@{outer=0})} 'invalid resolution rejected'
    Reject {Qv-Validate ([pscustomobject]@{gaze='false'})} 'string boolean rejected'
    $template=Join-Path (Split-Path $PSScriptRoot) '8_QuadView\defaults.ini'
    $ini=Qv-Ini $template $c 'D:\Jeux $test\ACE'
    Assert ($ini -match '(?m)^gaze=1\r?$' -and $ini.Contains('game_dir=D:\Jeux $test\ACE')) 'INI values and literal paths'
    $regs=@()
    foreach($name in @('XR_APILAYER_MLEDOUR_fov_crop','XR_APILAYER_CHEEKY_foveated_dlss','XR_APILAYER_MBUCCHIA_toolkit','XR_APILAYER_TEST_other')) {
        $dll=Join-Path $testDir ($name+'.dll');[IO.File]::WriteAllText($dll,'fixture')
        $file=Join-Path $testDir ($name+'.json')
        Qv-WriteJson @{file_format_version='1.0.0';api_layer=@{name=$name;library_path=($name+'.dll');disable_environment=('DISABLE_'+$name)}} $file
        $regs+=[pscustomobject]@{path=$file;enabled=($name -ne 'XR_APILAYER_MLEDOUR_fov_crop')}
    }
    $plan=Qv-LayerPlan $regs $c
    Assert (($plan.layers.name -join ';') -eq 'XR_APILAYER_MBUCCHIA_toolkit;XR_APILAYER_MLEDOUR_fov_crop') 'explicit Toolkit then helmet regardless of registry order/disabled state'
    Assert ($plan.environment['DISABLE_XR_APILAYER_CHEEKY_foveated_dlss'] -eq '1' -and $plan.environment['DISABLE_XR_APILAYER_TEST_other'] -eq '1') 'Cheeky and unknown implicit layers silenced'
    Assert (-not $plan.layers[0].manifest.api_layer.PSObject.Properties['disable_environment']) 'explicit manifests do not carry implicit disable switch'
    $c.toolkit=$false;$c.helmet=$false
    Assert (@((Qv-LayerPlan $regs $c).layers).Count -eq 0) 'isolation profile excludes optional layers'
    $bad=Join-Path $testDir 'bad.json';Qv-WriteJson @{api_layer=@{name='bad';library_path='bad.dll'}} $bad
    Reject {Qv-LayerPlan @([pscustomobject]@{path=$bad;enabled=$true}) $c} 'unsilenceable implicit layer blocks launch'
    $c=Qv-Defaults
    $game=Join-Path $testDir 'game';[IO.Directory]::CreateDirectory($game)|Out-Null
    $proxy=Join-Path $game 'dxgi.dll';[IO.File]::WriteAllText($proxy,'CheekyFoveatedDLSS fixture proxy')
    $hash=(Get-FileHash $proxy).Hash
    $other=Join-Path $game 'version.dll';[IO.File]::WriteAllText($other,'unrelated proxy')
    New-Item $reg|Out-Null
    New-ItemProperty $reg -Name 'vrs' -Value 1 -PropertyType DWord|Out-Null
    New-ItemProperty $reg -Name 'post_contrast' -Value 475 -PropertyType DWord|Out-Null
    $journal=Join-Path $testDir 'session.json'
    Qv-BeginSession $journal $game $true $reg
    Assert ((Test-Path ($proxy+'.acevrkit-qv-disabled')) -and -not (Test-Path $proxy) -and (Test-Path $other)) 'only identified Cheeky proxy suspended'
    Assert ((Get-ItemProperty $reg).vrs -eq 0 -and (Get-ItemProperty $reg).post_contrast -eq 475) 'Toolkit foveation disabled without deleting colors'
    # Restore from disk with no in-memory session: simulates recovery after worker termination.
    Qv-RestoreSession $journal
    Assert ((Get-FileHash $proxy).Hash -eq $hash -and -not (Test-Path $journal)) 'proxy restored byte-for-byte, journal cleared'
    Assert ((Get-ItemProperty $reg).vrs -eq 1 -and -not (Get-Item $reg).GetValueNames().Contains('override_resolution')) 'Toolkit existing and absent values restored'
    Qv-BeginSession $journal $game $false $reg
    [IO.File]::WriteAllText($proxy,'new unrelated proxy')
    Reject {Qv-RestoreSession $journal} 'restore refuses to overwrite another proxy'
    Assert (([IO.File]::ReadAllText($proxy)) -eq 'new unrelated proxy' -and (Test-Path $journal)) 'restore conflict preserves both files and recovery journal'
    Remove-Item -LiteralPath $proxy
    Qv-RestoreSession $journal
    Qv-BeginSession $journal $game $true $reg
    Set-ItemProperty $reg -Name vrs -Value 7
    Reject {Qv-RestoreSession $journal} 'restore detects changed Toolkit setting'
    Set-ItemProperty $reg -Name vrs -Value 0
    Qv-RestoreSession $journal
    Assert ((Get-FileHash $proxy).Hash -eq $hash) 'partial recovery is retryable'
    Write-Output 'ALL QUADVIEW TESTS PASSED'
} finally {
    # Only the uniquely named registry fixture created above is removed.
    if($reg -match '^HKCU:\\Software\\ACE_VR_Kit_Test_[0-9a-f]{32}$' -and (Test-Path $reg)){Remove-Item -LiteralPath $reg -Recurse}
    Write-Output "Fixture files retained: $testDir"
}
