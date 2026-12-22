# Your first VR profile · Pulse 4.3.26

[Français](premier-lancement.md) · [Download for Windows x64](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/download/v4.3.26/ACE-VR-Pulse-4.3.26-win-x64.zip) · [Verify the ZIP](../PUBLICATION.md)

**Start with Adaptive balance. Test where you actually drive. Keep the settings you tested, not a suggestion you haven't tried.**

These screenshots use simulated hardware to illustrate the controls. Keep **Auto** and check the refresh rate reported by your headset. The example FPS, density and crop are not recommended settings.

## 1. Start Pulse

1. Install EVO in Steam. Start Steam and your headset software, select the correct OpenXR runtime and wake the headset. Close EVO.
2. Download the **Windows x64 ZIP**, not **Code → Download ZIP**. [Check the signature and checksum](../PUBLICATION.md). Extract the entire folder outside the game directory, into a new folder.
3. Run **ACE-VR-Pulse.exe** normally. Switch languages under **Paramètres → English**. Check the headset and GPU at the top. An empty **Last session** is normal.

![Home screen: detected headset and GPU, target, FPS monitoring and Launch EVO in VR](images/home-en.png)

## DLSS SR

Before launching EVO, open **Advanced → Detailed settings → Installation**. The detailed window is in French. Under **DLSS Super Resolution**, choose:

- **3.8.10** — the default for managed DLSS stereo sessions.
- **310.9.16** — alternate SR version.
- **Conserver la DLL présente dans le jeu** — leave the installed SR file untouched. Choose this for offline use without a cached DLL or if the game folder is not writable.

The choice is saved immediately. **← Retour à Pulse** takes you back. **VR modules** shows the installed file version and the target, not proof of the driver’s active model.

![Detailed settings with the SR selector and Return to Pulse at top right](images/dlss-sr.png)

If needed, Pulse downloads the selected version from the DLSS Swapper server, verifies the ZIP and DLL hashes and NVIDIA signature, and caches the file. The temporary swap is reversed when EVO closes. After an interrupted launch, use **Restore session**. Do not change the DLL through another tool during a session. Initialization, protected game settings, FSR, native quad views and FG ×2 do not use this swap.

If hardware appears but EVO has not reported DLSS or FSR, choose **Set up EVO in VR**, reach the VR menu and exit normally. Wake the headset and refresh if the resolution is unknown.

## 2. Prepare this PC once

Open **VR modules → Set up this PC**. Review the installation prompt. If the required components are already ready, skip installation. If prompted to initialize EVO in VR, launch once, wait for the main menu, exit normally and return to Pulse.

On a compatible RTX setup, enable **Cheeky** and **VR menu and eye tracking** if you use gaze tracking. Calibrate in the headset software. Leave **DLSS 5 NR** off for your first test. You do not need NR to use Cheeky.

![VR modules: setup button at the bottom, Cheeky on and NR off](images/modules-en.png)

### Framing in every mode

**Top** and **Bottom** are shared across stereo modes for this headset and runtime. They work with or without the visor. In native quad views, FG ×2 or with Toolkit off, you can still adjust them for the next compatible stereo launch. If they are disabled, wake the headset and click **Refresh**.

If Pulse offers to repair Le Dour, review the prompt before accepting. If **DLSS 5 NR** stays unavailable, check the message in **VR modules**. You need a compatible RTX setup, active DLSS, Cheeky VR and a signed NVIDIA NR runtime. Disable native frame generation and native NR in EVO. Pulse pauses conflicting native VRS only for the managed Custom session.

## 3. Choose a starting point

Under **Advanced**, choose **Adaptive balance**. Leave **3D settings** on **Profile**. Keep **FPS monitoring** on in the main window.

If you prefer smoother driving over detail, try **Performance first**. For sharper distant objects, try **Clarity first**. Each mode has a separate history. Stay with one mode throughout a test series.

![Advanced: Adaptive balance selected above the other rendering modes](images/profiles-en.png)

*4.3.26 display note: the Hardcore description still says “no learning”. The mode does learn, with smaller changes that prioritize quality.*

## 4. Set the target and drive

In **Settings**, leave **FPS target → Auto** and confirm the active Hz. Turn **Automatic learning** on. Choose **Online Free Roam**, **Solo Free Roam** or **Track** to match your test.

![Settings: Auto follows the headset, learning is on, Online Free Roam is selected](images/settings-en.png)

1. Select **Done → Launch EVO in VR**. Keep Pulse open. For online Free Roam, join a busy server rather than testing on an empty track.
2. Drive for **at least three minutes** after loading. Repeat the same route, car, weather and traffic conditions as closely as possible. Do not change graphics, crop, modules or refresh rate between runs.
3. Exit EVO normally. Wait for Pulse to restore the session and show the result. Changes apply **on the next launch**, not mid-drive.

## 5. Read the result and keep the right test

Hover over the learning card **ⓘ** in **Settings**. It shows the number of runs analyzed, stability, target, latest diagnosis and next change. **0/2 is not a session counter.**

| What you see | What to do |
| --- | --- |
| 0/2 with a proposed change | Run the same test again. If density says 77% → 75%, the completed run used 77%. Test 75% before keeping it. |
| Loading or traffic affected the test | Drive longer after spawning. The run can be analyzed without counting as stable. |
| 1/2 | Repeat with the same settings. |
| 2/2 | Two qualifying runs met the target. Check comfort and clarity before saving. |
| Paused | Read the reason. Check monitoring, headset Hz and mode. Quad views and frame generation are excluded. |

**With EVO closed**, check the **Last valid test** date and density. If satisfied, choose **Keep this test and turn learning off**, then confirm. Pulse backs up the EVO VR profile, writes the **last tested** graphics and FPS settings once and disables learning. Simply switching learning off does **not** save the test.

![Illustrative completion screen using a demo profile: 2/2 and the Keep this test button](images/final-en.png)

*Example only: the final screenshot uses a demo profile, not a performance benchmark.* Launch once more on your usual route to check the result. If your headset, target or driving conditions change, start a new series with learning on.

### If Pulse asks you to repeat a test

Use the same server, car, route, traffic and lighting. Pulse can detect some changes in server or initial weather, not actual sunlight. Adaptive balance can test global detail or shadows before lowering pixel density. An uncertain result may need another run. If a change does not help, Pulse can restore the previous settings on the next launch. Wait for the new result before saving.

### Save manual changes to Custom

After a managed launch, apply your graphics or VR edits in EVO and exit normally. Pulse asks once per edited session, even in Custom. **OK** creates or replaces Custom and selects it immediately. **Ignore**, Escape or closing the dialog leaves your Pulse profile and selection unchanged. This is separate from keeping a learning trial. Automatic adjustments do not trigger this prompt.

![End-of-session confirmation with Ignore and OK](images/custom-en.png)

## Quad view

1. Initialize EVO in VR and confirm that Pulse detects your headset. This mode requires DLSS on an RTX GPU. Leave learning enabled to access the presets; Quad view itself does not use adaptive tuning.
2. Choose **Advanced → Quad view → Settings and launch**. Start with **Profile F**: Replay, DLAA, 75% EVO density, high reflections and screen-space shadows off. Cheeky and Le Dour are suspended.
3. Adjust the focus area and vertical crop. Choose **Save** or **Launch EVO in VR**. Ctrl + F2 opens Toolkit; Ctrl + Alt + arrow keys opens the Replay menu.
4. Apply graphics changes in EVO and quit normally. **OK** saves compatible changes and selects **Quad view → Custom**. **Ignore** leaves your Pulse profiles unchanged. Keep DLAA and Single Pass Stereo on, and MSAA, native foveation and frame generation off.

![Quad view settings](images/quad-en.png)

## Optional beta diagnostics

1. **Before driving**, open **Settings → Beta log collection** and turn it on. It is off by default and independent of learning. Keep **FPS monitoring** on if you want to include performance statistics.
2. Reproduce the problem, exit EVO and return to **Settings**. Select **Export logs** and choose where to save the **.log** file. The button stays disabled until a session is recorded.
3. Review the file in a text editor. Send it yourself through your preferred channel with a short description of the issue. Pulse never uploads it. Turn collection off to stop recording new sessions; existing records remain exportable.

The file contains up to five recorded sessions with UTC times, hardware, VR settings, issue codes, and FPS summaries when available. It excludes raw game logs and eye coordinates. An unfinished session does not prove a system crash.

![Beta log collection enabled with two demo sessions ready to export](images/beta-en.png)

### Future updates

Close EVO and restore any pending session. Click **Refresh**. If **Update now** appears at the bottom, select it. Pulse checks the signed download and restarts. If GitHub cannot be reached, check the [release page](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/latest) manually.

## Installation recovery

**Missing drive or greyed-out controls:** close EVO and the detailed settings window. Select **Refresh**. Pulse skips offline Steam libraries. If the game itself is on the missing drive, reconnect it. Otherwise choose **Locate EVO** and select the installed **AssettoCorsaEVO.exe**. Pulse remembers the folder without editing Steam.

**Conflict with version.dll:**

1. Select **Review conflict** on the main screen. Review the game path, reported product, verified signer if available and SHA-256. A filename alone cannot identify a mod. The screenshot uses a sample file.
2. **Cancel** if you need the other mod or are unsure. Never remove a Windows system DLL.
3. If you agree to disable the loader, select **Back up and quarantine**. Pulse verifies a copy of the game folder’s version.dll before removing the original. It does not move other files.
4. Accept **Set up this PC** if offered. Otherwise use **VR modules → Set up this PC** if Cheeky is missing. Refresh and launch EVO in VR.

![Review a sample loader before choosing Cancel or Back up and quarantine](images/repair-en.png)

To undo this, close EVO and open **Advanced → Detailed settings → Désinstallation → Quarantaine**. Select the corresponding Pulse entry and click **Restaurer**. Restoring the loader may bring the conflict back. A changed backup or an existing file at the destination prevents restoration.

### If something goes wrong

- **Hz unknown:** start the headset software, wake the headset, return to Pulse and select **Refresh**. If necessary, choose a supported refresh rate in your headset software.
- **No Cheeky menu:** focus EVO on the desktop and press **F8**. Check **Stereo / Gaze → Eye Tracking Ready**. **Ctrl + F2** opens Toolkit.
- **Interrupted session:** close EVO and use **Restore session** before relaunching. If Pulse says a test expired, repeat it instead of overwriting newer settings.
- **Security alert:** stop, keep protection enabled and [check the package](../PUBLICATION.md). Do not add an exclusion.
