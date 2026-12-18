param([string]$Screenshot='')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
[Windows.Media.RenderOptions]::ProcessRenderMode=[Windows.Interop.RenderMode]::SoftwareOnly
$source=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'gui.ps1'))
$xmlText=[regex]::Match($source,"(?s)\[xml\]\`$xaml = @'\r?\n(.*?)\r?\n'@").Groups[1].Value
if(-not $xmlText){throw 'Main XAML not found'}
[xml]$xml=$xmlText
$Win=[Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xml))
$ui=@{}
$xml.SelectNodes("//*[@*[local-name()='Name']]")|ForEach-Object{$n=$_.GetAttribute('Name','http://schemas.microsoft.com/winfx/2006/xaml');if($n){$ui[$n]=$Win.FindName($n)}}
function Invoke-Engine {throw 'UI fixture must not invoke a real engine'}
function Assert($OK,[string]$Msg){if(-not $OK){throw "FAIL $Msg"};Write-Output "PASS $Msg"}
. (Join-Path $PSScriptRoot 'quadview-ui.ps1')
$script:QvCaps=[pscustomobject]@{known=$true;width=5190;height=4168;maxWidth=16384;maxHeight=16384;source='Test Dream Air'}
$Win.ShowInTaskbar=$false;$Win.ShowActivated=$false;$Win.WindowStartupLocation='Manual';$Win.Left=-20000;$Win.Top=-20000
function Pump {
    $frame=New-Object Windows.Threading.DispatcherFrame
    $timer=New-Object Windows.Threading.DispatcherTimer
    $timer.Interval=[TimeSpan]::FromMilliseconds(250)
    $timer.Tag=$frame
    $timer.Add_Tick({param($s,$e)$s.Stop();$s.Tag.Continue=$false})
    $timer.Start();[Windows.Threading.Dispatcher]::PushFrame($frame)
}
function Capture([string]$Name){
    if(-not $Screenshot){return}
    [IO.Directory]::CreateDirectory($Screenshot)|Out-Null
    $Win.UpdateLayout();Pump
    $content=$Win.Content
    $bmp=New-Object Windows.Media.Imaging.RenderTargetBitmap([int]$content.ActualWidth,[int]$content.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $bmp.Render($content)
    $enc=New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
    $f=[IO.File]::Create((Join-Path $Screenshot $Name));try{$enc.Save($f)}finally{$f.Dispose()}
}
try{
    $Win.Show();$ui.Tabs.SelectedIndex=6;Pump
    Assert (-not $ui.QvNrOptions.IsEnabled -and -not $ui.QvQuadOptions.IsEnabled) 'inactive render controls disabled'
    $ui.QvCheekyMode.SelectedValue='NR';$ui.QvNrFoveated.IsChecked=$true
    Assert ($ui.QvNrOptions.IsEnabled -and $ui.QvNrZone.IsEnabled -and -not $ui.QvNrUseSr.IsEnabled) 'NR-only exposes independent region, prevents SR link'
    $ui.QvCheekyMode.SelectedValue='SR_NR';$ui.QvNrUseSr.IsChecked=$true
    Assert ($ui.QvNrUseSr.IsEnabled -and -not $ui.QvNrZone.IsEnabled) 'linked NR disables independent dimensions'
    $ui.QvEnabled.IsChecked=$true
    Assert ($ui.QvCheekyMode.SelectedValue -eq 'Disabled' -and -not $ui.QvCheekyMode.IsEnabled -and -not $ui.QvNrOptions.IsEnabled) 'enabling QuadView clears incompatible render mode'
    $ui.QvPreset.SelectedValue='Balanced'
    Assert ($ui.QvOuter.Value -eq 40 -and $ui.QvDensity.Value -eq 125 -and $ui.QvWidth.Value -eq 32 -and $ui.QvPreset.SelectedValue -eq 'Balanced') 'preset selection reaches sliders without changing back to Custom'
    Capture 'quadview.png'
    $ui.QvOuter.Value=100;$ui.QvDensity.Value=250;$ui.QvWidth.Value=60;$ui.QvHeight.Value=60
    Assert ($ui.QvPreset.SelectedValue -eq 'Custom' -and $ui.QvCost.Text -match 'Ajustement') 'custom oversize profile previews correction'
    $ui.QvAutoFit.IsChecked=$false
    Assert ($ui.QvCost.Text -match 'hors limite') 'strict limit displays blocking reason'
    $ui.QvAutoFit.IsChecked=$true;$ui.QvPreset.SelectedValue='Balanced'
    $ui.QvEnabled.IsChecked=$false;$ui.QvCheekyMode.SelectedValue='NR';$ui.QvNrFoveated.IsChecked=$true
    $ui.QvScroll.ScrollToVerticalOffset(140);Pump
    Capture 'neural-rendering.png'
    Assert ((Qv-Validate (Get-QvForm)).cheekyMode -eq 'NR') 'UI form passes backend validation'
    Write-Output 'ALL UI TESTS PASSED'
}finally{$Win.Close()}
