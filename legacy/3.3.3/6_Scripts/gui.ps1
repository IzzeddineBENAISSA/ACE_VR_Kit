# ACE VR Kit - interface graphique (PowerShell + WPF, rien à installer).
# Toutes les actions passent par le moteur install.ps1 (même code que les .bat), lancé en arrière-plan.
# Fichier enregistré en UTF-8 AVEC BOM : indispensable pour que PowerShell 5.1 lise les accents.

param(
    [string]$OrigSid = "",
    [switch]$NoElevate,      # test : ne pas demander les droits administrateur
    [string]$Screenshot = "", # test : capture chaque onglet en PNG dans ce dossier puis ferme
    [switch]$ShotToggleHelmet, # test : en mode capture, clique la case du casque avant la 1re capture
    [int]$ShotSs = 0,          # test : en mode capture, met le curseur de supersampling à cette valeur avant la capture de l'onglet Crop
    [switch]$ShotQvPlan       # test : verifie le lancement QuadView sans lancer ACE
)

$ErrorActionPreference = "Stop"
$Engine = Join-Path $PSScriptRoot "install.ps1"
$DataDir = Join-Path $env:LOCALAPPDATA "ACE_VR_Kit"

# Keep the UI and ACE at the user's normal integrity level: OpenXR ignores layer paths when elevated.
# install.ps1 requests elevation only for the installation operations that require it.
$me = [Security.Principal.WindowsIdentity]::GetCurrent()
$isAdmin = (New-Object Security.Principal.WindowsPrincipal($me)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $OrigSid) { $OrigSid = $me.User.Value }

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms
if($Screenshot){[Windows.Media.RenderOptions]::ProcessRenderMode=[Windows.Interop.RenderMode]::SoftwareOnly}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="ACE VR Kit" Width="1180" Height="840" MinWidth="1000" MinHeight="700"
        WindowStartupLocation="CenterScreen" Background="#1B1D23" Foreground="#E6E8EE" FontFamily="Segoe UI" FontSize="13">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="Background" Value="#2F6FA8"/>
      <Setter Property="Padding" Value="14,6"/>
      <Setter Property="Margin" Value="0,0,8,8"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="{TemplateBinding Background}" CornerRadius="5" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.85"/></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Background" Value="#3A3D47"/><Setter Property="Foreground" Value="#8A8F9C"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#1E9E5A"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style x:Key="Danger" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#B5473A"/>
    </Style>
    <Style TargetType="GroupBox">
      <Setter Property="Foreground" Value="#9CC9F0"/>
      <Setter Property="BorderBrush" Value="#353946"/>
      <Setter Property="Margin" Value="0,0,0,12"/>
      <Setter Property="Padding" Value="10,8"/>
    </Style>
    <Style TargetType="TextBlock"><Setter Property="TextWrapping" Value="Wrap"/></Style>
    <Style TargetType="CheckBox"><Setter Property="Foreground" Value="#E6E8EE"/><Setter Property="Margin" Value="0,3"/></Style>
    <Style TargetType="RadioButton"><Setter Property="Foreground" Value="#E6E8EE"/><Setter Property="Margin" Value="0,3"/></Style>
    <Style TargetType="ListBox">
      <Setter Property="Background" Value="#1F2129"/>
      <Setter Property="Foreground" Value="#E6E8EE"/>
      <Setter Property="BorderBrush" Value="#353946"/>
      <Setter Property="ScrollViewer.HorizontalScrollBarVisibility" Value="Disabled"/>
    </Style>
    <Style TargetType="TabItem">
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="TabItem">
            <Border x:Name="t" Background="#242731" BorderBrush="#353946" BorderThickness="1,1,1,0" CornerRadius="6,6,0,0" Padding="16,8" Margin="0,0,4,0">
              <ContentPresenter ContentSource="Header" TextElement.Foreground="#C9CDD8"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsSelected" Value="True"><Setter TargetName="t" Property="Background" Value="#2F6FA8"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <!-- Ligne de liste sur deux lignes : titre + détail -->
    <DataTemplate x:Key="TwoLines">
      <DockPanel Margin="2,4">
        <TextBlock DockPanel.Dock="Left" Text="{Binding icon}" Foreground="{Binding color}" FontSize="15" Width="24" VerticalAlignment="Top"/>
        <StackPanel>
          <TextBlock Text="{Binding title}" FontWeight="SemiBold" Foreground="#E6E8EE"/>
          <TextBlock Text="{Binding detail}" Foreground="#9AA0AE" FontSize="12"/>
        </StackPanel>
      </DockPanel>
    </DataTemplate>
  </Window.Resources>

  <Grid Margin="14">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="6"/>
      <RowDefinition Height="190"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <!-- En-tête -->
    <Grid Grid.Row="0" Margin="0,0,0,10">
      <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
      <StackPanel>
        <TextBlock Text="ACE VR Kit" FontSize="24" FontWeight="SemiBold"/>
        <TextBlock Foreground="#8A8F9C" Text="QuadView · Cheeky Foveated DLSS · DLSS · OpenXR Toolkit (PrimaShock) · casque Le Dour"/>
        <TextBlock x:Name="HeaderData" Foreground="#6A707E" FontSize="11"/>
      </StackPanel>
      <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
        <Border x:Name="HealthBadge" CornerRadius="12" Padding="12,4" Background="#3A3D47" Margin="0,0,10,0" VerticalAlignment="Center">
          <TextBlock x:Name="HealthText" Text="État : contrôle en cours..." FontWeight="SemiBold"/>
        </Border>
        <Button x:Name="BtnRefresh" Content="Actualiser l'état" Margin="0"/>
      </StackPanel>
    </Grid>

    <TabControl x:Name="Tabs" Grid.Row="1" Background="#242731" BorderBrush="#353946" Padding="14">

      <!-- 1. Tableau de bord -->
      <TabItem Header="Tableau de bord">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="440"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <StackPanel>
              <GroupBox Header="Casque de pilote virtuel">
                <StackPanel>
                  <CheckBox x:Name="HelmetBox" IsEnabled="False" FontSize="14">
                    <TextBlock Text="Afficher le casque de pilote virtuel (helmet)"/>
                  </CheckBox>
                  <TextBlock x:Name="HelmetState" Foreground="#9AA0AE" FontSize="12" Margin="22,2,0,0" Text="État : contrôle en cours..."/>
                  <TextBlock x:Name="HelmetLast" Foreground="#9AA0AE" FontSize="12" Margin="22,2,0,0"/>
                  <TextBlock Foreground="#6A707E" FontSize="11" Margin="22,4,0,0" Text="Pris en compte au prochain lancement d'ACE (Le Dour ne le change pas en cours de partie). Les réglages du casque (image, distance, luminosité) ne changent pas."/>
                </StackPanel>
              </GroupBox>
              <GroupBox Header="Ce PC">
                <Grid x:Name="InfoGrid"><Grid.ColumnDefinitions><ColumnDefinition Width="150"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions></Grid>
              </GroupBox>
              <GroupBox Header="Dossier d'Assetto Corsa EVO">
                <StackPanel>
                  <TextBox x:Name="AcePathBox" IsReadOnly="True" Margin="0,0,0,8"/>
                  <StackPanel Orientation="Horizontal">
                    <Button x:Name="BtnAcePick" Content="Choisir..."/>
                    <Button x:Name="BtnAceAuto" Content="Détection automatique"/>
                  </StackPanel>
                </StackPanel>
              </GroupBox>
            </StackPanel>
          </ScrollViewer>
          <GroupBox Grid.Column="2" Header="Contrôle des modules">
            <DockPanel>
              <TextBlock DockPanel.Dock="Bottom" Foreground="#8A8F9C" Margin="0,8,0,0" Text="Chaque ligne vérifie ce qui est réellement sur le disque et dans le registre, comparé au kit et à vos choix (carte, version DLSS, calibration ou profil actif)."/>
              <ListBox x:Name="StepsList" ItemTemplate="{StaticResource TwoLines}"/>
            </DockPanel>
          </GroupBox>
        </Grid>
      </TabItem>

      <!-- 2. Installation -->
      <TabItem Header="Installation">
        <ScrollViewer VerticalScrollBarVisibility="Auto">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <StackPanel Grid.Column="0">
            <GroupBox Header="Carte graphique (résolution forcée)">
              <StackPanel>
                <RadioButton x:Name="GpuAuto" GroupName="gpu" IsChecked="True" Content="Automatique (carte détectée)"/>
                <TextBlock x:Name="GpuDetected" Foreground="#8A8F9C" Margin="22,0,0,6"/>
                <RadioButton x:Name="GpuManual" GroupName="gpu" Content="Choix manuel"/>
                <StackPanel Orientation="Horizontal" Margin="22,4,0,0">
                  <ComboBox x:Name="GpuCombo" Width="270" IsEnabled="False">
                    <ComboBoxItem Tag="RTX5090" Content="RTX 5090 (référence, facteur 1,00)"/>
                    <ComboBoxItem Tag="RTX5080" Content="RTX 5080 (facteur 0,81 par côté)"/>
                    <ComboBoxItem Tag="RTX4090" Content="RTX 4090 (profil 5080)"/>
                    <ComboBoxItem Tag="Custom" Content="Personnalisé (% des pixels)"/>
                  </ComboBox>
                  <TextBox x:Name="GpuPercent" Width="50" Margin="8,0,4,0" Text="66" IsEnabled="False" VerticalContentAlignment="Center"/>
                  <TextBlock Text="%" VerticalAlignment="Center"/>
                </StackPanel>
                <TextBlock Foreground="#8A8F9C" Margin="0,8,0,0" Text="La carte fixe le supersampling par défaut : 5090 = 110 % (référence, 5709×2430 sur Dream Air), 5080 et 4090 = 89 % (5090 = 152 % d'une 5080). Personnalisé : 66 % = niveau 5080. Un supersampling réglé dans l'onglet Crop et résolution reste prioritaire."/>
              </StackPanel>
            </GroupBox>
            <GroupBox Header="DLSS">
              <StackPanel>
                <TextBlock Foreground="#9AA0AE" Margin="0,0,0,4" Text="Super Resolution (nvngx_dlss.dll)"/>
                <ComboBox x:Name="DlssCombo" Width="340" HorizontalAlignment="Left"/>
                <TextBlock Foreground="#9AA0AE" Margin="0,10,0,4" Text="DLSS 5 Neural Rendering (nvngx_dlssnr.dll, activé dans Cheeky avec F8)"/>
                <ComboBox x:Name="NrCombo" Width="340" HorizontalAlignment="Left"/>
                <TextBlock Foreground="#8A8F9C" Margin="0,6,0,0" Text="SR 310.9.16 : signée NVIDIA. NR 310.9.16 compat-fp16 : nouveau modèle annoncé jusqu'à 2× plus rapide par NVIDIA, version non signée, à valider en jeu avec Cheeky. NR 310.8 : version utilisée jusqu'au 17/10."/>
              </StackPanel>
            </GroupBox>
          </StackPanel>
          <StackPanel Grid.Column="2">
            <GroupBox Header="Modules à installer">
              <StackPanel>
                <CheckBox x:Name="ModCheeky" IsChecked="True" Content="Cheeky Foveated DLSS 0.5.5 (fovéation par eye tracking)"/>
                <CheckBox x:Name="ModDlss" IsChecked="True" Content="DLSS SR + NR dans le dossier du jeu"/>
                <CheckBox x:Name="ModToolkit" IsChecked="True" Content="OpenXR Toolkit + PrimaShock (crop, résolution, couleurs)"/>
                <CheckBox x:Name="ModHelmet" IsChecked="True" Content="Casque Le Dour (affichage du casque du pilote)"/>
              </StackPanel>
            </GroupBox>
            <GroupBox Header="Mode">
              <StackPanel>
                <CheckBox x:Name="CleanBox" IsChecked="True" Content="Installation propre : nettoyer d'abord les résidus des anciennes versions"/>
                <TextBlock Foreground="#8A8F9C" Margin="22,0,0,0" Text="Anciens chargeurs, restes ReShade/RenoDX/OptiScaler/NLSG, couches OpenXR mortes, gros journaux Cheeky. Tout part en quarantaine réversible (onglet Désinstallation)."/>
              </StackPanel>
            </GroupBox>
            <StackPanel Orientation="Horizontal" Margin="0,4,0,0">
              <Button x:Name="BtnDryRun" Content="Essai à blanc"/>
              <Button x:Name="BtnInstall" Style="{StaticResource Primary}" Content="Installer"/>
            </StackPanel>
            <TextBlock Foreground="#E0B060" Margin="0,8,0,0" Text="Après l'installation, dans ACE (menu VR) : Pixel Density 90 %, DLSS Balanced, eye tracked foveated rendering activé. Casque autre qu'un Dream Air : onglet Crop et résolution > Mesurer le casque."/>
          </StackPanel>
        </Grid>
        </ScrollViewer>
      </TabItem>

      <!-- 3. Crop et résolution -->
      <TabItem Header="Crop et résolution">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="400"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <StackPanel>
              <GroupBox Header="Casque">
                <StackPanel>
                  <Grid x:Name="MeasureGrid"><Grid.ColumnDefinitions><ColumnDefinition Width="140"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions></Grid>
                  <Button x:Name="BtnCalibrate" Content="Mesurer le casque et recalculer" HorizontalAlignment="Left" Margin="0,10,0,8"/>
                  <TextBlock Foreground="#8A8F9C" FontSize="12" Text="Avant la mesure : lancer ACE en VR jusqu'au menu, attendre 10 s, quitter. La mesure lit la résolution native et les angles du casque dans le journal de Le Dour, puis recalcule le crop pour garder les mêmes angles que la référence. Elle remplace un réglage manuel."/>
                </StackPanel>
              </GroupBox>
              <GroupBox Header="Référence validée le 17/10">
                <TextBlock Foreground="#9AA0AE" FontSize="12" Text="Dream Air + RTX 5090 : crop 31 % en haut et 75 % en bas, réglé en jeu pour s'arrêter au bord du casque Le Dour (plus aucun pixel calculé derrière). Supersampling 110 %, soit 5709 × 2430 par œil. Autres casques : mêmes angles (13,8° en haut, 33,4° en bas). RTX 5080 / 4090 : supersampling 89 %."/>
              </GroupBox>
            </StackPanel>
          </ScrollViewer>
          <GroupBox Grid.Column="2" Header="Crop et supersampling (OpenXR Toolkit PrimaShock)">
            <DockPanel>
              <!-- Boutons toujours visibles en bas du cadre -->
              <StackPanel DockPanel.Dock="Bottom" Margin="0,6,0,0">
                <CheckBox x:Name="CropUpdateProfile" IsChecked="True" Visibility="Collapsed" Margin="0,0,0,6">
                  <TextBlock x:Name="CropUpdateProfileText" Text="Mettre aussi à jour le profil actif"/>
                </CheckBox>
                <StackPanel Orientation="Horizontal">
                  <Button x:Name="BtnCropRef" Content="Valeurs de référence"/>
                  <Button x:Name="BtnCropAdopt" Content="Reprendre les réglages actuels du Toolkit"/>
                  <Button x:Name="BtnCropApply" Style="{StaticResource Primary}" Content="Appliquer"/>
                </StackPanel>
                <TextBlock Foreground="#8A8F9C" FontSize="11" Text="Appliquer écrit les valeurs dans Toolkit (ACE fermé, anciennes valeurs sauvegardées) et les mémorise : l'installation et le contrôle les respectent. Réglé en jeu (menu Toolkit, CTRL+F2) ? « Reprendre les réglages actuels »."/>
              </StackPanel>
            <ScrollViewer VerticalScrollBarVisibility="Auto">
              <StackPanel>
                <Grid>
                  <Grid.ColumnDefinitions><ColumnDefinition Width="210"/><ColumnDefinition Width="*"/><ColumnDefinition Width="56"/><ColumnDefinition Width="24"/></Grid.ColumnDefinitions>
                  <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
                  <TextBlock Text="Haut : % de l'angle gardé" VerticalAlignment="Center"/>
                  <Slider x:Name="CropUpSlider" Grid.Column="1" Minimum="10" Maximum="100" Value="31" TickFrequency="1" IsSnapToTickEnabled="True" SmallChange="1" LargeChange="5" Margin="8,8" VerticalAlignment="Center"/>
                  <TextBox Grid.Column="2" Text="{Binding Value, ElementName=CropUpSlider, UpdateSourceTrigger=PropertyChanged}" VerticalContentAlignment="Center" HorizontalContentAlignment="Right" Padding="2"/>
                  <TextBlock Grid.Column="3" Text="%" Margin="6,0,0,0" VerticalAlignment="Center"/>
                  <TextBlock Grid.Row="1" Text="Bas : % de l'angle gardé" VerticalAlignment="Center"/>
                  <Slider x:Name="CropDownSlider" Grid.Row="1" Grid.Column="1" Minimum="10" Maximum="100" Value="75" TickFrequency="1" IsSnapToTickEnabled="True" SmallChange="1" LargeChange="5" Margin="8,8" VerticalAlignment="Center"/>
                  <TextBox Grid.Row="1" Grid.Column="2" Text="{Binding Value, ElementName=CropDownSlider, UpdateSourceTrigger=PropertyChanged}" VerticalContentAlignment="Center" HorizontalContentAlignment="Right" Padding="2"/>
                  <TextBlock Grid.Row="1" Grid.Column="3" Text="%" Margin="6,0,0,0" VerticalAlignment="Center"/>
                  <TextBlock Grid.Row="2" Text="Supersampling" VerticalAlignment="Center"/>
                  <Slider x:Name="SsSlider" Grid.Row="2" Grid.Column="1" Minimum="30" Maximum="200" Value="110" TickFrequency="1" IsSnapToTickEnabled="True" SmallChange="1" LargeChange="5" Margin="8,8" VerticalAlignment="Center"/>
                  <TextBox Grid.Row="2" Grid.Column="2" Text="{Binding Value, ElementName=SsSlider, UpdateSourceTrigger=PropertyChanged}" VerticalContentAlignment="Center" HorizontalContentAlignment="Right" Padding="2"/>
                  <TextBlock Grid.Row="2" Grid.Column="3" Text="%" Margin="6,0,0,0" VerticalAlignment="Center"/>
                </Grid>
                <TextBlock x:Name="CropHint" Foreground="#8A8F9C" FontSize="12" Margin="0,2,0,0" Text="Toolkit garde ce pourcentage de l'angle du casque. Plus petit = plus de crop = moins de pixels calculés."/>
                <Border Background="#1F2129" BorderBrush="#353946" BorderThickness="1" CornerRadius="6" Padding="14,10" Margin="0,12,0,10">
                  <StackPanel>
                    <TextBlock Text="Résolution finale par œil (ce que Toolkit demandera à ACE)" Foreground="#9AA0AE"/>
                    <TextBlock x:Name="CropResult" FontSize="28" FontWeight="SemiBold" Foreground="#6BD68F" Text="–"/>
                    <TextBlock x:Name="CropDetail" Foreground="#C9CDD8" Margin="0,2,0,0"/>
                  </StackPanel>
                </Border>
                <Grid x:Name="CropGrid"><Grid.ColumnDefinitions><ColumnDefinition Width="190"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions></Grid>
              </StackPanel>
            </ScrollViewer>
            </DockPanel>
          </GroupBox>
        </Grid>
      </TabItem>

      <!-- 4. Profils -->
      <TabItem Header="Profils de réglages">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="360"/></Grid.ColumnDefinitions>
          <GroupBox Header="Profils enregistrés (★ = actif)">
            <ListBox x:Name="ProfileList" ItemTemplate="{StaticResource TwoLines}"/>
          </GroupBox>
          <StackPanel Grid.Column="2">
            <GroupBox Header="Enregistrer la configuration actuelle">
              <StackPanel>
                <TextBlock Text="Nom"/>
                <TextBox x:Name="ProfName" Margin="0,2,0,6"/>
                <TextBlock Text="Description"/>
                <TextBox x:Name="ProfDesc" Margin="0,2,0,6"/>
                <CheckBox x:Name="ProfCheeky" Content="Inclure les réglages Cheeky (son .ini, menu F8)"/>
                <Button x:Name="BtnProfSave" Style="{StaticResource Primary}" Content="Enregistrer" HorizontalAlignment="Left" Margin="0,6,0,0"/>
                <TextBlock Foreground="#8A8F9C" Text="Un profil contient les réglages OpenXR Toolkit d'ACE (crop, résolution, netteté, couleurs), ceux du casque Le Dour et, en option, ceux de Cheeky."/>
              </StackPanel>
            </GroupBox>
            <GroupBox Header="Profil sélectionné">
              <WrapPanel>
                <Button x:Name="BtnProfApply" Style="{StaticResource Primary}" Content="Appliquer"/>
                <Button x:Name="BtnProfDiff" Content="Comparer avec l'actuel"/>
                <Button x:Name="BtnProfDup" Content="Dupliquer"/>
                <Button x:Name="BtnProfRename" Content="Renommer"/>
                <Button x:Name="BtnProfExport" Content="Exporter..."/>
                <Button x:Name="BtnProfImport" Content="Importer..."/>
                <Button x:Name="BtnProfDelete" Style="{StaticResource Danger}" Content="Supprimer"/>
              </WrapPanel>
            </GroupBox>
          </StackPanel>
        </Grid>
      </TabItem>

      <!-- 5. Désinstallation / nettoyage -->
      <TabItem Header="Désinstallation">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <Grid>
            <Grid.RowDefinitions><RowDefinition Height="3*"/><RowDefinition Height="2*"/></Grid.RowDefinitions>
            <GroupBox Header="Nettoyer les résidus des anciennes versions">
              <DockPanel>
                <StackPanel DockPanel.Dock="Top" Orientation="Horizontal">
                  <Button x:Name="BtnScan" Content="Analyser"/>
                  <Button x:Name="BtnCleanSel" Style="{StaticResource Primary}" Content="Mettre la sélection en quarantaine"/>
                </StackPanel>
                <ListBox x:Name="ResidueList"/>
              </DockPanel>
            </GroupBox>
            <GroupBox Grid.Row="1" Header="Quarantaine (tout ce qui a été retiré, restaurable)">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Bottom" Margin="0,8,0,0">
                  <Button x:Name="BtnQRestore" Content="Restaurer"/>
                  <Button x:Name="BtnQEmpty" Style="{StaticResource Danger}" Content="Vider cette session"/>
                  <Button x:Name="BtnQEmptyAll" Style="{StaticResource Danger}" Content="Tout vider (définitif)"/>
                </WrapPanel>
                <ListBox x:Name="QuarList" ItemTemplate="{StaticResource TwoLines}"/>
              </DockPanel>
            </GroupBox>
          </Grid>
          <StackPanel Grid.Column="2">
            <GroupBox Header="Revenir à une sauvegarde">
              <StackPanel>
                <ComboBox x:Name="BackupCombo" Margin="0,0,0,8"/>
                <WrapPanel>
                  <Button x:Name="BtnBackupBrowse" Content="Autre dossier..."/>
                  <Button x:Name="BtnRestoreDry" Content="Essai à blanc"/>
                  <Button x:Name="BtnRestore" Style="{StaticResource Primary}" Content="Revenir à cette sauvegarde"/>
                </WrapPanel>
                <TextBlock Foreground="#8A8F9C" Text="★ = état d'origine, capturé avant la première installation par le kit 3.0. « Autre dossier » accepte aussi les sauvegardes _backups de l'ancien kit (restauration des fichiers seulement)."/>
              </StackPanel>
            </GroupBox>
            <GroupBox Header="Désinstallation complète">
              <StackPanel>
                <TextBlock Text="Retire Cheeky (fichiers + couche OpenXR), le casque Le Dour, les réglages Toolkit d'ACE et remet le DLSS d'origine si une sauvegarde d'origine existe. OpenXR Toolkit reste installé (utilisé par d'autres jeux)."/>
                <CheckBox x:Name="RestoreTkDll" Content="Remettre aussi la DLL OpenXR Toolkit d'origine (au lieu de PrimaShock)" Margin="0,6"/>
                <StackPanel Orientation="Horizontal">
                  <Button x:Name="BtnFullDry" Content="Essai à blanc"/>
                  <Button x:Name="BtnFull" Style="{StaticResource Danger}" Content="Désinstaller"/>
                </StackPanel>
              </StackPanel>
            </GroupBox>
          </StackPanel>
        </Grid>
      </TabItem>

      <!-- 6. Journaux -->
      <TabItem Header="Journaux">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="360"/><ColumnDefinition Width="12"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <DockPanel>
            <WrapPanel DockPanel.Dock="Bottom" Margin="0,8,0,0">
              <Button x:Name="BtnLogsRefresh" Content="Actualiser"/>
              <Button x:Name="BtnLogsOpen" Content="Ouvrir le dossier"/>
              <Button x:Name="BtnLogCopy" Content="Copier le journal"/>
            </WrapPanel>
            <ListBox x:Name="LogFiles"/>
          </DockPanel>
          <TextBox x:Name="LogView" Grid.Column="2" IsReadOnly="True" FontFamily="Consolas" FontSize="12" Background="#111318" Foreground="#D0D4DE" BorderBrush="#353946" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto" TextWrapping="NoWrap"/>
        </Grid>
      </TabItem>
    </TabControl>

    <GridSplitter Grid.Row="2" Height="6" HorizontalAlignment="Stretch" Background="#1B1D23"/>
    <DockPanel Grid.Row="3">
      <DockPanel DockPanel.Dock="Top" Margin="0,0,0,4">
        <Button x:Name="BtnClearLog" DockPanel.Dock="Right" Content="Effacer" Padding="10,2" Margin="0"/>
        <TextBlock Text="Journal en direct" Foreground="#8A8F9C"/>
      </DockPanel>
      <RichTextBox x:Name="LiveLog" IsReadOnly="True" Background="#111318" Foreground="#D0D4DE" BorderBrush="#353946" FontFamily="Consolas" FontSize="12" VerticalScrollBarVisibility="Auto"/>
    </DockPanel>
    <TextBlock x:Name="Status" Grid.Row="4" Margin="0,8,0,0" Foreground="#8A8F9C" Text="Prêt."/>
  </Grid>
</Window>
'@

$Win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
$xaml.SelectNodes("//*[@*[local-name()='Name']]") | ForEach-Object { $n = $_.GetAttribute("Name", "http://schemas.microsoft.com/winfx/2006/xaml"); if ($n) { $ui[$n] = $Win.FindName($n) } }

$bc = New-Object System.Windows.Media.BrushConverter
function Brush([string]$hex) { $bc.ConvertFromString($hex) }
function Row([string]$icon, [string]$color, [string]$title, [string]$detail, $extra = @{}) {
    $o = [ordered]@{ icon = $icon; color = $color; title = $title; detail = $detail }
    foreach ($k in $extra.Keys) { $o[$k] = $extra[$k] }
    [pscustomobject]$o
}
function Msg([string]$text) { [System.Windows.MessageBox]::Show($Win, $text, "ACE VR Kit") | Out-Null }
function Confirm([string]$text) { [System.Windows.MessageBox]::Show($Win, $text, "ACE VR Kit", "YesNo", "Question") -eq "Yes" }

# --- Journal en direct ------------------------------------------------------------------------
function Add-LogLine([string]$text) {
    $t = $text.Trim()
    $color = if ($t -match '^(ECHEC|ECART|ERREUR)') { "#FF6B6B" } elseif ($t -match '^(ATTENTION|QUARANTAINE)') { "#F0B35A" } elseif ($t -match '^OK') { "#6BD68F" }
             elseif ($t -match '^(===|---|\[)') { "#6CC4FF" } elseif ($t -match '^INFO') { "#9AA0AE" } else { "#D0D4DE" }
    $p = New-Object System.Windows.Documents.Paragraph
    $p.Margin = New-Object System.Windows.Thickness(0)
    $r = New-Object System.Windows.Documents.Run($text)
    $r.Foreground = Brush $color
    [void]$p.Inlines.Add($r)
    [void]$ui.LiveLog.Document.Blocks.Add($p)
    $ui.LiveLog.ScrollToEnd()
}
$ui.LiveLog.Document.Blocks.Clear()
$ui.BtnClearLog.Add_Click({ $ui.LiveLog.Document.Blocks.Clear() })

# --- Appels au moteur, en arrière-plan, un à la fois -------------------------------------------
$script:Queue = New-Object System.Collections.Queue
$script:Current = $null
$sync = [hashtable]::Synchronized(@{ Lines = (New-Object System.Collections.Concurrent.ConcurrentQueue[string]); Done = $true; Exit = 0 })
$TmpDir = Join-Path $env:TEMP "ACE_VR_Kit_gui"; New-Item -ItemType Directory -Force $TmpDir | Out-Null
$script:AceOverride = ""

function Invoke-Engine([string[]]$EngineArgs, [scriptblock]$OnDone = $null, [string]$Label = "", [switch]$Quiet, [string]$Runner = "", [string]$CleanupFile = "") {
    $script:Queue.Enqueue(@{ Args = $EngineArgs; OnDone = $OnDone; Label = $Label; Quiet = [bool]$Quiet; Runner = $Runner; CleanupFile = $CleanupFile })
}
function Start-Next {
    if ($script:Current -or $script:Queue.Count -eq 0) { return }
    $job = $script:Queue.Dequeue()
    $job.Json = Join-Path $TmpDir ("r_{0}.json" -f [guid]::NewGuid().ToString("N"))
    $q = { param($s) if ($s -eq "" -or $s -match '[\s&]') { "`"$s`"" } else { $s } }
    $runner = if ($job.Runner) { $job.Runner } else { $Engine }
    $a = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$runner`"") + @($job.Args | ForEach-Object { & $q $_ }) + @("-NoPause", "-OrigSid", $OrigSid, "-OutJson", "`"$($job.Json)`"")
    if ($script:AceOverride -and ($job.Args -notcontains "-AcePath")) { $a += @("-AcePath", "`"$($script:AceOverride)`"") }
    if ($NoElevate) { $a += "-NoElevate" }
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "powershell.exe"; $psi.Arguments = ($a -join " ")
    $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [Text.Encoding]::GetEncoding([Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage)
    $proc = [Diagnostics.Process]::Start($psi)
    $sync.Done = $false; $sync.Exit = 0
    $rs = [runspacefactory]::CreateRunspace(); $rs.Open()
    $rs.SessionStateProxy.SetVariable("sync", $sync); $rs.SessionStateProxy.SetVariable("proc", $proc)
    $ps = [powershell]::Create(); $ps.Runspace = $rs
    [void]$ps.AddScript({
        while ($null -ne ($l = $proc.StandardOutput.ReadLine())) { $sync.Lines.Enqueue($l) }
        $err = $proc.StandardError.ReadToEnd()
        $proc.WaitForExit()
        # Certains outils (reg.exe...) écrivent leurs messages de réussite sur la sortie d'erreur :
        # on ne parle d'erreur que si le moteur s'est terminé en échec.
        $prefix = if ($proc.ExitCode -ne 0) { "ERREUR : " } else { "INFO sortie système : " }
        if ($err) { foreach ($e in ($err -split "`r?`n")) { if ($e.Trim()) { $sync.Lines.Enqueue($prefix + $e) } } }
        $sync.Exit = $proc.ExitCode; $sync.Done = $true
    })
    $job.Ps = $ps; $job.Handle = $ps.BeginInvoke(); $job.Rs = $rs
    $script:Current = $job
    if ($job.Label) { $ui.Status.Text = "En cours : $($job.Label)..." }
    Set-Busy $true
    if (-not $job.Quiet -and $job.Label) { Add-LogLine "--- $($job.Label) ---" }
}
function Set-Busy([bool]$busy) {
    foreach ($k in @($ui.Keys)) { if ($k -like "Btn*" -and $k -notin "BtnClearLog", "BtnLogsOpen", "BtnLogCopy") { $ui[$k].IsEnabled = -not $busy } }
    $ui.HelmetBox.IsEnabled = (-not $busy) -and $script:HelmetAvailable
    if($ui.QvForm){$ui.QvForm.IsEnabled=-not $busy;$ui.QvEnabled.IsEnabled=-not $busy}
}
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(120)
$timer.Add_Tick({
    if ($script:Current) {
        $l = $null
        while ($sync.Lines.TryDequeue([ref]$l)) { if (-not $script:Current.Quiet -or $l -match '^\s*(ECHEC|ERREUR)') { Add-LogLine $l } }
        if ($sync.Done -and $sync.Lines.IsEmpty) {
            $job = $script:Current; $script:Current = $null
            try { $job.Ps.EndInvoke($job.Handle) } catch {}
            $job.Ps.Dispose(); $job.Rs.Dispose()
            $res = $null
            if (Test-Path $job.Json) { try { $res = Get-Content $job.Json -Raw -Encoding UTF8 | ConvertFrom-Json } catch {}; Remove-Item $job.Json -ErrorAction SilentlyContinue }
            if ($job.CleanupFile -and (Test-Path -LiteralPath $job.CleanupFile)) { Remove-Item -LiteralPath $job.CleanupFile -ErrorAction SilentlyContinue }
            Set-Busy $false
            $ui.Status.Text = if ($res -and $res.ok -eq $false) { "Terminé avec une erreur : $($job.Label) (voir le journal)" } else { "Prêt." }
            if ($res -and $res.ok -eq $false -and $res.error -and $job.Quiet) { Add-LogLine "ECHEC : $($res.error)" }
            if ($job.OnDone) { try { & $job.OnDone $res } catch { Add-LogLine "ERREUR interface : $($_.Exception.Message)" } }
        }
    }
    Start-Next
})
$timer.Start()

# --- Choix de l'onglet Installation -------------------------------------------------------------
function Gpu-Args {
    if ($ui.GpuAuto.IsChecked) { return @("-GpuProfile", "Auto") }
    $item = $ui.GpuCombo.SelectedItem
    if (-not $item) { return @("-GpuProfile", "Auto") }
    if ($item.Tag -eq "Custom") { return @("-GpuProfile", "Custom", "-GpuPercent", ($ui.GpuPercent.Text -replace '[^\d]', '')) }
    @("-GpuProfile", $item.Tag)
}
function Install-Args {
    $mods = @()
    if ($ui.ModCheeky.IsChecked) { $mods += "Cheeky" }; if ($ui.ModDlss.IsChecked) { $mods += "Dlss" }
    if ($ui.ModToolkit.IsChecked) { $mods += "Toolkit" }; if ($ui.ModHelmet.IsChecked) { $mods += "Helmet" }
    $a = @("-Modules", ($mods -join ",")) + (Gpu-Args)
    if ($ui.DlssCombo.SelectedItem) { $a += @("-DlssVersion", $ui.DlssCombo.SelectedItem.Tag) }
    if ($ui.NrCombo.SelectedItem) { $a += @("-NrVersion", $ui.NrCombo.SelectedItem.Tag) }
    if ($ui.CleanBox.IsChecked) { $a += "-Clean" }
    , $a
}
$ui.GpuAuto.Add_Checked({ $ui.GpuCombo.IsEnabled = $false; $ui.GpuPercent.IsEnabled = $false })
$ui.GpuManual.Add_Checked({ $ui.GpuCombo.IsEnabled = $true; $ui.GpuPercent.IsEnabled = ($ui.GpuCombo.SelectedItem -and $ui.GpuCombo.SelectedItem.Tag -eq "Custom") })
$ui.GpuCombo.Add_SelectionChanged({ $ui.GpuPercent.IsEnabled = ($ui.GpuManual.IsChecked -and $ui.GpuCombo.SelectedItem -and $ui.GpuCombo.SelectedItem.Tag -eq "Custom") })
$ui.GpuCombo.SelectedIndex = 1

function Ask-Text([string]$prompt, [string]$default = "") {
    $d = New-Object System.Windows.Window
    $d.Title = "ACE VR Kit"; $d.Width = 420; $d.SizeToContent = "Height"; $d.WindowStartupLocation = "CenterOwner"; $d.Owner = $Win; $d.ResizeMode = "NoResize"
    $sp = New-Object System.Windows.Controls.StackPanel; $sp.Margin = New-Object System.Windows.Thickness(14)
    $tb = New-Object System.Windows.Controls.TextBlock; $tb.Text = $prompt; $tb.Margin = New-Object System.Windows.Thickness(0, 0, 0, 6); [void]$sp.Children.Add($tb)
    $box = New-Object System.Windows.Controls.TextBox; $box.Text = $default; [void]$sp.Children.Add($box)
    $ok = New-Object System.Windows.Controls.Button; $ok.Content = "OK"; $ok.Width = 90; $ok.Margin = New-Object System.Windows.Thickness(0, 10, 0, 0); $ok.HorizontalAlignment = "Right"; $ok.IsDefault = $true
    $ok.Add_Click({ $d.DialogResult = $true }); [void]$sp.Children.Add($ok)
    $d.Content = $sp; [void]$box.Focus()
    if ($d.ShowDialog()) { $box.Text.Trim() } else { "" }
}

# --- Tableau de bord ------------------------------------------------------------------------------
function Set-InfoRows($grid, $rows) {
    $grid.Children.Clear(); $grid.RowDefinitions.Clear()
    $i = 0
    foreach ($r in $rows) {
        $grid.RowDefinitions.Add((New-Object System.Windows.Controls.RowDefinition))
        $k = New-Object System.Windows.Controls.TextBlock; $k.Text = $r[0]; $k.Foreground = Brush "#8A8F9C"; $k.Margin = New-Object System.Windows.Thickness(0, 3, 0, 3)
        $v = New-Object System.Windows.Controls.TextBlock; $v.Text = "$($r[1])"; $v.Margin = New-Object System.Windows.Thickness(0, 3, 0, 3); $v.TextWrapping = "Wrap"
        if ($r.Count -gt 2 -and $r[2]) { $v.Foreground = Brush $r[2] }
        [System.Windows.Controls.Grid]::SetRow($k, $i); [System.Windows.Controls.Grid]::SetRow($v, $i); [System.Windows.Controls.Grid]::SetColumn($v, 1)
        [void]$grid.Children.Add($k); [void]$grid.Children.Add($v); $i++
    }
}
function Refresh-Status {
    $ui.HealthText.Text = "État : contrôle en cours..."; $ui.HealthBadge.Background = Brush "#3A3D47"
    Invoke-Engine @("-VerifyOnly") -Label "Contrôle de l'état" -Quiet -OnDone {
        param($r)
        if (-not $r) { $ui.HealthText.Text = "État : inconnu"; Show-Helmet $null; return }
        if ($r.ok -eq $false -and $r.error) { $ui.HealthText.Text = "Erreur : $($r.error)"; $ui.HealthBadge.Background = Brush "#7A2E2E"; Show-Helmet $r.helmet; return }
        $ui.AcePathBox.Text = $r.acePath
        $ui.HealthText.Text = if ($r.ok) { "✔ Conforme au kit" } else { "Écarts trouvés" }
        $ui.HealthBadge.Background = if ($r.ok) { Brush "#1E7A47" } else { Brush "#8A5A1E" }
        $cal = if ($r.calibration) { "{0} (mesure du {1})" -f $r.calibration.headset, $r.calibration.date } else { "aucune (valeurs du Dream Air)" }
        $av = @($r.antivirus)
        Set-InfoRows $ui.InfoGrid @(
            @("Version du kit", $r.kitVersion),
            @("Carte détectée", "$($r.gpu.detected)"),
            @("Profil de carte", ("{0} - {1}, supersampling par défaut {2} %" -f $r.gpu.label, $r.gpu.source, $r.gpu.ssDefault)),
            @("Casque", $(if ($r.headsetModel) { $r.headsetModel } elseif ($r.headset) { $r.headset } else { "non détecté (branché et allumé ?)" })),
            @("Runtime OpenXR", $r.runtime),
            @("Antivirus tiers", $(if ($av.Count) { $av -join ", " } else { "aucun" }), $(if ($av.Count) { "#F0B35A" } else { $null })),
            @("DLSS choisi", "SR $($r.dlssVersion), NR $($r.nrVersion)"),
            @("Valeurs Toolkit", ("crop {0}/{1}{2}, {3}×{4}" -f $r.expected.fov_up, $r.expected.fov_down, $(if ($r.expected.ss) { ", SS $($r.expected.ss) %" } else { "" }), $r.expected.width, $r.expected.height)),
            @("Origine des valeurs", $r.expected.source),
            @("Mesure du casque", $(if ($r.needsCalibration) { "À FAIRE (onglet Crop et résolution)" } else { $cal }), $(if ($r.needsCalibration) { "#F0B35A" } else { $null })),
            @("Profil actif", $(if ($r.activeProfile) { $r.activeProfile } else { "aucun" })),
            @("Sauvegarde d'origine", $(if ($r.originBackup) { $r.originBackup } else { "pas encore (créée à la 1re installation 3.0)" }))
        )
        $ui.StepsList.Items.Clear()
        foreach ($s in @($r.steps)) {
            $det = (@($s.problems) -join "  |  "); if (-not $det) { $det = "conforme" }
            [void]$ui.StepsList.Items.Add((Row $(if ($s.ok) { "✔" } else { "✖" }) $(if ($s.ok) { "#6BD68F" } else { "#FF6B6B" }) $s.name $det))
        }
        $ui.GpuDetected.Text = "Détectée : $($r.gpu.detected)"
        if ($ui.DlssCombo.Items.Count -eq 0) {
            foreach ($v in @($r.dlssVersions | Sort-Object { [version]$_ } -Descending)) {
                $it = New-Object System.Windows.Controls.ComboBoxItem; $it.Tag = $v
                $it.Content = switch ($v) { "310.9.16" { "310.9.16 (la plus récente)" } "310.9.1" { "310.9.1 (validée le 13/10)" } default { $v } }
                [void]$ui.DlssCombo.Items.Add($it)
                if ($v -eq $r.dlssVersion) { $ui.DlssCombo.SelectedItem = $it }
            }
            if (-not $ui.DlssCombo.SelectedItem -and $ui.DlssCombo.Items.Count) { $ui.DlssCombo.SelectedIndex = 0 }
        }
        if ($ui.NrCombo.Items.Count -eq 0) {
            foreach ($v in @($r.nrVersions | Sort-Object { [version]($_ -replace '[^\d.]', '') } -Descending)) {
                $it = New-Object System.Windows.Controls.ComboBoxItem; $it.Tag = $v
                $it.Content = switch ($v) { "310.9.16" { "310.9.16 compat-fp16 (DLSS 5 récent, par défaut)" } "310.8" { "310.8 (utilisée jusqu'au 17/10)" } default { $v } }
                [void]$ui.NrCombo.Items.Add($it)
                if ($v -eq $r.nrVersion) { $ui.NrCombo.SelectedItem = $it }
            }
            if (-not $ui.NrCombo.SelectedItem -and $ui.NrCombo.Items.Count) { $ui.NrCombo.SelectedIndex = 0 }
        }
        if ($r.gpu.source -eq "manuel" -and -not $script:GpuInit) {
            $ui.GpuManual.IsChecked = $true
            foreach ($it in $ui.GpuCombo.Items) { if ($it.Tag -eq $r.gpu.profile) { $ui.GpuCombo.SelectedItem = $it } }
            if ($r.gpu.percent) { $ui.GpuPercent.Text = "$($r.gpu.percent)" }
        }
        $script:GpuInit = $true
        $m = @($r.modules)
        if ($m.Count) { $ui.ModCheeky.IsChecked = $m -contains "Cheeky"; $ui.ModDlss.IsChecked = $m -contains "Dlss"; $ui.ModToolkit.IsChecked = $m -contains "Toolkit"; $ui.ModHelmet.IsChecked = $m -contains "Helmet" }
        Show-Helmet $r.helmet
    }
}
# --- Casque de pilote virtuel : la case reflète toujours le fichier acevo_settings.json réel -----
$script:HelmetAvailable = $false
function Show-Helmet($h) {
    $ui.HelmetBox.ToolTip = $null
    if (-not $h) {
        $script:HelmetAvailable = $false; $ui.HelmetBox.IsChecked = $false
        $ui.HelmetState.Text = "État : inconnu (contrôle impossible)"; $ui.HelmetState.Foreground = Brush "#9AA0AE"
    } elseif (-not $h.installed) {
        $script:HelmetAvailable = $false; $ui.HelmetBox.IsChecked = $false
        $ui.HelmetState.Text = "Casque Le Dour non installé : cocher le module Casque dans l'onglet Installation."; $ui.HelmetState.Foreground = Brush "#F0B35A"
        $ui.HelmetBox.ToolTip = "Le Dour n'est pas installé sur ce PC"
    } elseif ($h.fileExists -and -not $h.readable) {
        $script:HelmetAvailable = $false; $ui.HelmetBox.IsChecked = $false
        $ui.HelmetState.Text = "Réglages du casque illisibles : relancer l'installation (module Casque)."; $ui.HelmetState.Foreground = Brush "#FF6B6B"
        $ui.HelmetBox.ToolTip = $h.file
    } else {
        $script:HelmetAvailable = $true
        $on = [bool]$h.enabled
        $ui.HelmetBox.IsChecked = $on
        $ui.HelmetState.Text = if (-not $h.fileExists) { "État : réglages pas encore créés (casque masqué)" } elseif ($on) { "État : casque affiché" } else { "État : casque masqué" }
        $ui.HelmetState.Foreground = Brush $(if ($on) { "#6BD68F" } else { "#9AA0AE" })
        $ui.HelmetBox.ToolTip = $h.file
    }
    # Preuve : ce que Le Dour a réellement fait au dernier lancement d'ACE (journal acevo.log).
    $ls = if ($h) { $h.lastSession } else { $null }
    if ($ls) {
        $what = switch ($ls.state) { "affiche" { "casque affiché" } "masque" { "casque masqué" } default { "casque non affiché (échec : $($ls.detail))" } }
        $pending = $h.fileExists -and $h.readable -and ($ls.state -in "affiche", "masque") -and (($ls.state -eq "affiche") -ne [bool]$h.enabled)
        $ui.HelmetLast.Text = "Dernier lancement d'ACE ($($ls.time)) : $what" + $(if ($pending) { " → changera au prochain lancement" } else { "" })
        $ui.HelmetLast.Foreground = Brush $(if ($ls.state -eq "echec") { "#FF6B6B" } elseif ($pending) { "#F0B35A" } else { "#9AA0AE" })
    } else { $ui.HelmetLast.Text = "" }
    $ui.HelmetBox.IsEnabled = $script:HelmetAvailable -and -not $script:Current
}
# Click (et pas Checked/Unchecked) : seul un clic de l'utilisateur lance le moteur, pas la mise à jour par Show-Helmet.
# Le bloc OnDone s'exécute plus tard depuis le minuteur : il ne voit pas les variables locales du clic, d'où $script:HelmetWant.
$ui.HelmetBox.Add_Click({
    $script:HelmetWant = [bool]$ui.HelmetBox.IsChecked
    Invoke-Engine @("-HelmetOverlay", $(if ($script:HelmetWant) { "On" } else { "Off" })) -Label $(if ($script:HelmetWant) { "Affichage du casque de pilote virtuel" } else { "Masquage du casque de pilote virtuel" }) -OnDone {
        param($r)
        if ($r -and $r.helmet) { Show-Helmet $r.helmet } else { $ui.HelmetBox.IsChecked = -not $script:HelmetWant }
        if (-not $r -or $r.ok -eq $false) { Msg "Le casque n'a pas pu être modifié. Voir le journal en bas de la fenêtre." }
        elseif ($r.aceRunning) { Msg ("ACE est ouvert : le casque sera {0} au prochain lancement d'ACE.`n`nLe Dour ne change pas le casque en cours de partie : quitter ACE puis le relancer." -f $(if ($script:HelmetWant) { "affiché" } else { "masqué" })) }
        Refresh-Status
    }
})
$ui.BtnRefresh.Add_Click({ Refresh-Status })
$ui.BtnAcePick.Add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Dossier qui contient AssettoCorsaEVO.exe"
    if ($dlg.ShowDialog() -eq "OK") {
        if (Test-Path (Join-Path $dlg.SelectedPath "AssettoCorsaEVO.exe")) { $script:AceOverride = $dlg.SelectedPath; $ui.AcePathBox.Text = $dlg.SelectedPath; Refresh-Status }
        else { Msg "AssettoCorsaEVO.exe est absent de ce dossier." }
    }
})
$ui.BtnAceAuto.Add_Click({ $script:AceOverride = ""; Refresh-Status })

# --- Installation ---------------------------------------------------------------------------------
$ui.BtnDryRun.Add_Click({ Invoke-Engine (@("-DryRun") + (Install-Args)) -Label "Essai à blanc de l'installation" })
$ui.BtnInstall.Add_Click({
    if (-not ($ui.ModCheeky.IsChecked -or $ui.ModDlss.IsChecked -or $ui.ModToolkit.IsChecked -or $ui.ModHelmet.IsChecked)) { Msg "Cocher au moins un module."; return }
    if (-not (Confirm "Lancer l'installation ?`n`nACE doit être fermé. Tout ce qui est remplacé est sauvegardé, et les fichiers retirés partent en quarantaine réversible.")) { return }
    Invoke-Engine (Install-Args) -Label "Installation" -OnDone { param($r) Refresh-Status; Refresh-Lists; Refresh-Crop }
})

# --- Crop et résolution ---------------------------------------------------------------------------
# Le moteur fournit la mesure du casque et les valeurs attendues ; l'affichage se recalcule en direct avec la
# même formule que PrimaShock : largeur = native × SS, hauteur = native × (haut + bas) / 200 × SS.
$script:CropInfo = $null
function Round-Half([double]$x) { [int][math]::Round($x, [MidpointRounding]::AwayFromZero) }
function Crop-Values {
    $c = $script:CropInfo
    $up = [int]$ui.CropUpSlider.Value; $down = [int]$ui.CropDownSlider.Value; $ss = [int]$ui.SsSlider.Value
    # Valeurs non touchées : on affiche la résolution attendue exacte (profil ancien, résolution réglée à la main).
    if ($up -eq $c.up -and $down -eq $c.down -and $ss -eq $c.ss) { $w = [int]$c.width; $h = [int]$c.height }
    else { $w = Round-Half ($c.nativeWidth * $ss / 100); $h = Round-Half ($c.nativeHeight * ($up + $down) / 200 * $ss / 100) }
    @{ up = $up; down = $down; ss = $ss; w = $w; h = $h }
}
function Update-CropView {
    $c = $script:CropInfo
    if (-not $c) { $ui.CropResult.Text = "–"; $ui.CropDetail.Text = "Lecture de la mesure du casque..."; return }
    $v = Crop-Values
    $mp = $v.w * $v.h / 1e6
    $ui.CropResult.Text = "$($v.w) × $($v.h)"
    $ui.CropDetail.Text = ("{0:N1} Mpx par œil ({1:N1} Mpx pour les deux yeux), {2:N0} % des pixels natifs du casque ({3} × {4})" -f $mp, (2 * $mp), (100 * $v.w * $v.h / ($c.nativeWidth * $c.nativeHeight)), $c.nativeWidth, $c.nativeHeight)
    if ($c.current -and $c.current.width) {
        $pct = 100 * ($v.w * $v.h) / ($c.current.width * $c.current.height) - 100
        $ui.CropDetail.Text += "`n" + $(if ([math]::Abs($pct) -lt 0.05) { "Identique à ce qui est dans Toolkit." } else { "Par rapport à Toolkit actuellement ({0} × {1}) : {2:+0;-0} % de pixels à calculer" -f $c.current.width, $c.current.height, $pct })
    }
    $rows = @(
        @("Angles gardés", ("haut {0:N1}°, bas {1:N1}° (casque : {2:N1}° / {3:N1}°)" -f ($v.up / 100 * $c.angleUpDeg), ($v.down / 100 * $c.angleDownDeg), [double]$c.angleUpDeg, [double]$c.angleDownDeg)),
        @("Référence pour ce casque", "crop $($c.refUp) / $($c.refDown), supersampling $($c.ssDefault) % ($($c.gpu))")
    )
    $cu = $c.current
    if ($cu -and $cu.width) {
        $same = ($cu.fov_up -eq $v.up -and $cu.fov_down -eq $v.down -and $cu.width -eq $v.w -and $cu.height -eq $v.h -and (-not $cu.ss -or $cu.ss -eq $v.ss))
        $delta = if ($same) { "  (identique)" } else { "  → {0:+0;-0;0} % de pixels" -f (100 * ($v.w * $v.h) / ($cu.width * $cu.height) - 100) }
        $rows += , @("Actuel dans Toolkit", ("crop {0} / {1}, SS {2}, {3} × {4}{5}" -f $cu.fov_up, $cu.fov_down, $(if ($cu.ss) { "$($cu.ss) %" } else { "–" }), $cu.width, $cu.height, $delta), $(if ($same) { "#6BD68F" } else { "#F0B35A" }))
    }
    $rows += , @("Origine des valeurs", $c.source)
    Set-InfoRows $ui.CropGrid $rows
}
function Set-CropInfo($c) {
    $script:CropInfo = $c
    $ui.CropUpSlider.Value = $c.up; $ui.CropDownSlider.Value = $c.down; $ui.SsSlider.Value = $c.ss
    Set-InfoRows $ui.MeasureGrid @(
        @("Casque", $c.headset),
        @("Mesure", $(if ($c.measured) { "du $($c.measuredAt)" } else { "pas encore : valeurs du Dream Air" }), $(if ($c.measured) { $null } else { "#F0B35A" })),
        @("Résolution native", "$($c.nativeWidth) × $($c.nativeHeight) par œil"),
        @("Angles du casque", ("haut {0:N1}°, bas {1:N1}°" -f [double]$c.angleUpDeg, [double]$c.angleDownDeg))
    )
    if ($c.activeProfile) { $ui.CropUpdateProfile.Visibility = "Visible"; $ui.CropUpdateProfileText.Text = "Mettre aussi à jour le profil actif « $($c.activeProfile) » (sinon il est désactivé)" }
    else { $ui.CropUpdateProfile.Visibility = "Collapsed" }
    Update-CropView
}
function Refresh-Crop {
    Invoke-Engine (@("-Crop", "Preview") + (Gpu-Args)) -Label "Lecture du crop et de la résolution" -Quiet -OnDone {
        param($r)
        if ($r -and $r.crop) { Set-CropInfo $r.crop } else { $script:CropInfo = $null; $ui.CropDetail.Text = "Lecture impossible : voir le journal en bas de la fenêtre." }
    }
}
function Profile-Flag { if ($ui.CropUpdateProfile.Visibility -eq "Visible" -and $ui.CropUpdateProfile.IsChecked) { @("-UpdateActiveProfile") } else { @() } }
foreach ($s in $ui.CropUpSlider, $ui.CropDownSlider, $ui.SsSlider) { $s.Add_ValueChanged({ Update-CropView }) }
$ui.BtnCropRef.Add_Click({
    $c = $script:CropInfo; if (-not $c) { return }
    $ui.CropUpSlider.Value = $c.refUp; $ui.CropDownSlider.Value = $c.refDown; $ui.SsSlider.Value = $c.ssDefault
})
$ui.BtnCropAdopt.Add_Click({
    if (-not (Confirm "Reprendre les réglages actuels du Toolkit (crop, supersampling, résolution) comme choix de ce PC ?`n`nRien n'est réécrit dans Toolkit : l'installation et le contrôle respecteront ces valeurs.")) { return }
    Invoke-Engine (@("-Crop", "Adopt") + (Profile-Flag) + (Gpu-Args)) -Label "Reprise des réglages actuels du Toolkit" -OnDone { param($r) Refresh-Crop; Refresh-Status; Refresh-Profiles }
})
$ui.BtnCropApply.Add_Click({
    if (-not $script:CropInfo) { return }
    $v = Crop-Values
    if (-not (Confirm ("Appliquer dans Toolkit : crop {0} % / {1} %, supersampling {2} %, résolution {3} × {4} par œil ?`n`nACE doit être fermé. Les anciennes valeurs sont sauvegardées." -f $v.up, $v.down, $v.ss, $v.w, $v.h))) { return }
    Invoke-Engine (@("-Crop", "Apply", "-CropUp", "$($v.up)", "-CropDown", "$($v.down)", "-Supersampling", "$($v.ss)") + (Profile-Flag) + (Gpu-Args)) -Label "Application du crop et de la résolution" -OnDone { param($r) Refresh-Crop; Refresh-Status; Refresh-Profiles }
})
$ui.BtnCalibrate.Add_Click({
    if (-not (Confirm "Mesurer le casque et recalculer le crop ?`n`nAvant : lancer ACE en VR jusqu'au menu, attendre 10 s, quitter. ACE doit être fermé. Un réglage manuel du crop est remplacé, un profil actif est désactivé. Les anciennes valeurs sont sauvegardées.")) { return }
    Invoke-Engine (@("-Calibrate") + (Gpu-Args)) -Label "Mesure du casque" -OnDone { param($r) Refresh-Crop; Refresh-Status }
})

# --- Profils --------------------------------------------------------------------------------------
function Selected-Profile { $s = $ui.ProfileList.SelectedItem; if (-not $s -or -not $s.name) { Msg "Sélectionner un profil dans la liste."; return $null }; $s }
function Refresh-Profiles {
    Invoke-Engine @("-ProfileOp", "List") -Label "Liste des profils" -Quiet -OnDone {
        param($r)
        $ui.ProfileList.Items.Clear()
        if (-not $r) { return }
        foreach ($p in @($r.profiles)) {
            $detail = "{0}   ·   créé le {1}{2}{3}{4}" -f $p.summary, $p.created, $(if ($p.headset) { "   ·   $($p.headset)" } else { "" }), $(if ($p.hasCheeky) { "   ·   + Cheeky" } else { "" }), $(if ($p.description) { "`n$($p.description)" } else { "" })
            [void]$ui.ProfileList.Items.Add((Row $(if ($p.active) { "★" } else { "" }) "#F0C850" $p.name $detail @{ name = $p.name; hasCheeky = $p.hasCheeky; file = $p.file }))
        }
        if (-not @($r.profiles).Count) { [void]$ui.ProfileList.Items.Add((Row "" "#8A8F9C" "Aucun profil enregistré" "Enregistrer la configuration actuelle avec le panneau de droite." @{ name = "" })) }
    }
}
$ui.BtnProfSave.Add_Click({
    $n = $ui.ProfName.Text.Trim()
    if (-not $n) { Msg "Donner un nom au profil."; return }
    $exists = @($ui.ProfileList.Items | Where-Object { $_.name -eq $n }).Count
    if ($exists -and -not (Confirm "Le profil '$n' existe déjà. Le remplacer ?")) { return }
    $a = @("-ProfileOp", "Save", "-Name", $n, "-Description", $ui.ProfDesc.Text.Trim())
    if ($ui.ProfCheeky.IsChecked) { $a += "-WithCheeky" }
    Invoke-Engine $a -Label "Enregistrement du profil '$n'" -OnDone { param($r) Refresh-Profiles }
})
$ui.BtnProfApply.Add_Click({
    $p = Selected-Profile; if (-not $p) { return }
    if (-not (Confirm "Appliquer le profil '$($p.name)' ?`n`nACE doit être fermé. La configuration actuelle est d'abord enregistrée comme profil '_auto_avant_...'.")) { return }
    $a = @("-ProfileOp", "Apply", "-Name", $p.name)
    if ($p.hasCheeky -and (Confirm "Ce profil contient aussi les réglages Cheeky (.ini). Les appliquer ?")) { $a += "-WithCheeky" }
    Invoke-Engine $a -Label "Application du profil '$($p.name)'" -OnDone { param($r) Refresh-Profiles; Refresh-Status; Refresh-Crop }
})
$ui.BtnProfDiff.Add_Click({ $p = Selected-Profile; if ($p) { Invoke-Engine @("-ProfileOp", "Diff", "-Name", $p.name) -Label "Comparaison avec '$($p.name)'" } })
$ui.BtnProfDelete.Add_Click({ $p = Selected-Profile; if ($p -and (Confirm "Supprimer le profil '$($p.name)' ?")) { Invoke-Engine @("-ProfileOp", "Delete", "-Name", $p.name) -Label "Suppression du profil" -OnDone { param($r) Refresh-Profiles } } })
$ui.BtnProfRename.Add_Click({
    $p = Selected-Profile; if (-not $p) { return }
    $n = Ask-Text "Nouveau nom pour '$($p.name)' :" $p.name
    if ($n -and $n -ne $p.name) { Invoke-Engine @("-ProfileOp", "Rename", "-Name", $p.name, "-NewName", $n) -Label "Renommage du profil" -OnDone { param($r) Refresh-Profiles } }
})
$ui.BtnProfDup.Add_Click({
    $p = Selected-Profile; if (-not $p) { return }
    $n = Ask-Text "Nom de la copie :" "$($p.name) (copie)"
    if ($n) { Invoke-Engine @("-ProfileOp", "Import", "-Path", $p.file, "-Name", $n) -Label "Duplication du profil" -OnDone { param($r) Refresh-Profiles } }
})
$ui.BtnProfExport.Add_Click({
    $p = Selected-Profile; if (-not $p) { return }
    $dlg = New-Object Microsoft.Win32.SaveFileDialog; $dlg.FileName = "$($p.name).json"; $dlg.Filter = "Profil ACE VR Kit (*.json)|*.json"
    if ($dlg.ShowDialog($Win)) { Invoke-Engine @("-ProfileOp", "Export", "-Name", $p.name, "-Path", $dlg.FileName) -Label "Export du profil" }
})
$ui.BtnProfImport.Add_Click({
    $dlg = New-Object Microsoft.Win32.OpenFileDialog; $dlg.Filter = "Profil ACE VR Kit (*.json)|*.json"
    if ($dlg.ShowDialog($Win)) { Invoke-Engine @("-ProfileOp", "Import", "-Path", $dlg.FileName) -Label "Import du profil" -OnDone { param($r) Refresh-Profiles } }
})

# --- Désinstallation, résidus, sauvegardes, quarantaine ----------------------------------------
$script:BackupExtra = ""
function Refresh-Lists {
    Refresh-Profiles
    Invoke-Engine @("-ListBackups") -Label "Liste des sauvegardes" -Quiet -OnDone {
        param($r)
        $ui.BackupCombo.Items.Clear()
        if (-not $r) { return }
        foreach ($b in @($r.backups)) {
            $it = New-Object System.Windows.Controls.ComboBoxItem; $it.Tag = $b.stamp
            $it.Content = "{0}{1}   ·   {2} Mo{3}" -f $(if ($b.origin) { "★ " } else { "" }), $b.created, $b.sizeMB, $(if ($b.origin) { "   ·   état d'origine" } else { "" })
            [void]$ui.BackupCombo.Items.Add($it)
            if ($b.origin) { $ui.BackupCombo.SelectedItem = $it }
        }
        if ($script:BackupExtra) { $it = New-Object System.Windows.Controls.ComboBoxItem; $it.Tag = $script:BackupExtra; $it.Content = "Dossier : $($script:BackupExtra)"; [void]$ui.BackupCombo.Items.Add($it); $ui.BackupCombo.SelectedItem = $it }
        if (-not $ui.BackupCombo.SelectedItem -and $ui.BackupCombo.Items.Count) { $ui.BackupCombo.SelectedIndex = 0 }
    }
    Invoke-Engine @("-ListQuarantine") -Label "Liste de la quarantaine" -Quiet -OnDone {
        param($r)
        $ui.QuarList.Items.Clear()
        if (-not $r) { return }
        foreach ($q in @($r.quarantine)) {
            $title = "{0}   ·   {1}" -f $q.created, $q.operation
            $detail = "{0} élément(s), {1} Mo{2}" -f $q.count, $q.sizeMB, $(if ($q.restored) { "   ·   déjà restaurée" } else { "" })
            [void]$ui.QuarList.Items.Add((Row $(if ($q.restored) { "↺" } else { "▣" }) $(if ($q.restored) { "#8A8F9C" } else { "#F0B35A" }) $title $detail @{ stamp = $q.stamp; count = $q.count; sizeMB = $q.sizeMB }))
        }
        if (-not @($r.quarantine).Count) { [void]$ui.QuarList.Items.Add((Row "" "#8A8F9C" "Quarantaine vide" "" @{ stamp = "" })) }
    }
}
$ui.BtnScan.Add_Click({
    Invoke-Engine @("-ScanResidues") -Label "Analyse des résidus" -Quiet -OnDone {
        param($r)
        $ui.ResidueList.Items.Clear()
        if (-not $r) { return }
        foreach ($it in @($r.residues)) {
            # TextBlock comme contenu : sinon WPF prend le premier « _ » pour un raccourci clavier et l'efface.
            $tb = New-Object System.Windows.Controls.TextBlock; $tb.Text = "[$($it.category)]  $($it.label)"; $tb.TextWrapping = "Wrap"
            $cb = New-Object System.Windows.Controls.CheckBox; $cb.Content = $tb; $cb.ToolTip = "$($it.reason)`n$($it.target)"; $cb.Tag = $it.id; $cb.IsChecked = [bool]$it.default
            [void]$ui.ResidueList.Items.Add($cb)
        }
        $n = @($r.residues).Count
        Add-LogLine $(if ($n) { "OK  analyse : $n résidu(s) trouvé(s), $(@($r.residues | Where-Object { $_.default }).Count) coché(s) par défaut" } else { "OK  aucun résidu trouvé" })
    }
})
$ui.BtnCleanSel.Add_Click({
    $ids = @($ui.ResidueList.Items | Where-Object { $_.IsChecked } | ForEach-Object { $_.Tag })
    if (-not $ids.Count) { Msg "Lancer l'analyse puis cocher les éléments à retirer."; return }
    if (-not (Confirm "Mettre $($ids.Count) élément(s) en quarantaine ?`n`nC'est réversible : onglet Désinstallation > Quarantaine > Restaurer.")) { return }
    $f = Join-Path $TmpDir "items_$([guid]::NewGuid().ToString('N')).json"; ($ids | ConvertTo-Json) | Set-Content $f -Encoding UTF8
    Invoke-Engine @("-Uninstall", "Residues", "-ItemsFile", $f, "-AssumeYes") -Label "Nettoyage des résidus" -OnDone { param($r) $ui.ResidueList.Items.Clear(); Refresh-Lists; Refresh-Status }
})
$ui.BtnBackupBrowse.Add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog; $dlg.Description = "Dossier de sauvegarde (kit 3.0, ou dossier _backups\<date> de l'ancien kit)"
    if ($dlg.ShowDialog() -eq "OK") { $script:BackupExtra = $dlg.SelectedPath; Refresh-Lists }
})
function Backup-Arg { $s = $ui.BackupCombo.SelectedItem; if (-not $s) { Msg "Aucune sauvegarde sur ce PC pour l'instant."; return $null }; $s.Tag }
$ui.BtnRestoreDry.Add_Click({ $b = Backup-Arg; if ($b) { Invoke-Engine @("-Uninstall", "Restore", "-Backup", $b, "-DryRun") -Label "Essai à blanc du retour à la sauvegarde" } })
$ui.BtnRestore.Add_Click({
    $b = Backup-Arg; if (-not $b) { return }
    if (-not (Confirm "Revenir à l'état de cette sauvegarde ?`n`nACE doit être fermé. L'état actuel est d'abord sauvegardé, et ce qui est retiré part en quarantaine.")) { return }
    Invoke-Engine @("-Uninstall", "Restore", "-Backup", $b, "-AssumeYes") -Label "Retour à la sauvegarde" -OnDone { param($r) Refresh-Lists; Refresh-Status }
})
$ui.BtnFullDry.Add_Click({ $a = @("-Uninstall", "Full", "-DryRun"); if ($ui.RestoreTkDll.IsChecked) { $a += "-RestoreToolkitDll" }; Invoke-Engine $a -Label "Essai à blanc de la désinstallation" })
$ui.BtnFull.Add_Click({
    if (-not (Confirm "Désinstaller complètement Cheeky, le casque Le Dour et les réglages ACE de Toolkit ?`n`nACE doit être fermé. Tout part en quarantaine réversible.")) { return }
    $a = @("-Uninstall", "Full", "-AssumeYes"); if ($ui.RestoreTkDll.IsChecked) { $a += "-RestoreToolkitDll" }
    Invoke-Engine $a -Label "Désinstallation complète" -OnDone { param($r) Refresh-Lists; Refresh-Status }
})
function Selected-Quar { $s = $ui.QuarList.SelectedItem; if (-not $s -or -not $s.stamp) { Msg "Sélectionner une session de quarantaine."; return $null }; $s }
$ui.BtnQRestore.Add_Click({ $q = Selected-Quar; if ($q -and (Confirm "Remettre les $($q.count) élément(s) de cette quarantaine à leur place d'origine ?")) { Invoke-Engine @("-QuarantineRestore", $q.stamp) -Label "Restauration de la quarantaine" -OnDone { param($r) Refresh-Lists; Refresh-Status } } })
$ui.BtnQEmpty.Add_Click({ $q = Selected-Quar; if ($q -and (Confirm "Supprimer DÉFINITIVEMENT cette quarantaine ($($q.sizeMB) Mo) ?")) { Invoke-Engine @("-QuarantineEmpty", $q.stamp, "-AssumeYes") -Label "Vidage de la quarantaine" -OnDone { param($r) Refresh-Lists } } })
$ui.BtnQEmptyAll.Add_Click({ if (Confirm "Supprimer DÉFINITIVEMENT toute la quarantaine ?") { Invoke-Engine @("-QuarantineEmpty", "all", "-AssumeYes") -Label "Vidage de toute la quarantaine" -OnDone { param($r) Refresh-Lists } } })

# --- Journaux -----------------------------------------------------------------------------------
$LogDir = Join-Path $DataDir "logs"
function Refresh-LogFiles {
    $ui.LogFiles.Items.Clear()
    foreach ($f in Get-ChildItem $LogDir -Filter "*.log" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 200) {
        $what = [regex]::Match((Get-Content $f.FullName -TotalCount 1), '\) - (.+?) - ').Groups[1].Value
        $tb = New-Object System.Windows.Controls.TextBlock; $tb.Text = ("{0:dd/MM HH:mm:ss}   {1}" -f $f.LastWriteTime, $what)
        $it = New-Object System.Windows.Controls.ListBoxItem; $it.Content = $tb; $it.Tag = $f.FullName
        [void]$ui.LogFiles.Items.Add($it)
    }
    if ($ui.LogFiles.Items.Count) { $ui.LogFiles.SelectedIndex = 0 }
}
$ui.LogFiles.Add_SelectionChanged({ $s = $ui.LogFiles.SelectedItem; if ($s) { $ui.LogView.Text = [IO.File]::ReadAllText($s.Tag) } })
$ui.BtnLogsRefresh.Add_Click({ Refresh-LogFiles })
$ui.BtnLogsOpen.Add_Click({ Start-Process explorer.exe $LogDir })
$ui.BtnLogCopy.Add_Click({ if ($ui.LogView.Text) { [System.Windows.Clipboard]::SetText($ui.LogView.Text); $ui.Status.Text = "Journal copié dans le presse-papiers." } })
$ui.Tabs.Add_SelectionChanged({ param($s, $e) if ($e.OriginalSource -eq $ui.Tabs -and $ui.Tabs.SelectedIndex -eq 5) { Refresh-LogFiles } })

# --- Démarrage ------------------------------------------------------------------------------------
$ui.HeaderData.Text = "Données de ce PC (sauvegardes, quarantaine, profils, calibration, journaux) : $DataDir"
. (Join-Path $PSScriptRoot 'quadview-ui.ps1')
$Win.Add_ContentRendered({ Refresh-Status; Refresh-Lists; Refresh-Crop; Refresh-QuadView })

# Mode capture (tests) : attend la fin des appels, puis enregistre chaque onglet en PNG.
if ($Screenshot) {
    New-Item -ItemType Directory -Force $Screenshot | Out-Null
    $Win.ShowInTaskbar=$false;$Win.ShowActivated=$false;$Win.WindowStartupLocation='Manual';$Win.Left=-20000;$Win.Top=-20000
    $script:ShotStep = -1; $script:ShotWait = 0
    $shot = New-Object System.Windows.Threading.DispatcherTimer; $shot.Interval = [TimeSpan]::FromMilliseconds(400)
    $shot.Add_Tick({
        if ($script:Current -or $script:Queue.Count) { return }
        $script:ShotWait++
        if ($script:ShotWait -lt 3) { return }
        if ($ShotToggleHelmet -and -not $script:ShotToggled) {
            $script:ShotToggled = $true; $script:ShotWait = 0
            $ui.HelmetBox.IsChecked = -not $ui.HelmetBox.IsChecked
            $ui.HelmetBox.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
            return
        }
        if ($script:ShotStep -ge 0) {
            $Win.UpdateLayout()
            $root = $Win.Content
            # Render the content at the window size, including when the test process starts hidden.
            $w = [int]$Win.Width - 16; $h = [int]$Win.Height - 39
            $root.Measure((New-Object Windows.Size($w,$h)))
            $root.Arrange((New-Object Windows.Rect(0,0,$w,$h)))
            $root.UpdateLayout()
            # Let WPF finish its render pass after arranging the off-screen content.
            $frame=New-Object Windows.Threading.DispatcherFrame
            $renderTimer=New-Object Windows.Threading.DispatcherTimer
            $renderTimer.Interval=[TimeSpan]::FromMilliseconds(150);$renderTimer.Tag=$frame
            $renderTimer.Add_Tick({param($s,$e)$s.Stop();$s.Tag.Continue=$false})
            $renderTimer.Start();[Windows.Threading.Dispatcher]::PushFrame($frame)
            $bmp = New-Object System.Windows.Media.Imaging.RenderTargetBitmap($w, $h, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
            $bmp.Render($root)
            $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder; $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bmp))
            $fs = [IO.File]::Create((Join-Path $Screenshot ("onglet{0}.png" -f ($script:ShotStep + 1)))); $enc.Save($fs); $fs.Close()
        }
        $script:ShotStep++
        if ($script:ShotStep -ge $ui.Tabs.Items.Count) { $shot.Stop(); $Win.Close(); return }
        if ($script:ShotStep -eq 2 -and $ShotSs) { $ui.SsSlider.Value = $ShotSs }
        if ($script:ShotStep -eq 4) { $ui.BtnScan.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Button]::ClickEvent))) }
        if ($script:ShotStep -eq 6 -and $ShotQvPlan) {
            $ui.QvEnabled.IsChecked = $true
            $ui.BtnQvPlan.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Button]::ClickEvent)))
        }
        $ui.Tabs.SelectedIndex = $script:ShotStep; $script:ShotWait = 0
    })
    $Win.Add_ContentRendered({ $shot.Start() })
}

# Une erreur dans un gestionnaire d'événement ne doit pas fermer la fenêtre : elle est affichée dans le journal.
$Win.Dispatcher.Add_UnhandledException({
    param($s, $e)
    $ex = $e.Exception; while ($ex.InnerException) { $ex = $ex.InnerException }
    $where = ""; try { $where = $ex.ErrorRecord.InvocationInfo.PositionMessage } catch {}
    Add-LogLine ("ERREUR interface : " + $ex.Message)
    if ($where) { Add-LogLine $where }
    if ($Screenshot) { [Console]::Error.WriteLine("ERREUR interface : " + $ex.Message + "`n" + $where) }
    $e.Handled = $true
})
[void]$Win.ShowDialog()
$timer.Stop()
