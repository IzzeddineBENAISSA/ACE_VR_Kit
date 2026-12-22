# ACE VR Pulse 4.3.26

**By iYORIII Dz** · Assetto Corsa EVO · Windows x64 · English / [Français](README.fr.md)

[**Download for Windows x64**](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/download/v4.3.26/ACE-VR-Pulse-4.3.26-win-x64.zip) · [Release notes](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v4.3.26) · [Verify your download](PUBLICATION.md)

Pulse prepares OpenXR sessions for Assetto Corsa EVO. It detects your CPU, GPU, memory and headset resolution, then suggests a rendering profile and a frame rate target. By default, the target follows the active headset refresh rate. Actual performance depends on your hardware, settings and the scene.

[**Start here: illustrated first-run guide**](docs/first-run.md) · [Guide illustré en français](docs/premier-lancement.md)

![Pulse dashboard](docs/images/home-en.png)

## Quad view

Open **Advanced → Quad view → Settings and launch** to adjust Profile F, which combines Replay, DLAA and Toolkit cropping. Quad view has its own Custom slot, separate from stereo. [Illustrated guide](docs/first-run.md#quad-view).

## Before your first launch: DLSS SR

**4.3.26 defaults to DLSS Super Resolution 3.8.10** for compatible managed stereo launches. Pulse can download a missing version from the DLSS Swapper server, verify it, temporarily switch the game’s SR file, then restore the original on exit. NR and Frame Generation files are untouched.

To avoid the download and file switch, open **Advanced → Detailed settings → Installation** before playing and choose **Conserver la DLL présente dans le jeu**. [Illustrated instructions](docs/first-run.md#dlss-sr).

## Updating and reporting issues

**Using 4.3.13 or earlier?** Download the Windows ZIP above once. Extract into a fresh folder and open the new executable. Starting with 4.3.14, Pulse checks GitHub at startup and on **Refresh**. When a newer stable build is available, close EVO, restore any pending session and choose **Update now**. Pulse verifies the signed checksums before opening the new version.

**Beta log collection is off by default.** Enable it before a test under **Settings**. Export up to five recorded sessions to one local file. Review it before sharing; Pulse does not upload it. [Illustrated instructions](docs/first-run.md#optional-beta-diagnostics).

## EVO not found or version.dll conflict?

Pulse skips disconnected Steam libraries. If necessary, choose **Locate EVO** and select **AssettoCorsaEVO.exe**. For a conflicting **version.dll** in the game folder, choose **Review conflict**. Pulse only moves the file after confirmation and backup verification. This can disable another mod. [See the illustrated recovery steps](docs/first-run.md#installation-recovery).

## First launch

1. Install EVO through Steam and set up your GPU driver and headset's OpenXR runtime. Turn on the headset. The reference build is **EVO 0.10.2**, on Windows 10/11 x64 with .NET Framework 4.8 and Windows PowerShell 5.1.
2. Download the **Windows x64 ZIP** above, not GitHub's source archive. [Verify the signature and checksum](PUBLICATION.md), then extract the entire folder to a new location outside the game directory.
3. Close EVO, leave Steam open and start **ACE-VR-Pulse.exe** as a normal user. Select **Paramètres → English** to switch the interface. The separate legacy tools are in French.
4. Open **VR modules → Set up this PC**. Review the Windows prompt. Pulse bundles Visual C++ x64, OpenXR Toolkit 1.3.2, Le Dour 0.5.0 and Cheeky 0.7.0 for RTX. The installers register shared OpenXR layers. Cheeky's official components use a test certificate; the modified bridge is built separately. Setup does not replace NVIDIA DLLs. Managed DLSS stereo launches can temporarily switch the SR file as described above.
5. If asked to initialize VR, wait for the game menu and exit EVO. Choose **Adaptive balance → Launch EVO in VR**. Keep Pulse open until the game exits. After an interrupted launch, use **Restore session** before starting again.

## Choose a rendering mode

| Mode | When to use it |
| --- | --- |
| Adaptive balance | Start here for hardware-based settings and automatic learning. |
| Performance first | Leave more room for demanding scenes by reducing rendering load. |
| Clarity first | Favor sharper distant objects. |
| Hardcore | Prefer full-density DLAA where supported, otherwise Quality upscaling. The frame rate may fall below target. |
| Custom | Reuse the graphics and VR changes you applied in EVO. Learning applies temporary adjustments. |
| Quad view | Replay with DLAA, optional gaze tracking and Toolkit cropping. Native EVO quad views remain in Detailed settings. |
| Cheeky FG ×2 | Experimental interpolation, not twice the native frame rate. Repeated exceptions have occurred on EVO 0.10.2. |

**Per-profile 3D settings:** Advanced → 3D settings offers per-mode Volumetrics, Veil, Mirror view distance and Ground quality controls. Profile preserves the original value. Save applies your choices at the next managed launch. Use profile for all → Save clears this mode’s overrides. The protected game-settings mode remains read-only. No executable, game assets or collision settings are patched.

**Custom rendering mode:** apply a graphics or VR change in EVO, then exit normally. Pulse asks once for all changes that remain. **OK** saves and selects Custom immediately and for future launches. **Ignore**, Escape or closing the dialog keeps your previous Pulse profile and mode. No prompt appears for unchanged settings or automatic tuning. Protected game settings remain read-only.

### Frame rate and learning

Click the target gauge or go to **Settings → FPS target**. Auto keeps EVO's frame limits if the refresh rate is unknown. A manual selection is saved per headset and runtime. If the desired rate is not available, select a supported mode in your headset software and click Refresh. Pulse uses the current mode while a change is pending.

**Targeted learning:** choose Online Free Roam, Solo Free Roam or Track in Settings before launch. The first valid test sets the reference if you have not selected one. The five stereo modes learn separately by hardware, headset, target, modules and scenario. Native quad views and frame generation are excluded. Keep the same car, route, weather and traffic for each three-minute test; use a busy server for online Free Roam. Select the matching scenario when switching: Pulse cannot predict which server you will join. Measurements and adjustments are separate. A likely CPU limit affects scene detail and visibility settings, not density; a likely GPU limit in Adaptive balance can trigger a trial of global detail or shadows before reducing density or DLSS quality. Pulse distinguishes EVO thread pressure from OpenXR waits and can roll back a trial that brings no measurable benefit. Keep the same server and lighting where possible. Hover over the learning card for the last diagnosis and next change. The 0/2 counter tracks consecutive stable runs, not total sessions. Ambiguous results are held. When satisfied, use **Keep this test and turn learning off** to back up your profile and apply the last tested 3D/FPS settings once, not the next proposal. Simply switching learning off never writes game settings.

Monitoring counts OpenXR submissions, not physical display refreshes. Turning monitoring off stops new learning and leaves refresh rate control to the runtime. Turn off **Automatic learning** to keep your in-game graphics settings untouched.

## Headset menus and eye tracking

- **Ctrl + F2** opens OpenXR Toolkit in the headset.
- **F8** opens Cheeky when the EVO desktop window has focus. In **VR modules**, enable **Cheeky** and **VR menu and eye tracking**. Turn the latter off for a desktop-only menu.
- Cheeky and VR gaze work without DLSS 5 NR on compatible stereo presets, including Custom. Native quad views and frame generation are separate modes.
- Authorize and calibrate eye tracking in your headset software. Check **Stereo / Gaze → Eye Tracking Ready: Yes**. In protected mode, also enable gaze in EVO.

**Upgrading an older setup:** If Le Dour is installed but its EVO configuration is inactive, turn on the visor and review the repair prompt. Confirming backs up an existing configuration and clears Le Dour’s own crop to avoid double cropping. With Cheeky VR on in compatible Custom sessions, Pulse temporarily suspends native VRS without overwriting the saved setting.

**Custom + eye tracking:** with Cheeky VR, Pulse temporarily enables EVO’s gaze action for a Custom preset captured without gaze. It does not turn native VRS back on or replace the saved preference. In protected mode, your in-game settings are still read-only.

**Free Roam eye tracking:** Adaptive balance with Cheeky VR uses Full crop search and retains confirmed eye mapping until views or dimensions change. Check F8 → Diagnostics after joining: Eye tracking: Yes, Stereo alignment: OpenXR, Eye mapping: Active. If the scene changes without a change in view dimensions and alignment is wrong, use Stereo / Gaze → Recalibrate now. Valid vertical FOV edits in Toolkit no longer block recovery, including affected 4.3.4 sessions.

**DLSS 5 NR and profile memory:** In VR modules, turn on Cheeky, VR menu and eye tracking, then DLSS 5 NR. The optional switch is off on new installs. It requests a single foveated Cheeky pass before upscaling on stereo profiles, including Performance first, not in Quad-view or FG ×2. NVIDIA-signed NR runtime and active DLSS required. This is not the native EVO NR toggle. FPS may decrease. Pulse distinguishes requested from confirmed processing using this launch’s Cheeky log. It remembers the last valid rendering profile across restarts. Turning off learning temporarily uses the game profile without forgetting the selection.

**Vertical crop:** Stereo Top and Bottom controls are visible in stereo profiles, even with the visor off. Values are shared across stereo modes for each headset and runtime. In native quad views, FG ×2 or without Toolkit, Pulse saves changes but suspends cropping until a compatible stereo launch. Wake the headset and refresh if measurement is missing. Set both to 0% for no vertical crop; Reset returns to the original framing.

**OBS:** Pulse now keeps the installed and enabled OpenXR Mirror Capture layer in stereo VR launches. Restart EVO from this version, then use the existing OpenXR Mirror Capture source in OBS. This does not install plugins or change OBS scenes, recording or streaming settings. The mirror is not forced into quad views.

## Distribution and support

[Verification and privacy](PUBLICATION.md) · [Third-party notices](THIRD_PARTY_NOTICES.md) · [License notice](NOTICE.txt)

[Report an issue](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/issues/new) with your EVO version, headset, GPU and rendering mode. Remove personal identifiers and local paths from logs before posting.

Pulse 4.3 is distributed as a packaged Windows application. The [legacy 3.3.3 source](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/tree/v3.3.3) and [older release](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v3.3.3) remain available. Do not mix their files with Pulse 4.3.
