# ACE VR Pulse 4.3.2
**By iYORIII Dz** · Assetto Corsa EVO · Windows x64 · Français / English

[**Télécharger Pulse pour Windows x64**](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/download/v4.3.2/ACE-VR-Pulse-4.3.2-win-x64.zip) · [Release et signature](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v4.3.2) · [Vérifier le téléchargement](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/blob/main/PUBLICATION.md)

Pulse prépare une session OpenXR pour Assetto Corsa EVO. Par défaut, la **cible FPS** suit la fréquence active du casque. Le niveau de performance réel dépend de la scène et du matériel. L’application détecte le CPU, la mémoire, le GPU associé au casque et la résolution recommandée par œil. Elle ne remplace pas les DLL NVIDIA du jeu.

## Nouveau PC · installation complète

1. Installer **Assetto Corsa EVO** via Steam, le pilote du GPU et le logiciel OpenXR adapté au casque. Activer le runtime et allumer le casque. Windows 10/11 x64 avec Windows PowerShell 5.1 et .NET Framework 4.8. Build de référence : EVO **0.10.2**.
2. Télécharger le **ZIP Windows** ci-dessus, vérifier son empreinte et extraire **tout** le dossier hors du jeu. Utiliser un dossier neuf, sans écraser la version précédente. « Code → Download ZIP » n’est pas l’application.
3. Fermer EVO, laisser Steam ouvert et lancer **ACE-VR-Pulse.exe** normalement. Ouvrir **Modules VR → Préparer ce PC**. Confirmer l’installation et la demande Windows. Le programme utilise les composants fournis : Visual C++ x64, OpenXR Toolkit 1.3.2, Le Dour 0.5.0 et Cheeky 0.7.0 sur RTX. Pas de téléchargement de modules à faire. Les installateurs système enregistrent des couches OpenXR partagées. Les composants officiels Cheeky utilisent un certificat de test ; le pont adapté est compilé séparément ; une DLL d’un autre mod n’est pas remplacée.
4. Si Pulse propose **Initialiser EVO en VR**, attendre le menu, quitter EVO puis relancer depuis Pulse. Choisir **Équilibre**. Laisser Pulse ouvert pendant la session. Si une session est interrompue, fermer le jeu puis utiliser **Restaurer la session**.

| Menu | Raccourci par défaut | Où le trouver |
|---|---|---|
| OpenXR Toolkit | **Ctrl + F2** | Dans le casque, même sans calibration Pimax. La copie PrimaShock est chargée par Pulse sans remplacer la DLL système. |
| Cheeky | **F8** | Donner le focus à la fenêtre EVO sur le PC. Le panneau est également envoyé au casque en mode VR. |

### Cheeky dans le casque et suivi oculaire

Si la 4.3.1 était déjà configurée, il suffit de lancer **la nouvelle application** depuis le nouveau dossier, sans réinstaller les modules déjà prêts. Dans **Modules VR**, activer **Cheeky** et **Menu VR et suivi du regard**, puis démarrer **Équilibre**. Les modifications prennent effet au prochain lancement.

- Porter le casque et autoriser/calibrer le suivi oculaire dans son logiciel. Vérifier **F8 → Stereo / Gaze → Eye Tracking Ready: Yes** et **Latest alignment: OpenXR**. L’affichage dépend des capacités du casque, des autorisations et du runtime. Un menu visible ne prouve pas à lui seul que le regard est suivi.
- En Équilibre, EVO synchronise les actions oculaires et Cheeky traite le regard. Le VRS d’EVO reste désactivé pour éviter un double traitement. Le mode VR démarre sans simulation, génération d’images ni rendu neuronal. Avec l’apprentissage désactivé, Pulse ne change pas le fichier VR : activer le suivi oculaire dans les options VR d’EVO si nécessaire.
- Pulse signale la réception d’un premier échantillon valide et la soumission du menu. Ces événements ne garantissent pas la continuité du suivi. Le fichier d’état de Pulse ne contient pas de coordonnées du regard.
- Pour conserver F8 sur le bureau seul, désactiver **Menu VR et suivi du regard**. La couche Cheeky est alors absente, et « OpenXR layer not loaded » est attendu. Le mode FG ×2 reste indépendant et expérimental.
- Le pont VR adapté à EVO est privé à la session. Il ne remplace pas la DLL OpenXR installée dans Windows. Voir [les notices et les sources correspondantes](THIRD_PARTY_NOTICES.md).

**Vous ne voulez pas que Pulse change vos graphismes ?** Dans **Paramètres**, couper **Apprentissage automatique**. Les préréglages sont alors suspendus : Pulse lit le profil vidéo du jeu sans le réécrire. Le suivi des FPS reste indépendant.

## Cible FPS et fréquence du casque

Cliquer sur le compteur **Objectif** ou sur **Paramètres → Cible FPS**. Le choix est mémorisé par casque et par runtime, puis revérifié au lancement.

- **Auto** suit la fréquence active : par exemple, 80 Hz → 80 FPS, 90 Hz → 90 FPS (11,11 ms par image). Aucun passage forcé à 72 Hz. Si la fréquence est inconnue, Auto ne modifie pas les limites FPS du jeu.
- **Manuel** : si OpenXR propose le mode et que le suivi FPS est actif, Pulse peut le demander pour la session. Le runtime peut refuser. En l’absence de données de fréquence, sélectionner soi-même la cible correspondant au casque : c’est une limite dans EVO, pas un changement de la dalle.
- **[Pimax Dream Air](https://www.pimax.com/product/dream-air) : 72 et 90 Hz.** Si un seul mode est exposé, un choix différent est mémorisé et marqué « en attente ». Régler la fréquence dans Pimax Play puis cliquer sur **Actualiser**. En attendant, Pulse suit le mode actif. Sans suivi FPS, Pulse ne demande jamais de changement de fréquence.
- La densité initiale en stéréo, le graphique, le seuil des images longues et les critères de l’apprentissage tiennent compte de la cible. Une fréquence incohérente ou inconnue ne sert pas à l’apprentissage. Sans apprentissage, les limites du jeu sont également protégées.

## Modes de rendu

| Mode | Usage |
|---|---|
| Équilibre adaptatif | Réglages selon le matériel et adaptation de la densité entre les sessions éligibles. |
| Marge de fluidité | Densité réduite pour les scènes lourdes. |
| Netteté prioritaire | Qualité de mise à l’échelle et détails à distance. |
| Hardcore | DLAA à pleine densité lorsque le matériel le permet, sinon mise à l’échelle Qualité. La fluidité peut descendre sous la cible. |
| Quad-view natif | Utilise la prise en charge annoncée par EVO et le runtime, sans superposer DLSS ni cadrage Toolkit. |
| Cheeky FG ×2 | Expérimental, non recommandé par défaut. À 72 Hz, vise 36 images calculées et 36 interpolées. Des exceptions répétées ont été observées sur EVO 0.10.2. |

Le casque virtuel Le Dour utilise sa couche avec un cadrage Le Dour nul pour éviter un double recadrage. Sur un Dream Air de référence (5190 × 4168 par œil) sans calibration ni résolution forcée préexistante, la préparation permet un cadrage de session 31/75 à 90 %. Les autres casques utilisent la résolution détectée. Pulse ne copie pas la calibration ou les données oculaires d’un autre utilisateur.

Le suivi mesure les images soumises à OpenXR, pas les images physiques de la dalle. Le couper retire la couche Pulse, la demande de fréquence et la collecte ; le runtime gère alors la fréquence. Aucun ajustement à partir des menus, replays ou images générées. Les réglages, sauvegardes et mesures restent sur le PC dans `%LOCALAPPDATA%\ACE_VR_Kit`. Les rapports peuvent contenir des chemins locaux : ne pas les publier sans les relire.

## English · Quick start

Download the **Windows x64 ZIP** above, verify it and extract the entire folder outside the game directory. Start Steam, enable your headset’s OpenXR runtime, close EVO, then run **ACE-VR-Pulse.exe** as a normal user. Select **Paramètres → English**. With EVO closed, choose **VR modules → Set up this PC**, then approve the Windows prompt. The archive includes the module installers. Use **Launch EVO in VR** in Balanced. If asked, initialize VR once and exit the game at its menu first. **Ctrl + F2** opens Toolkit in the headset. **F8** opens Cheeky with the EVO desktop window focused. Under **VR modules**, enable **Cheeky** and **VR menu and eye tracking**. In Balanced, the session-local bridge also submits the menu to the headset. Check **Stereo / Gaze → Eye Tracking Ready: Yes**. Authorize and calibrate eye tracking in your headset software. If using in-game settings, enable gaze in EVO as well. Turn off the VR toggle for desktop-only F8. Keep Pulse open until the game exits. Use **Restore session** after an interrupted launch.

Turn **Automatic learning** off to keep your in-game graphics settings untouched. FPS monitoring is independent. Click the target gauge or **Settings → FPS target**. Auto follows the headset’s active rate, or keeps EVO’s FPS limits if the rate is unknown. A manual selection is saved per headset/runtime. On Dream Air, if only one mode is exposed, switch between 72 and 90 Hz in Pimax Play and click Refresh. Pulse uses the current mode while the change is pending. Actual performance varies. Hardcore favors clarity. Cheeky FG ×2 is experimental and does not double the native frame rate. The separate legacy tools are in French. The Windows build uses .NET Framework 4.8 and the Windows PowerShell 5.1 engine; the app is not Authenticode-signed. Verify the detached signature before use.

## Distribution et assistance

- [Intégrité, confidentialité et signature](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/blob/main/PUBLICATION.md) · [Composants tiers](THIRD_PARTY_NOTICES.md) · [Notice](NOTICE.txt)
- [Signaler un problème](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/issues/new) en précisant la version d’EVO, le casque, le GPU et le mode utilisé. Masquer les identifiants avant de joindre des extraits de journal.
- La version 4.3 est distribuée sous forme d’application empaquetée. Le code historique du [kit 3.3.3](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/tree/v3.3.3) et son [ancienne publication](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v3.3.3) restent disponibles. Ne pas mélanger les deux versions.

Projet indépendant, non affilié à KUNOS Simulazioni, 505 Games, NVIDIA ou Pimax.
