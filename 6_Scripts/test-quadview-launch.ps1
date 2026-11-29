# Exercises the real coordinator with a tiny fake game, never the installed ACE.
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'quadview-core.ps1')
Qv-CheckClosed
if(-not (Get-Process steam -ErrorAction SilentlyContinue)){throw 'Steam must be open for the coordinator launch fixture.'}
$test=Join-Path $env:TEMP ('ace-qv-launch-'+[guid]::NewGuid().ToString('N'))
$game=Join-Path $test 'game';[IO.Directory]::CreateDirectory($game)|Out-Null
$code=@'
using System;
using System.IO;
public class FakeAce {
    public static int Main(string[] args) {
        File.WriteAllLines("observed.txt", new [] {
            "arguments=" + String.Join(" ", args),
            "admin=" + new System.Security.Principal.WindowsPrincipal(System.Security.Principal.WindowsIdentity.GetCurrent()).IsInRole(System.Security.Principal.WindowsBuiltInRole.Administrator).ToString(),
            "layers=" + Environment.GetEnvironmentVariable("XR_ENABLE_API_LAYERS"),
            "ini=" + Environment.GetEnvironmentVariable("ACE_QV_INI"),
            "proxy=" + File.Exists("dxgi.dll").ToString(),
            "disabled=" + File.Exists("dxgi.dll.acevrkit-qv-disabled").ToString(),
            "cheeky=" + (File.Exists("CheekyFoveatedDLSS/CheekyFoveatedDLSS.ini") ? File.ReadAllText("CheekyFoveatedDLSS/CheekyFoveatedDLSS.ini") : "absent")
        });
        System.Threading.Thread.Sleep(200);
        return File.Exists("fail.txt") ? 7 : 0;
    }
}
'@
Add-Type -TypeDefinition $code -OutputAssembly (Join-Path $game 'AssettoCorsaEVO.exe') -OutputType ConsoleApplication
$proxy=Join-Path $game 'dxgi.dll';[IO.File]::WriteAllText($proxy,'CheekyFoveatedDLSS fake')
$hash=(Get-FileHash $proxy).Hash
$c=Qv-Defaults;$c.enabled=$true;$c.toolkit=$false;$c.helmet=$false
$cfg=Join-Path $test 'input.json';Qv-WriteJson $c $cfg
$state=Join-Path $test 'state';$result=Join-Path $test 'result.json'
$engine=Join-Path $PSScriptRoot 'quadview.ps1'
function Check($Ok,[string]$Message){if(-not $Ok){throw "FAIL $Message"};Write-Output "PASS $Message"}
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Plan -SettingsFile $cfg -AcePath $game -StateRoot $state -OutJson $result -NoPause
Check (-not (Qv-ReadJson $result).ok -and -not (Test-Path (Join-Path $game 'observed.txt'))) 'QuadView rejects unrecognized game executable before launch'
$c.enabled=$false;Qv-WriteJson $c $cfg
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Plan -SettingsFile $cfg -AcePath $game -StateRoot $state -OutJson $result -NoPause
Check ((Qv-ReadJson $result).ok -and (Get-FileHash $proxy).Hash -eq $hash -and -not (Test-Path (Join-Path $game 'observed.txt'))) 'dry-run never starts game or moves proxy'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Launch -SettingsFile $cfg -AcePath $game -StateRoot $state -OutJson $result -NoPause
Check (Qv-ReadJson $result).ok 'managed launch completes'
$observed=[IO.File]::ReadAllText((Join-Path $game 'observed.txt'))
Check ($observed.Contains('arguments=-vr') -and $observed.Contains('admin=False')) 'game receives -vr without administrator privileges'
Check (-not $observed.Contains('layers=XR_APILAYER_ACE_quadview') -and $observed.Contains('proxy=False') -and $observed.Contains('disabled=True')) 'disabled mode suspends Cheeky, without injecting QuadView'
Check ((Get-FileHash $proxy).Hash -eq $hash -and -not (Test-Path (Join-Path $state 'active-session.json'))) 'automatic restore after successful game exit'
[IO.File]::WriteAllText((Join-Path $game 'fail.txt'),'fail')
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Launch -SettingsFile $cfg -AcePath $game -StateRoot $state -OutJson $result -NoPause
$r=Qv-ReadJson $result
Check (-not $r.ok -and $r.gameExitCode -eq 7 -and (Get-FileHash $proxy).Hash -eq $hash) 'nonzero game exit reported and proxy restored'
Remove-Item -LiteralPath (Join-Path $game 'fail.txt')
$c.enabled=$false;Qv-WriteJson $c $cfg
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Save -SettingsFile $cfg -AcePath $game -StateRoot $state -OutJson $result -NoPause
Check (-not (Qv-ReadConfig $state).enabled) 'disable persisted'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Launch -AcePath $game -StateRoot $state -OutJson $result -NoPause
$observed=[IO.File]::ReadAllText((Join-Path $game 'observed.txt'))
Check ($observed.Contains("layers=`r`n") -and $observed.Contains('proxy=False') -and (Test-Path $proxy)) 'disabled mode resumes correctly from saved config and restores proxy'
$cheeky=Join-Path $game 'CheekyFoveatedDLSS';[IO.Directory]::CreateDirectory($cheeky)|Out-Null
$cf=Join-Path $cheeky 'CheekyFoveatedDLSS.ini'
Copy-Item (Join-Path (Split-Path $PSScriptRoot) '1_Cheeky\jeu\CheekyFoveatedDLSS\CheekyFoveatedDLSS.ini') $cf
foreach($f in @('CheekyFoveatedDLSS\CheekyFoveatedDLSSHost.dll','CheekyFoveatedDLSS\CheekyFoveatedDLSSRuntime.dll','nvngx_dlss.dll','nvngx_dlssnr.dll')){[IO.File]::WriteAllText((Join-Path $game $f),'fixture')}
$iniHash=(Get-FileHash $cf).Hash
foreach($mode in @('SR','NR','SR_NR')){
    $c.cheekyMode=$mode;Qv-WriteJson $c $cfg
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Launch -SettingsFile $cfg -AcePath $game -StateRoot $state -OutJson $result -NoPause
    Check (Qv-ReadJson $result).ok "$mode launch completes"
    $observed=[IO.File]::ReadAllText((Join-Path $game 'observed.txt'))
    $sr=[int]($mode -ne 'NR');$nr=[int]($mode -ne 'SR')
    Check ($observed.Contains('layers=XR_APILAYER_CHEEKY_foveated_dlss') -and $observed.Contains('proxy=True') -and $observed -match "(?m)^Enabled=$sr\r?$" -and $observed -match "(?m)^NrEnabled=$nr\r?$") "$mode child sees requested settings and Cheeky layer"
    Check ((Get-FileHash $cf).Hash -eq $iniHash -and -not (Test-Path (Join-Path $state 'active-session.json'))) "$mode original settings restored"
}
[IO.File]::WriteAllText((Join-Path $game 'fail.txt'),'fail')
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Launch -SettingsFile $cfg -AcePath $game -StateRoot $state -OutJson $result -NoPause
Check (-not (Qv-ReadJson $result).ok -and (Get-FileHash $cf).Hash -eq $iniHash) 'NR settings restored after abnormal game exit'
$journal=Join-Path $state 'active-session.json'
Qv-BeginSession $journal $game $false
[IO.File]::WriteAllText((Join-Path $state 'settings.json'),'{broken json')
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Restore -AcePath $game -StateRoot $state -OutJson $result -NoPause
Check ((Qv-ReadJson $result).ok -and (Get-FileHash $proxy).Hash -eq $hash -and -not (Test-Path $journal)) 'recovery remains available with corrupt saved settings'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Save -SettingsFile $cfg -AcePath $game -StateRoot $state -OutJson $result -NoPause
Check ((Qv-ReadJson $result).ok -and (Qv-ReadConfig $state).cheekyMode -eq 'SR_NR') 'valid form repairs corrupt stored settings'
Write-Output "ALL LAUNCH TESTS PASSED; fixtures: $test"
