# Loaded by gui.ps1, uses its serialized background engine queue. UTF-8 BOM for PS 5.1.
. (Join-Path $PSScriptRoot 'quadview-core.ps1')
$script:QvEngine=Join-Path $PSScriptRoot 'quadview.ps1'
$script:QvLoading=$true
[xml]$qvXaml=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'quadview-page.xaml'))
$qvReader=New-Object Xml.XmlNodeReader $qvXaml
$qvTab=[Windows.Markup.XamlReader]::Load($qvReader)
[void]$ui.Tabs.Items.Add($qvTab)
$qvXaml.SelectNodes("//*[@*[local-name()='Name']]") | ForEach-Object {
    $name=$_.GetAttribute('Name','http://schemas.microsoft.com/winfx/2006/xaml')
    if($name){$ui[$name]=$qvTab.FindName($name)}
}
$script:QvBooleanKeys=@('Enabled','Gaze','Border','Captures','Toolkit','Helmet','AutoFit','GpuTiming','NrFoveated','NrUseSr')
$script:QvSliderKeys=@('Outer','Density','Width','Height','Feather','Radius','NrScale','NrIntensity','NrWidth','NrHeight')
function Get-QvForm {
    $c=[ordered]@{}
    foreach($key in $script:QvBooleanKeys){$c[$key.Substring(0,1).ToLower()+$key.Substring(1)]=[bool]$ui[('Qv'+$key)].IsChecked}
    foreach($key in $script:QvSliderKeys){$c[$key.Substring(0,1).ToLower()+$key.Substring(1)]=[int]$ui[('Qv'+$key)].Value}
    foreach($key in @('Preset','CheekyMode','NrOrder')){$c[$key.Substring(0,1).ToLower()+$key.Substring(1)]=[string]$ui[('Qv'+$key)].SelectedItem.Tag}
    [pscustomobject]$c
}
function Set-QvForm($c) {
    $script:QvLoading=$true
    foreach($key in $script:QvBooleanKeys){$ui[('Qv'+$key)].IsChecked=[bool]$c.$key}
    foreach($key in $script:QvSliderKeys){$ui[('Qv'+$key)].Value=[int]$c.$key}
    foreach($key in @('Preset','CheekyMode','NrOrder')){$ui[('Qv'+$key)].SelectedValue=[string]$c.$key}
    $script:QvLoading=$false
    Update-QvControls;Update-QvLabels
}
function Update-QvControls {
    $quad=[bool]$ui.QvEnabled.IsChecked;$mode=[string]$ui.QvCheekyMode.SelectedItem.Tag
    $nr=-not $quad -and $mode -in @('NR','SR_NR')
    $ui.QvQuadOptions.IsEnabled=$quad;$ui.QvAutoFit.IsEnabled=$quad
    $ui.QvQuadOptions.Visibility=if($quad){'Visible'}else{'Collapsed'}
    $ui.QvAutoFit.Visibility=if($quad){'Visible'}else{'Collapsed'}
    $ui.QvCheekyMode.IsEnabled=-not $quad;$ui.QvNrOptions.IsEnabled=$nr
    $ui.QvNrOptions.Visibility=if($nr){'Visible'}else{'Collapsed'}
    $ui.QvNrUseSr.IsEnabled=$nr -and $mode -eq 'SR_NR' -and [bool]$ui.QvNrFoveated.IsChecked
    $ui.QvNrZone.IsEnabled=$nr -and [bool]$ui.QvNrFoveated.IsChecked -and -not [bool]$ui.QvNrUseSr.IsChecked
    $ui.QvModeHint.Text=if($quad){'QuadView + Neural Rendering bloqué : association non validée. Désactiver QuadView pour choisir un mode Cheeky.'}elseif($mode -eq 'Disabled'){'Cheeky sera suspendu pendant cette session puis restauré.'}else{'Mode Cheeky : activer le DLSS dans ACE et désactiver sa fovéation native. Les réglages gérés ici seront restaurés à la fermeture.'}
}
function Update-QvLabels {
    $ui.QvOuterLabel.Text="Résolution périphérique : $([int]$ui.QvOuter.Value) %"
    $ui.QvDensityLabel.Text="Densité de la zone nette : $([int]$ui.QvDensity.Value) %"
    $ui.QvWidthLabel.Text="Largeur de la zone nette : $([int]$ui.QvWidth.Value) %"
    $ui.QvHeightLabel.Text="Hauteur de la zone nette : $([int]$ui.QvHeight.Value) %"
    $ui.QvFeatherLabel.Text="Transition : $([int]$ui.QvFeather.Value) %"
    $ui.QvRadiusLabel.Text="Arrondi : $([int]$ui.QvRadius.Value) %"
    $ui.QvNrScaleLabel.Text="Résolution de travail NR : $([int]$ui.QvNrScale.Value) %"
    $ui.QvNrIntensityLabel.Text="Intensité NR : $([int]$ui.QvNrIntensity.Value) %"
    $ui.QvNrWidthLabel.Text="Largeur NR : $([int]$ui.QvNrWidth.Value) %"
    $ui.QvNrHeightLabel.Text="Hauteur NR : $([int]$ui.QvNrHeight.Value) %"
    if($script:QvLoading){return}
    if(-not $ui.QvEnabled.IsChecked){$ui.QvCost.Text='Budget QuadView inactif. Le préréglage ajuste aussi la résolution de travail NR.';return}
    if(-not $script:QvCaps -or -not $script:QvCaps.known){$ui.QvCost.Text='Mesurer le casque dans Crop et résolution avant QuadView.';return}
    try{
        $r=Qv-Resolve (Get-QvForm) $script:QvCaps
        $ui.QvCost.Text=($r.notes | Where-Object {$_ -ne $script:QvCaps.source}) -join "`n"
        $ui.QvCost.Foreground='#9CC9F0'
    }catch{$ui.QvCost.Text=$_.Exception.Message;$ui.QvCost.Foreground='#F0B35A'}
}
function Qv-FormChanged {
    if($script:QvLoading){return}
    Update-QvControls;Update-QvLabels
    $ui.QvState.Text='Réglages modifiés : vérifier ou lancer pour appliquer.'
    $ui.QvChain.Text='Vérifier le lancement pour contrôler cette combinaison.'
}
foreach($name in $script:QvSliderKeys){$ui[('Qv'+$name)].Add_ValueChanged({
    if(-not $script:QvLoading){$script:QvLoading=$true;$ui.QvPreset.SelectedValue='Custom';$script:QvLoading=$false;Qv-FormChanged}
})}
foreach($name in @('Gaze','Border','Captures','Toolkit','Helmet','AutoFit','GpuTiming','NrFoveated','NrUseSr')){
    $ui[('Qv'+$name)].Add_Checked({Qv-FormChanged});$ui[('Qv'+$name)].Add_Unchecked({Qv-FormChanged})
}
$ui.QvEnabled.Add_Checked({if(-not $script:QvLoading){$script:QvLoading=$true;$ui.QvCheekyMode.SelectedValue='Disabled';$script:QvLoading=$false;Qv-FormChanged}})
$ui.QvEnabled.Add_Unchecked({Qv-FormChanged})
$ui.QvCheekyMode.Add_SelectionChanged({
    if(-not $script:QvLoading){if($ui.QvCheekyMode.SelectedItem.Tag -ne 'SR_NR'){$ui.QvNrUseSr.IsChecked=$false};Qv-FormChanged}
})
$ui.QvNrOrder.Add_SelectionChanged({Qv-FormChanged})
$ui.QvPreset.Add_SelectionChanged({
    param($sender,$e)
    if(-not $script:QvLoading -and $e.AddedItems.Count -and $e.AddedItems[0].Tag -ne 'Custom'){
        Set-QvForm (Qv-Preset ([string]$e.AddedItems[0].Tag) (Get-QvForm));Qv-FormChanged
    }
})
function Refresh-QuadView {
    Invoke-Engine @('-Action','Status') -Runner $script:QvEngine -Label 'État QuadView / NR' -Quiet -OnDone {
        param($r)
        if(-not $r -or -not $r.ok){return}
        $script:QvCaps=$r.capabilities
        Set-QvForm $r.settings
        $ui.QvState.Text=if($r.pending){'Une session interrompue attend sa restauration.'}elseif($r.settings.enabled){'QuadView sélectionné. Utiliser Lancer ACE en VR sur cette page.'}else{'Sans QuadView — mode Cheeky : '+$r.settings.cheekyMode}
        $ui.QvTracking.Text=$r.tracking;$ui.QvGpuResult.Text=$r.gpu
        $ui.QvLastLaunch.Text=if($r.elevated){'Kit lancé en administrateur : fermer puis rouvrir normalement pour utiliser la VR.'}elseif($r.lastLaunch){'Dernière session gérée : '+$r.lastLaunch.message}else{'Le rendu QuadView sera vérifié dans le journal après la fermeture du jeu.'}
        $ui.QvResolutionInfo.Text=$r.capabilities.source
        $ui.QvChain.Text=if($r.planError){$r.planError}else{'Ordre prévu : '+$r.chain+"`n"+($r.notes -join "`n")}
    }
}
function Invoke-QvForm([string]$Action) {
    $file=Join-Path $TmpDir ('qv-'+[guid]::NewGuid().ToString('N')+'.json')
    [IO.File]::WriteAllText($file,((Get-QvForm)|ConvertTo-Json),(New-Object Text.UTF8Encoding($false)))
    Invoke-Engine @('-Action',$Action,'-SettingsFile',$file) -Runner $script:QvEngine -CleanupFile $file -Label ('QuadView / NR : '+$Action) -OnDone {
        param($r)
        if(-not $r){return}
        if($r.ok -and $r.settings){Set-QvForm $r.settings}
        if($r.message){$ui.QvLastLaunch.Text=$r.message}
        if($r.chain){$ui.QvChain.Text=$r.chain;$ui.QvState.Text='Contrôles du kit passés. Réglages ACE et rendu VR à vérifier.'}
        elseif($r.ok){Refresh-QuadView;Refresh-Status}
        elseif($r.error){$ui.QvChain.Text=$r.error;$ui.QvState.Text='Action bloquée : voir la raison ci-dessous ou dans le journal.'}
    }
}
$ui.BtnQvSave.Add_Click({Invoke-QvForm 'Save'})
$ui.BtnQvPlan.Add_Click({Invoke-QvForm 'Plan'})
$ui.BtnQvLaunch.Add_Click({Invoke-QvForm 'Launch'})
$ui.BtnQvRefresh.Add_Click({Refresh-QuadView})
$ui.BtnQvRestore.Add_Click({Invoke-Engine @('-Action','Restore') -Runner $script:QvEngine -Label 'Restauration des modules' -OnDone {param($r) Refresh-QuadView;Refresh-Status}})
$ui.BtnQvLogs.Add_Click({$dir=Join-Path $DataDir 'quadview';[IO.Directory]::CreateDirectory($dir)|Out-Null;Start-Process explorer.exe -ArgumentList ('"'+$dir+'"')})
$Win.Add_Closing({
    param($s,$e)
    if($script:Current -and $script:Current.Runner -eq $script:QvEngine -and $script:Current.Args -contains 'Launch') {
        $e.Cancel=$true;$ui.Status.Text='Fermez ACE avant le kit : la session doit restaurer Cheeky et Toolkit.'
    }
})
Set-QvForm (Qv-Defaults)
