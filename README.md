# ACE VR Pulse 4.3.0
**By iYORIII Dz** · Assetto Corsa EVO · Windows x64 · Français / English

[**Télécharger Pulse pour Windows x64**](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/download/v4.3.0/ACE-VR-Pulse-4.3.0-win-x64.zip) · [Release et signature](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v4.3.0) · [Vérifier le téléchargement](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/blob/main/PUBLICATION.md)

Pulse prépare une session OpenXR pour Assetto Corsa EVO. Le profil Équilibre vise **72 FPS** sur un casque à 72 Hz ; ce n’est pas une garantie. L’application détecte le CPU, la mémoire, le GPU associé au casque et la résolution recommandée par œil. Elle ne remplace pas les DLL NVIDIA du jeu.

## Démarrage

1. Installer EVO via Steam et activer le runtime OpenXR du casque. Utiliser Windows 10/11 x64 avec Windows PowerShell 5.1 et .NET Framework 4.8. Build de référence : EVO **0.10.2**. Aucune installation d’un mod graphique n’est requise pour le mode standard.
2. Télécharger le **ZIP Windows** ci-dessus, vérifier son empreinte et extraire **tout** le dossier dans un emplacement local. Ne pas le copier dans le dossier du jeu. Le bouton GitHub « Code → Download ZIP » n’est pas l’application.
3. Fermer EVO, laisser Steam ouvert et lancer **ACE-VR-Pulse.exe** normalement, sans élévation. Au premier démarrage, si le profil VR manque, laisser EVO le créer puis quitter le jeu.
4. Vérifier la détection et cliquer sur **Lancer EVO en VR**. Laisser Pulse ouvert pendant la session. À la sortie, le gestionnaire restaure les modules et les valeurs temporaires. En cas d’interruption, fermer le jeu puis utiliser **Restaurer la session**.

**Vous ne voulez pas que Pulse change vos graphismes ?** Dans **Paramètres**, couper **Apprentissage automatique**. Les préréglages sont alors suspendus : Pulse lit le profil vidéo du jeu sans le réécrire. Le suivi des FPS reste indépendant.

## Modes de rendu

| Mode | Usage |
|---|---|
| Équilibre adaptatif | Réglages selon le matériel et adaptation de la densité entre les sessions éligibles. |
| Marge de fluidité | Densité réduite pour les scènes lourdes. |
| Netteté prioritaire | Qualité de mise à l’échelle et détails à distance. |
| Hardcore | DLAA à pleine densité lorsque le matériel le permet, sinon mise à l’échelle Qualité. La fluidité peut descendre sous 72 FPS. |
| Quad-view natif | Utilise la prise en charge annoncée par EVO et le runtime, sans superposer DLSS ni cadrage Toolkit. |
| Cheeky FG ×2 | Expérimental, non recommandé par défaut. À 72 Hz, vise 36 images calculées et 36 interpolées. Des exceptions répétées ont été observées sur EVO 0.10.2. |

Le casque virtuel Le Dour nécessite sa couche et un cadrage Toolkit compatible déjà configurés. Le désactiver dans Équilibre laisse le cadrage inchangé. Le mode normal suspend Cheeky et les superpositions non retenues uniquement pour le lancement géré. Les paramètres du casque et des logiciels tiers continuent à compter.

Le suivi mesure les images soumises à OpenXR, pas les images physiques de la dalle. Le couper retire la couche Pulse, la demande de fréquence et la collecte ; le runtime gère alors la fréquence. Aucun ajustement à partir des menus, replays ou images générées. Les réglages, sauvegardes et mesures restent sur le PC dans `%LOCALAPPDATA%\ACE_VR_Kit`. Les rapports peuvent contenir des chemins locaux : ne pas les publier sans les relire.

## English · Quick start

Download the **Windows x64 ZIP** above, verify it and extract the entire folder outside the game directory. Start Steam, enable your headset’s OpenXR runtime, close EVO, then run **ACE-VR-Pulse.exe** as a normal user. Select **Paramètres → English**, then **Launch EVO in VR**. Keep Pulse open until the game exits. Use **Restore session** after an interrupted launch.

Turn **Automatic learning** off to keep your in-game graphics settings untouched. FPS monitoring is independent. The adaptive profile targets 72 FPS; actual performance varies. Hardcore favors clarity. Cheeky FG ×2 is experimental and does not provide 72 native frames per second. The separate legacy tools are in French. The Windows build uses .NET Framework 4.8 and the Windows PowerShell 5.1 engine; the app is not Authenticode-signed. Verify the detached signature before use.

## Distribution et assistance

- [Intégrité, confidentialité et signature](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/blob/main/PUBLICATION.md) · [Composants tiers](THIRD_PARTY_NOTICES.md) · [Notice](NOTICE.txt)
- [Signaler un problème](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/issues/new) en précisant la version d’EVO, le casque, le GPU et le mode utilisé. Masquer les identifiants avant de joindre des extraits de journal.
- La version 4.3 est distribuée sous forme d’application empaquetée. Le code historique du [kit 3.3.3](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/tree/v3.3.3) et son [ancienne publication](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v3.3.3) restent disponibles. Ne pas mélanger les deux versions.

Projet indépendant, non affilié à KUNOS Simulazioni, 505 Games, NVIDIA ou Pimax.
