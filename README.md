# ACE VR Pulse 4.3.10
**By iYORIII Dz** · Assetto Corsa EVO · Windows x64 · Français / English

[**Télécharger Pulse pour Windows x64**](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/download/v4.3.10/ACE-VR-Pulse-4.3.10-win-x64.zip) · [Release et signature](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v4.3.10) · [Vérifier le téléchargement](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/blob/v4.3.10/PUBLICATION.md)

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

Si une version 4.3.1 à 4.3.8 était déjà configurée, il suffit de lancer **la nouvelle application** depuis le nouveau dossier, sans réinstaller les modules déjà prêts. Dans **Modules VR**, activer **Cheeky** et **Menu VR et suivi du regard**, puis démarrer **Équilibre**. Les modifications prennent effet au prochain lancement.

- Porter le casque et autoriser/calibrer le suivi oculaire dans son logiciel. Vérifier **F8 → Stereo / Gaze → Eye Tracking Ready: Yes** et **Latest alignment: OpenXR**. L’affichage dépend des capacités du casque, des autorisations et du runtime. Un menu visible ne prouve pas à lui seul que le regard est suivi.
- En Équilibre, EVO synchronise les actions oculaires et Cheeky traite le regard. Le VRS d’EVO reste désactivé pour éviter un double traitement. Le mode VR démarre sans simulation ni génération d’images. Le NR est optionnel. Avec l’apprentissage désactivé, Pulse ne change pas le fichier VR : activer le suivi oculaire dans les options VR d’EVO si nécessaire.
- **Correctif 4.3.8** : certains profils Personnalisé créés sans Cheeky gardaient la transmission du regard coupée, même après activation du NR. Dans une session gérée avec Cheeky VR, Pulse réactive temporairement cette transmission sans réactiver le VRS natif. Cette activation temporaire ne remplace pas la préférence de regard enregistrée lorsque vous modifiez un autre réglage graphique. Si l’apprentissage est désactivé, le mode Réglages du jeu reste en lecture seule : vérifiez le suivi oculaire dans EVO.
- **Depuis la 4.3.5** : en Équilibre avec Cheeky VR, Pulse utilise **Full crop search** et **Only on view or dimension changes**. Cheeky recherche la correspondance des deux images et conserve la calibration confirmée tant que les vues ne changent pas. Les préférences précédentes sont restaurées à la sortie.
- Après avoir rejoint le Free Roam, ouvrez **F8 → Diagnostics**. Vérifiez **Eye tracking: Yes**, **Stereo alignment: OpenXR** et **Eye mapping: Active**. Un signal de regard valide ne suffit pas si l’association des images est bloquée. Si le cadrage change en jeu sans que les dimensions changent et que l’alignement est incorrect, utilisez **Stereo / Gaze → Recalibrate now**.
- Si une session 4.3.4 est restée en attente à cause d’une modification valide de **fov_up** ou **fov_down** dans Toolkit, fermez EVO et utilisez **Restaurer la session** depuis la 4.3.5. Les valeurs modifiées sont préservées dans Toolkit ; les curseurs Pulse restent indépendants. Les autres conflits restent signalés.
- Pulse signale la réception d’un premier échantillon valide et la soumission du menu. Ces événements ne garantissent pas la continuité du suivi. Le fichier d’état de Pulse ne contient pas de coordonnées du regard.
- Pour conserver F8 sur le bureau seul, désactiver **Menu VR et suivi du regard**. La couche Cheeky est alors absente, et « OpenXR layer not loaded » est attendu. Le mode FG ×2 reste indépendant et expérimental.
- Le pont VR adapté à EVO est privé à la session. Il ne remplace pas la DLL OpenXR installée dans Windows. Voir [les notices et les sources correspondantes](THIRD_PARTY_NOTICES.md).

**Vous ne voulez pas que Pulse change vos graphismes ?** Dans **Paramètres**, couper **Apprentissage automatique**. Les préréglages sont alors suspendus : Pulse lit le profil vidéo du jeu sans le réécrire. Le suivi des FPS reste indépendant.

## Mode Personnalisé : partir d’un préréglage puis l’ajuster dans EVO

1. Dans **Avancé**, choisissez par exemple **Marge de fluidité**, puis lancez EVO depuis Pulse.
2. Dans les options vidéo d’EVO, modifiez un réglage graphique ou VR et cliquez sur **Appliquer**. Pulse compare les valeurs sauvegardées avec celles envoyées au jeu. Un simple passage dans le menu, une annulation ou des valeurs inchangées ne créent pas de profil.
3. **Personnalisé** conserve les réglages du profil de départ avec vos modifications : si vous changez uniquement les ombres, la densité et le DLSS restent ceux du lancement. Pulse vérifie aussi le résultat à la fermeture du jeu et sélectionne automatiquement ce mode pour les prochains lancements, même après redémarrage du PC.
4. Refaites **Appliquer** pour actualiser ce même profil. Pour le quitter, choisissez un autre mode dans **Avancé**. Le dernier profil Personnalisé reste disponible ; une nouvelle modification validée dans un autre préréglage le remplace.

Il existe un seul profil Personnalisé local par utilisateur Windows. Il devient sélectionnable après une modification réelle détectée. Pulse conserve les paramètres graphiques et VR reconnus, pas les identifiants d’écran ni les capacités matérielles. Une limite FPS modifiée dans EVO reste prioritaire ; sinon, la cible de Pulse continue de s’appliquer. Les modules compatibles sont réévalués au lancement. Les réglages F8 et Toolkit sont indépendants du profil vidéo EVO.

Le suivi FPS n’est pas obligatoire. L’apprentissage ne modifie pas le profil Personnalisé. Si vous coupez complètement l’apprentissage dans Paramètres, **Réglages du jeu** reste prioritaire : Pulse ne réécrit pas le profil VR et conserve votre dernier mode pour la réactivation.

## OBS · OpenXR Mirror Capture

Pour les profils VR stéréo, Pulse conserve automatiquement la couche OpenXR Mirror d’OBS si elle est installée et activée dans Windows. Elle est chargée en un seul exemplaire avant Toolkit, Le Dour et Cheeky. Lancer OBS avant EVO n’est pas obligatoire. Après une mise à jour de Pulse, **relancez EVO depuis la nouvelle version** : la liste des couches est fixée à la création de la session OpenXR.

Utilisez la source **OpenXR Mirror Capture** dans OBS. Pulse ne fournit pas le [plugin OBS Mirror](https://github.com/Jabbah/OpenXR-Layer-OBSMirror), ne modifie pas les scènes et ne démarre ni diffusion ni enregistrement. La configuration Windows, les désactivations explicites et le mode Quad-view restent respectés. La compatibilité de la capture a été vérifiée en stéréo, pas en Quad-view.

## Réglages 3D par profil · 4.3.10

Dans **Avancé → Réglages 3D**, choisissez les effets volumétriques, le voile lumineux (Veil), la distance des rétroviseurs et la qualité du sol. Le panneau affiche les valeurs prévues au lancement, pas une mesure de FPS. Les choix sont conservés séparément pour chaque mode.

- **Profil** garde la valeur du mode ou du jeu. Tous les choix sont sur Profil par défaut.
- **Enregistrer** conserve vos choix pour le prochain lancement géré. Les valeurs explicites passent après le calcul du profil et de l’apprentissage. **Tout sur Profil**, puis **Enregistrer**, supprime les quatre dérogations du mode sélectionné.
- Si vous appliquez de nouveaux réglages dans EVO, le nouveau profil Personnalisé reprend les valeurs effectives. Il ne réapplique pas les anciennes dérogations du précédent profil Personnalisé.
- Le mode **Réglages du jeu** reste en lecture seule. Pas de modification du programme ou des archives d’EVO. Aucune installation d’ACEVO Community Patches et aucun changement des collisions.

## DLSS 5 NR depuis Pulse

Dans **Modules VR**, activez **Cheeky**, **Menu VR et suivi du regard**, puis **DLSS 5 NR · Neural Rendering**. Lancez EVO depuis Pulse. Le choix reste enregistré. Il est désactivé par défaut sur un nouveau PC.

- Fonctionne en **Équilibre**, **Marge de fluidité**, **Netteté prioritaire** et **Hardcore**. NR est suspendu en Quad-view et en FG ×2. En dehors d’Équilibre, Pulse ne charge Cheeky dans ces profils stéréo que lorsque le NR est demandé et disponible.
- Pulse utilise le NR expérimental de Cheeky en une passe fovéale avant le DLSS SR, et non le NR natif d’EVO. Le style, l’intensité et l’échelle de travail existants sont conservés. Une carte RTX, le DLSS et un module NR signé par NVIDIA sont nécessaires. Pulse ne fournit ni ne remplace les DLL NVIDIA. Le NR peut réduire les FPS.
- **NR demandé** signifie que Pulse a configuré la session. **NR confirmé** signifie que le journal de Cheeky signale au moins une évaluation Direct3D 12 pour ce lancement. Cela ne garantit pas la cadence ni un suivi oculaire continu. Si le signal manque, vérifiez **F8 → Diagnostics**. L’apprentissage en Équilibre est séparé avec et sans NR.
- **Réglages du jeu** : Pulse n’écrit pas le profil vidéo. Activez le DLSS et laissez le NR natif et la génération d’images désactivés dans EVO pour éviter les conflits.

## Profil mémorisé

Pulse retrouve le dernier profil valide choisi dans **Avancé**, même après redémarrage du PC. Couper l’apprentissage passe temporairement en **Réglages du jeu** sans effacer ce choix. Le mode **Marge de fluidité** peut afficher **DLSS Équilibré** sur la ligne Rendu : il s’agit du préréglage de mise à l’échelle et non du profil Pulse.

## Cible FPS et fréquence du casque

Cliquer sur le compteur **Objectif** ou sur **Paramètres → Cible FPS**. Le choix est mémorisé par casque et par runtime, puis revérifié au lancement.

- **Auto** suit la fréquence active : par exemple, 80 Hz → 80 FPS, 90 Hz → 90 FPS (11,11 ms par image). Aucun passage forcé à 72 Hz. Si la fréquence est inconnue, Auto ne modifie pas les limites FPS du jeu.
- **Manuel** : si OpenXR propose le mode et que le suivi FPS est actif, Pulse peut le demander pour la session. Le runtime peut refuser. En l’absence de données de fréquence, sélectionner soi-même la cible correspondant au casque : c’est une limite dans EVO, pas un changement de la dalle.
- **[Pimax Dream Air](https://www.pimax.com/product/dream-air) : 72 et 90 Hz.** Si un seul mode est exposé, un choix différent est mémorisé et marqué « en attente ». Régler la fréquence dans Pimax Play puis cliquer sur **Actualiser**. En attendant, Pulse suit le mode actif. Sans suivi FPS, Pulse ne demande jamais de changement de fréquence.
- La densité initiale en stéréo, le graphique, le seuil des images longues et les critères de l’apprentissage tiennent compte de la cible. Une fréquence incohérente ou inconnue ne sert pas à l’apprentissage. Sans apprentissage, les limites du jeu sont également protégées.

## Recadrage vertical avec ou sans visière

Dans **Équilibre → Réglages de la session**, les curseurs **Haut** et **Bas** restent accessibles sous **Casque virtuel Le Dour** lorsque OpenXR Toolkit est disponible et que le casque est mesuré. Les deux valeurs sont indépendantes de la visière. Elles représentent la part retirée de chaque côté de l’horizon, de 0 à 90 %. Pour conserver plus de ciel, réduisez **Haut**. Pour voir davantage du tableau de bord, réduisez **Bas**.

- Les deux valeurs à **0 %** enlèvent le recadrage vertical. **Réinitialiser** reprend le cadrage d’origine, qui n’est pas nécessairement nul. Exemple : sur le Dream Air de référence, les angles Toolkit conservés de 31 % en haut et 75 % en bas correspondent à 69 % et 25 % retirés.
- Le choix est mémorisé par casque et runtime et s’applique au prochain lancement. Pulse actualise la résolution par œil, et, si l’apprentissage est actif, recalcule la densité de départ. Un cadrage personnalisé dispose d’un apprentissage distinct. Basculer la visière seule ne change pas le cadrage.
- OpenXR Toolkit applique la coupe pour la session. Pulse restaure les valeurs Toolkit à la sortie et ne modifie pas le fichier partagé de Le Dour. Les préréglages avancés, le mode Quad et FG ×2 ne reprennent pas ces deux curseurs.

## Apprentissage ciblé : choisir un essai représentatif

Dans **Paramètres → Apprentissage automatique**, sélectionnez **Free Roam en ligne**, **Free Roam solo** ou **Circuit** avant le lancement. Sinon, le premier essai valide fixe la référence. L’apprentissage fonctionne en **Équilibre** avec le suivi FPS, y compris avec le menu Cheeky sur le bureau ou dans le casque. Le mode FG ×2 n’est pas utilisé.

1. Pour le Free Roam, choisissez un serveur chargé. Répétez au moins trois minutes au volant dans des conditions comparables : même voiture, parcours, météo, trafic et cible FPS. Évitez les pauses prolongées : le HUD peut aussi être affiché à l’arrêt. Un circuit vide ne permet pas de prédire les FPS sur un serveur chargé.
2. Quittez le jeu. Pulse présente le bilan ; survolez le diagnostic pour les mesures. Au prochain lancement, un seul palier peut changer. En cas de limite CPU probable, Pulse cible les détails du décor et des voitures, puis la distance de vue et les rétroviseurs, sans baisser la densité. En cas de limite GPU probable, il réduit les reflets et effets volumétriques, puis les ombres et la résolution des rétroviseurs, avant la densité si nécessaire. Les paliers déjà au minimum sont sautés. Une marge stable permet de remonter progressivement la qualité.
3. Répétez le même test jusqu’à satisfaction. **Garder l’essai et désactiver l’apprentissage** sauvegarde le profil VR puis enregistre une fois dans EVO les réglages 3D et FPS du dernier essai validé pour ce scénario, et non le prochain ajustement. Confirmation requise. L’ancien profil reste sous `%LOCALAPPDATA%\ACE_VR_Kit\pulse\saved-profiles`. Si vous avez modifié le profil entre-temps, la sauvegarde est refusée : refaites un test. **L’interrupteur seul n’écrit rien dans le jeu.**

Les apprentissages sont séparés par scénario, configuration matérielle, cible FPS et variante de Cheeky. **Si vous changez de scénario, sélectionnez-le avant de lancer EVO** : Pulse ne peut pas savoir à l’avance quel serveur vous allez rejoindre. Une session hors scénario ou mélangeant plusieurs catégories ne remplace pas l’essai de référence. La voiture, la météo et la densité du trafic restent à contrôler par le joueur.

Le diagnostic est une estimation, pas une mesure directe du temps GPU. Le lanceur échantillonne les compteurs Windows environ une fois par seconde, en dehors du rendu. Il recoupe les baisses répétées avec le thread EVO le plus chargé, le temps CPU du thread de rendu, l’attente OpenXR et l’utilisation du moteur GPU par EVO et au total. Il ne suffit pas d’un thread à 100 % ni d’une baisse isolée. Aucun réglage à la volée. Au moins 40 secondes hors chargements sont nécessaires ; une hausse de qualité exige au moins 180 secondes avec marge. Les données ambiguës, les mesures manquantes, les changements de fréquence, les replays et les modifications de réglages détectées ne provoquent pas de baisse automatique.

## Modes de rendu

| Mode | Usage |
|---|---|
| Équilibre adaptatif | Réglages selon le matériel, puis ajustements CPU ou GPU entre les essais éligibles. |
| Personnalisé | Derniers réglages appliqués dans EVO à partir d’un préréglage, sans réajustement automatique. |
| Marge de fluidité | Densité réduite pour les scènes lourdes. |
| Netteté prioritaire | Qualité de mise à l’échelle et détails à distance. |
| Hardcore | DLAA à pleine densité lorsque le matériel le permet, sinon mise à l’échelle Qualité. La fluidité peut descendre sous la cible. |
| Quad-view natif | Utilise la prise en charge annoncée par EVO et le runtime, sans superposer DLSS ni cadrage Toolkit. |
| Cheeky FG ×2 | Expérimental, non recommandé par défaut. À 72 Hz, vise 36 images calculées et 36 interpolées. Des exceptions répétées ont été observées sur EVO 0.10.2. |

Le casque virtuel Le Dour utilise sa couche avec un cadrage Le Dour nul pour éviter un double recadrage. Sur un Dream Air de référence (5190 × 4168 par œil) sans calibration ni résolution forcée préexistante, la préparation permet un cadrage de session 31/75 à 90 %. Les autres casques utilisent la résolution détectée. Pulse ne copie pas la calibration ou les données oculaires d’un autre utilisateur.

Le suivi mesure les images soumises à OpenXR, pas les images physiques de la dalle. Le couper retire la couche Pulse, la demande de fréquence et la collecte ; le runtime gère alors la fréquence. Aucun ajustement à partir des menus, replays ou images générées. Les réglages, sauvegardes et mesures restent sur le PC dans `%LOCALAPPDATA%\ACE_VR_Kit`. Les rapports peuvent contenir des chemins locaux : ne pas les publier sans les relire.

## English · Quick start

**OBS:** Pulse now keeps the installed and enabled OpenXR Mirror Capture layer in stereo VR launches. Restart EVO from this version, then use the existing OpenXR Mirror Capture source in OBS. This does not install plugins or change OBS scenes, recording or streaming settings. The mirror is not forced into quad views.

**Per-profile 3D settings:** Advanced → 3D settings offers per-mode Volumetrics, Veil, Mirror view distance and Ground quality controls. Profile preserves the original value. Save applies your choices at the next managed launch. Use profile for all → Save clears this mode’s overrides. The protected game-settings mode remains read-only. No executable, game assets or collision settings are patched.

**Custom + eye tracking:** with Cheeky VR, Pulse temporarily enables EVO’s gaze action for a Custom preset captured without gaze. It does not turn native VRS back on or replace the saved preference. In protected mode, your in-game settings are still read-only.

**Custom rendering mode:** start a preset and apply a graphics or VR change in EVO. Pulse saves one local Custom profile with the original preset’s values plus your edits. It automatically selects Custom on subsequent launches, even after restarting the PC. A later applied change updates that profile. Picking another preset manually keeps Custom available. Opening or canceling settings does not create a profile. FPS monitoring is optional. Learning never retunes Custom. With learning switched off, Pulse continues to leave the EVO profile untouched.

**DLSS 5 NR and profile memory:** In VR modules, turn on Cheeky, VR menu and eye tracking, then DLSS 5 NR. The optional switch is off on new installs. It requests a single foveated Cheeky pass before upscaling on stereo profiles, including Speed, not in Quad-view or FG ×2. NVIDIA-signed NR runtime and active DLSS required. This is not the native EVO NR toggle. FPS may decrease. Pulse distinguishes requested from confirmed processing using this launch’s Cheeky log. It remembers the last valid rendering profile across restarts. Turning off learning temporarily uses the game profile without forgetting the selection.

**Free Roam eye tracking:** Balanced with Cheeky VR uses Full crop search and retains confirmed eye mapping until views or dimensions change. Check F8 → Diagnostics after joining: Eye tracking: Yes, Stereo alignment: OpenXR, Eye mapping: Active. If the scene changes without a change in view dimensions and alignment is wrong, use Stereo / Gaze → Recalibrate now. Valid vertical FOV edits in Toolkit no longer block recovery, including affected 4.3.4 sessions.

**Vertical crop:** in Balanced, the Top and Bottom sliders under the Le Dour helmet switch remain available with the visor on or off. Each percentage is the amount removed above or below the horizon. Set both to 0% for an uncropped vertical view; Reset restores the original framing. The choice is saved per headset/runtime. Toolkit applies it on the next launch; shared Le Dour settings stay unchanged.

**Targeted learning:** choose Online Free Roam, Solo Free Roam or Track in Settings before launch. The first valid test sets the reference if you have not selected one. Balanced now learns with Cheeky (VR and desktop menus, not FG ×2). Keep the same car, route, weather and traffic for each three-minute test; use a busy server for online Free Roam. Select the matching scenario when switching: Pulse cannot predict which server you will join. Measurements and adjustments are separate. A likely CPU limit affects scene detail and visibility settings, not density; a likely GPU limit reduces reflections and shadows before resolution. Ambiguous results are held. When satisfied, use **Keep this test and turn learning off** to back up your profile and apply the last tested 3D/FPS settings once, not the next proposal. Simply switching learning off never writes game settings.

Download the **Windows x64 ZIP** above, verify it and extract the entire folder outside the game directory. Start Steam, enable your headset’s OpenXR runtime, close EVO, then run **ACE-VR-Pulse.exe** as a normal user. Select **Paramètres → English**. With EVO closed, choose **VR modules → Set up this PC**, then approve the Windows prompt. The archive includes the module installers. Use **Launch EVO in VR** in Balanced. If asked, initialize VR once and exit the game at its menu first. **Ctrl + F2** opens Toolkit in the headset. **F8** opens Cheeky with the EVO desktop window focused. Under **VR modules**, enable **Cheeky** and **VR menu and eye tracking**. In Balanced, the session-local bridge also submits the menu to the headset. Check **Stereo / Gaze → Eye Tracking Ready: Yes**. Authorize and calibrate eye tracking in your headset software. If using in-game settings, enable gaze in EVO as well. Turn off the VR toggle for desktop-only F8. Keep Pulse open until the game exits. Use **Restore session** after an interrupted launch.

Turn **Automatic learning** off to keep your in-game graphics settings untouched. FPS monitoring is independent. Click the target gauge or **Settings → FPS target**. Auto follows the headset’s active rate, or keeps EVO’s FPS limits if the rate is unknown. A manual selection is saved per headset/runtime. On Dream Air, if only one mode is exposed, switch between 72 and 90 Hz in Pimax Play and click Refresh. Pulse uses the current mode while the change is pending. Actual performance varies. Hardcore favors clarity. Cheeky FG ×2 is experimental and does not double the native frame rate. The separate legacy tools are in French. The Windows build uses .NET Framework 4.8 and the Windows PowerShell 5.1 engine; the app is not Authenticode-signed. Verify the detached signature before use.

## Distribution et assistance

- [Intégrité, confidentialité et signature](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/blob/main/PUBLICATION.md) · [Composants tiers](THIRD_PARTY_NOTICES.md) · [Notice](NOTICE.txt)
- [Signaler un problème](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/issues/new) en précisant la version d’EVO, le casque, le GPU et le mode utilisé. Masquer les identifiants avant de joindre des extraits de journal.
- La version 4.3 est distribuée sous forme d’application empaquetée. Le code historique du [kit 3.3.3](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/tree/v3.3.3) et son [ancienne publication](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v3.3.3) restent disponibles. Ne pas mélanger les deux versions.

Projet indépendant, non affilié à KUNOS Simulazioni, 505 Games, NVIDIA ou Pimax.
