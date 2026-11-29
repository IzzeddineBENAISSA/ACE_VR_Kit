# Test the actual installer relay block without invoking UAC or an installer.
$ErrorActionPreference='Stop'
$tokens=$null;$parseErrors=$null
$ast=[Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'install.ps1'),[ref]$tokens,[ref]$parseErrors)
$block=$ast.Find({param($node) $node -is [Management.Automation.Language.IfStatementAst] -and $node.Extent.Text.StartsWith('if ($NeedsAdmin -and -not $isAdmin -and -not $NoElevate)')},$true).Extent.Text
if(-not $block){throw 'Elevation relay block missing'}
$dir=Join-Path $env:TEMP ('ace-elevation-relay-'+[guid]::NewGuid().ToString('N'));[IO.Directory]::CreateDirectory($dir)|Out-Null
$runner=Join-Path $dir 'relay.ps1';$result=Join-Path $dir 'result.json';$call=Join-Path $dir 'call.json'
$prefix=@'
param([string]$OrigSid,[string]$OutJson,[switch]$NoPause,[string]$CallFile,[switch]$Cancel)
$ErrorActionPreference='Stop'
$NeedsAdmin=$true;$isAdmin=$false;$NoElevate=$false;$Interactive=-not $NoPause
$me=[Security.Principal.WindowsIdentity]::GetCurrent()
function Start-Process {
    param($FilePath,$Verb,$WindowStyle,$ArgumentList,[switch]$Wait,[switch]$PassThru)
    if($Cancel){throw 'UAC cancelled fixture'}
    [IO.File]::WriteAllText($CallFile,(@{arguments=$ArgumentList;wait=[bool]$Wait;passThru=[bool]$PassThru;style=$WindowStyle}|ConvertTo-Json))
    [IO.File]::WriteAllText($OutJson,'{"ok":false,"error":"fixture child failure"}')
    [pscustomobject]@{ExitCode=7}
}
'@
[IO.File]::WriteAllText($runner,($prefix+"`n"+$block))
$sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrigSid $sid -OutJson $result -CallFile $call -NoPause
if($LASTEXITCODE -ne 7){throw 'FAIL child exit code was not propagated'}
$r=[IO.File]::ReadAllText($call)|ConvertFrom-Json
if(-not $r.wait -or -not $r.passThru -or $r.style -ne 'Hidden' -or [regex]::Matches($r.arguments,'-OrigSid').Count -ne 1){throw 'FAIL relay must wait, stay hidden for GUI and pass SID once'}
'PASS GUI installation waits for elevated child, uses hidden window, forwards SID once and propagates failure'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $runner -OrigSid $sid -OutJson $result -CallFile $call -NoPause -Cancel
$r=[IO.File]::ReadAllText($result)|ConvertFrom-Json
if($LASTEXITCODE -ne 1 -or $r.ok -ne $false -or $r.error -notmatch 'UAC cancelled fixture'){throw 'FAIL cancellation not reported to GUI'}
'PASS elevation cancellation returns a structured error to the GUI'
