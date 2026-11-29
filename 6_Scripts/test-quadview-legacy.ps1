# Regression: reinstalling Cheeky may leave its identical old diagnostic backup beside dxgi.dll.
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'quadview-core.ps1')
$dir=Join-Path $env:TEMP ('ace-qv-legacy-'+[guid]::NewGuid().ToString('N'))
$game=Join-Path $dir 'game';[IO.Directory]::CreateDirectory($game)|Out-Null
$source=Join-Path (Split-Path $PSScriptRoot) '1_Cheeky\jeu\dxgi.dll'
$active=Join-Path $game 'dxgi.dll';$legacy=$active+'.ace-qv-disabled';$archives=Join-Path $dir 'archives'
$hash=(Get-FileHash -LiteralPath $source).Hash
function Assert($OK,[string]$Message){if(-not $OK){throw "FAIL $Message"};Write-Output "PASS $Message"}
function Reject([scriptblock]$Code,[string]$Message){$rejected=$false;try{& $Code|Out-Null}catch{$rejected=$true};Assert $rejected $Message}
Copy-Item -LiteralPath $source -Destination $legacy
Qv-CheckProxies $game $true
Qv-LegacyRestore $game $archives
Assert ((Test-Path $active) -and -not (Test-Path $legacy) -and (Get-FileHash $active).Hash -eq $hash) 'missing active proxy restored from known legacy backup'
Copy-Item -LiteralPath $source -Destination $legacy
Qv-CheckProxies $game $true
Assert ((Qv-LegacyState $game).state -eq 'Duplicate' -and (Test-Path $legacy)) 'identical backup accepted without mutation or double counting'
$state=Join-Path $dir 'state';$result=Join-Path $dir 'result.json';$cfg=Join-Path $dir 'settings.json'
[IO.File]::WriteAllText((Join-Path $game 'AssettoCorsaEVO.exe'),'Never executed: preflight fixture')
$c=Qv-Defaults;$c.toolkit=$false;$c.helmet=$false;Qv-WriteJson $c $cfg
$engine=Join-Path $PSScriptRoot 'quadview.ps1'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Plan -SettingsFile $cfg -AcePath $game -StateRoot $state -OutJson $result
Assert ((Qv-ReadJson $result).ok -and (Test-Path $legacy) -and (Get-FileHash $active).Hash -eq $hash) 'real preflight accepts duplicate without touching game files'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $engine -Action Restore -AcePath $game -StateRoot $state -OutJson $result
$archive=Get-ChildItem (Join-Path $state 'legacy-backups') -Filter 'dxgi.dll.ace-qv-disabled' -Recurse | Select-Object -First 1
Assert ((Qv-ReadJson $result).ok -and -not (Test-Path $legacy) -and $archive -and (Get-FileHash $archive.FullName).Hash -eq $hash -and (Get-FileHash $active).Hash -eq $hash) 'real recovery archives duplicate and preserves active DLL byte-for-byte'
$origin=Qv-ReadJson (Join-Path $archive.DirectoryName 'origin.json')
Assert ($origin.source -eq $legacy -and $origin.sha256 -eq $hash) 'archive records original location and hash'
Qv-LegacyRestore $game $archives
Assert ((Qv-LegacyState $game).state -eq 'Absent') 'repeated recovery is harmless'
Copy-Item -LiteralPath $source -Destination $legacy
[IO.File]::WriteAllText($active,'CheekyFoveatedDLSS different version fixture')
$changed=(Get-FileHash $active).Hash
Reject {Qv-CheckProxies $game $true} 'different active version blocks preflight'
Reject {Qv-LegacyRestore $game $archives} 'different active version is not overwritten'
Assert ((Get-FileHash $active).Hash -eq $changed -and (Get-FileHash $legacy).Hash -eq $hash) 'conflict preserves both versions'
[IO.File]::WriteAllText($legacy,'unrecognized backup')
Copy-Item -LiteralPath $legacy -Destination $active -Force
Reject {Qv-LegacyRestore $game $archives} 'identical but unknown backups remain protected'
Write-Output "ALL LEGACY TESTS PASSED; fixtures: $dir"
