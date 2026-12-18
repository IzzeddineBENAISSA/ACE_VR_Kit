> **Archive 3.3.3 / Legacy** ? Pour la version actuelle, voir [ACE VR Pulse](../../README.md). Le mod?le de calibration historique a ?t? nettoy? dans cette copie ; la version originale reste accessible par son tag.

# ACE VR Kit 3.3.3 — configuration VR d'Assetto Corsa EVO

## Télécharger la version complète

Version **3.3.3**, moteur du **2 novembre 2026**. Publication nettoyée des données locales.

**Pour utiliser le kit : [télécharger l’archive complète dans Releases](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/latest)**, extraire le dossier puis ouvrir `ACE_VR_Kit.bat`.

Le bouton GitHub **Code > Download ZIP** fournit uniquement les sources et les modèles de configuration ; il ne contient pas les DLL et installateurs requis. Ces composants sont dans l’archive de la Release, avec leurs empreintes SHA-256.

Les sauvegardes de registre de la machine de développement, profils personnels et journaux ne sont pas distribués. Les réglages RTX et casque inclus sont des **exemples de référence** à adapter au matériel cible.

Voir [le contrôle de confidentialité](PUBLICATION.md). Les licences et notices des composants tiers restent applicables, notamment [QuadView](8_QuadView/README.md). Aucune licence globale supplémentaire n’est attribuée aux composants tiers.

---

Correctif 3.3.3 : les valeurs Cheeky modifiées dans F8 pendant une session sont conservées à sa fermeture, sans bloquer la restauration (notamment NR ON → OFF). Les valeurs temporaires non modifiées sont restaurées. Le journal original et une copie du fichier modifié sont archivés sous `%LOCALAPPDATA%\ACE_VR_Kit\quadview\restored-sessions\`. Une clé manquante ou dupliquée reste bloquante. Le profil sélectionné dans le kit est réappliqué au lancement suivant ; il n'est pas remplacé par les changements F8.

Correctif 3.3.2 : l'interface et ACE démarrent avec les droits utilisateur habituels. **Ne pas lancer le kit en administrateur pour jouer en VR** : le chargeur OpenXR ignore certains chemins de couches dans un processus élevé ([code officiel Khronos](https://github.com/KhronosGroup/OpenXR-SDK-Source/blob/main/src/common/platform_utils.hpp)). L'installation demande ses droits séparément et l'interface attend sa fin. Le lanceur conserve `-vr`, refuse un démarrage élevé et enregistre les paramètres du processus. Après fermeture, il vérifie le démarrage d'une session OpenXR et la composition QuadView dans le journal ; une simple sortie du jeu sans erreur ne suffit plus à annoncer un succès QuadView.

Diagnostic du 2 novembre : les DLL SR/NR installées et le modèle SR du cache NVIDIA consulté sont en 310.9.16. Lors de l'essai VR avec F8 sans effet, le journal Cheeky enregistrait zéro évaluation DLSS et l'utilisateur a confirmé que le DLSS était désactivé. Cela explique l'inactivité de SR/NR ; aucun changement de DLL n'a été appliqué. Pour tester NR, désactiver QuadView, sélectionner NR ou SR + NR et activer DLSS dans ACE. Pour QuadView, conserver DLSS désactivé. Le ghosting restant sans DLSS actif n'est pas attribué à une version DLSS sur la base de ces observations ; sa cause reste à isoler en jeu.

Correctif 3.3.1 : après une réinstallation de Cheeky, l'ancien `dxgi.dll.ace-qv-disabled` peut être identique au `dxgi.dll` installé. Le kit reconnaît maintenant ce doublon, conserve la DLL active et archive la sauvegarde dans `%LOCALAPPDATA%\ACE_VR_Kit\quadview\legacy-backups\`, avec son origine et son empreinte SHA-256. La vérification à blanc ne déplace rien ; le lancement ou **Restaurer après interruption** effectue l'archivage. Des fichiers différents ou une ancienne sauvegarde inconnue restent protégés contre l'écrasement.

## Page QuadView / NR et protections (2 novembre 2026)

Ouvrir `ACE_VR_Kit.bat`, puis **QuadView / NR**. Cocher **Activer QuadView**, choisir un préréglage, puis **Vérifier le lancement** et **Lancer ACE en VR**. La vérification prépare les fichiers et affiche les corrections, les limites et l'ordre exact sans démarrer le jeu ni modifier les modules. Les boutons restent visibles pendant le défilement. L'activation concerne les lancements de cette page ; aucune couche QuadView n'est inscrite globalement dans Windows.

La page règle le suivi oculaire, la résolution périphérique, la densité et la largeur/hauteur de la zone nette, la transition, l'arrondi, le contour, les captures et la mesure GPU. Le profil initial conserve 45 % / 150 %, zone 30 % × 30 %. Les préréglages désactivent contour, captures et mesure GPU ; ils n'activent pas de module supplémentaire.

| Préréglage | Périphérie | Densité centrale | Zone nette | Résolution de travail NR |
|---|---:|---:|---:|---:|
| Performance | 30 % | 100 % | 30 × 30 % | 50 % |
| Équilibré | 40 % | 125 % | 32 × 32 % | 75 % |
| Qualité | 60 % | 150 % | 40 × 40 % | 100 % |

Les curseurs restent personnalisables. À 100 % de densité dans ACE, le budget estime la texture allouée et les pixels des quatre vues à partir de la dernière mesure du casque. Avec le Dream Air mesuré à 5190 × 4168, Équilibré correspond à environ 32 % des pixels des deux vues natives, hors coût de composition, post-traitements et passes supplémentaires : **ce n'est pas une promesse de gain FPS**. Le plafond combine la dernière limite runtime connue et celle de D3D12 ; sans mesure runtime, seule la limite D3D12 est utilisée et signalée. Une nouvelle résolution du runtime nécessite une nouvelle mesure. Le mode automatique réduit périphérie et densité si nécessaire ; sans lui, une demande excessive est bloquée. Les valeurs corrigées sont affichées et enregistrées dans l'instantané du lancement.

Les réglages sont dans `%LOCALAPPDATA%\ACE_VR_Kit\quadview\settings.json` ; les journaux et instantanés de chaque lancement dans `quadview\runs\`. Les profils historiques Toolkit/Cheeky restent séparés de ces réglages.

**Profil QuadView de référence : DLSS OFF, fovéation native d'ACE OFF, densité 100 %, résolution dynamique OFF si disponible, sessions hors ligne.** Ces paramètres internes d'ACE ne sont pas lus ni modifiés par le kit. Le découpage s'adapte aux dimensions relevées au démarrage ; quitter et relancer ACE après toute modification de DLSS, de densité ou de résolution. La résolution dynamique n'est pas prise en charge par ce contournement. Les traînées temporelles/ghosting ne sont pas corrigées par cette intégration.

| Module en mode QuadView | Comportement |
|---|---|
| Ordre de rendu | **ACE → QuadView → Toolkit → Le Dour → runtime**, selon les modules sélectionnés et installés |
| Toolkit | Couleurs et statistiques conservées ; crop, VRS, résolution forcée, upscaling et turbo neutralisés temporairement |
| Le Dour | Overlay du casque conservé ; crop à zéro exigé |
| Cheeky | Couche et proxies suspendus pendant la session ; fichiers restaurés à la fermeture d'ACE. Les deux rendus fovéaux ne sont pas combinés |
| Autres couches OpenXR / génération d'images | Suspendues pour ce lancement ; configuration globale conservée |

**Sans QuadView**, choisir explicitement **Sans Cheeky**, **Cheeky SR**, **NR seul** ou **SR + NR**. Sans Cheeky suspend aussi ses proxies pour ce lancement. Le mode NR seul désactive la fovéation SR tout en gardant le chargeur Cheeky. NR propose résolution de travail 25–100 %, intensité, passage avant/après upscaling, plein écran ou zone fovéale, largeur/hauteur indépendantes ou reprise de la zone SR (uniquement en SR + NR). SR/NR nécessitent le DLSS actif dans ACE ; désactiver sa fovéation native pour ces profils gérés. L'ordre devient **ACE → Toolkit → Le Dour → Cheeky → runtime**, selon les modules choisis. Toolkit conserve son crop et sa résolution ; VRS, upscaling et turbo sont neutralisés. Les autres réglages SR sont conservés et restent accessibles dans F8.

**QuadView + Cheeky SR/NR reste bloqué**, y compris dans un fichier de réglages modifié à la main. La présence des DLL NR est contrôlée, mais ne prouve pas que l'inférence fonctionne dans ACE : vérifier F8 > NR en jeu. Le fonctionnement standalone dépend de l'interception des appels DLSS ; ses tests ne garantissent pas la compatibilité avec chaque jeu ou autre mod. Voir la [documentation officielle Cheeky standalone 0.5.5](https://github.com/ClarkCheekyKent/CheekyFoveatedDLSS/blob/v0.5.5/standalone/README.md) et les [réglages NR](https://github.com/ClarkCheekyKent/CheekyFoveatedDLSS/blob/v0.5.5/USAGE.md).

Les contrôles bloquent aussi une version d'exécutable ACE différente de celle ciblée par QuadView, un double chargeur Cheeky, certains proxies tiers non reconnus, une couche OpenXR active impossible à suspendre et le crop Le Dour non nul dans les profils gérés. Une sortie stéréo native trop large pour le runtime bloque QuadView : elle nécessite de réduire la résolution du runtime et de remesurer le casque, indépendamment des curseurs des vues internes. Une installation requise manquante bloque le mode Cheeky concerné ; Toolkit et Le Dour absents sont omis avec un message. Les réglages ne peuvent pas être appliqués pendant qu'ACE tourne.

**Enregistrer** conserve le profil pour le prochain lancement de cette page. En cas d'arrêt forcé du kit, fermer ACE puis utiliser **Restaurer après interruption**. Le lancement suivant tente aussi la récupération. Une restauration refuse d'écraser un proxy ou un réglage Toolkit modifié entre-temps. Le fichier Cheeky est restauré à l'identique s'il n'a pas changé ; sinon, les valeurs modifiées dans F8 sont conservées et seules les valeurs temporaires intactes sont restaurées, avec une sauvegarde dans `restored-sessions`. Les clés manquantes ou dupliquées restent bloquantes et conservent `active-session.json`. Les réglages du jeu modifiés dans ses menus restent à restaurer manuellement. Les anciens proxies désactivés par les scripts de diagnostic sont reconnus et restaurés lors du retour au mode sans QuadView ou repris par la session gérée. Les lancements Steam habituels gardent leur configuration propre.

La DLL conserve le correctif atlas v2, basé sur ace-quadview 2026.11.1.10-alpha. Le découpage sans DLSS a été validé dans le casque par l'utilisateur. Les tests de cette version contrôlent les protections, 200 combinaisons de résolutions, l'ordre des couches et la restauration normale/après erreur sur un faux jeu. Ils ne valident ni les FPS ni le rendu combiné de chaque préréglage dans le casque. Sources, patch et licences : [8_QuadView](8_QuadView/README.md).

Les instructions ci-dessous décrivent le **mode habituel Cheeky**, distinct du profil QuadView.

Configuration de référence : Pimax Dream Air + eye tracking, RTX 5090, ACE 0.9.1. Chaîne validée le **13/10/2026**, crop et supersampling revus le **17/10/2026**.
But : installer, régler, vérifier, désinstaller ou réinstaller proprement la chaîne VR, sur ce PC ou sur un autre.

Ce que contient la chaîne :
- **Cheeky Foveated DLSS 0.5.5** : DLSS fovéal piloté par l'eye tracking (fichiers dans le jeu + couche OpenXR).
- **OpenXR Toolkit 1.3.2 + DLL PrimaShock** : crop haut/bas + supersampling + résolution forcée + couleurs et netteté.
- **Casque Le Dour (fov_crop 0.5.0)** : **affichage du casque seulement**, son propre crop reste à 0.
- **DLSS** :
  - SR `nvngx_dlss.dll` : **310.9.16** (par défaut, signée NVIDIA) ou **310.9.1** (validée le 13/10) ;
  - NR `nvngx_dlssnr.dll` (DLSS 5 Neural Rendering, utilisé par Cheeky) : **310.9.16 compat-fp16** (par défaut, non signée, nouveau modèle sorti avec NBA 2K27) ou **310.8** (version utilisée jusqu'au 17/10).

---

## ⚡ Démarrage rapide

1. **Extraire le zip** dans un dossier, ne pas lancer les fichiers depuis l'intérieur du zip. Avec un antivirus tiers (Kaspersky, etc.) : ajouter une **exclusion** pour ce dossier et pour le dossier d'ACE.
2. Fermer ACE, puis double-cliquer normalement sur **`ACE_VR_Kit.bat`**. L'interface s'ouvre sur le tableau de bord sans demande d'administrateur. Les droits sont demandés séparément lors des opérations d'installation qui les nécessitent.
3. Onglet **Installation** : vérifier la carte, les versions DLSS (SR et NR) et les modules, laisser « Installation propre » coché, puis **Installer**.
4. Dans ACE (menu VR, à faire à la main, voir l'étape 7) : **Pixel Density 90 %**, **DLSS Balanced**, **eye tracked foveated rendering activé**.
5. **Casque autre qu'un Dream Air** : lancer ACE en VR jusqu'au menu, attendre 10 s, quitter, puis onglet **Crop et résolution > Mesurer le casque et recalculer**.

Sans interface, les `.bat` font la même chose (même moteur) :

| Fichier | Rôle |
|---|---|
| `ACE_VR_Kit.bat` | **Interface graphique** : tout le kit au même endroit |
| `INSTALLER.bat` | Installation des étapes 0 à 6. Propose l'installation propre (oui par défaut) |
| `ESSAI_A_BLANC.bat` | Montre ce que ferait l'installation, sans rien modifier |
| `VERIFIER.bat` | Contrôle que le PC correspond au kit, sans rien modifier |
| `CALIBRER.bat` | Mesure le casque branché et recalcule le crop et la résolution |
| `DESINSTALLER.bat` | Menu : retour à l'état d'origine, désinstallation complète, nettoyage des résidus, quarantaine |

---

## L'interface (`ACE_VR_Kit.bat`)

| Onglet | Ce qu'on y fait |
|---|---|
| **Tableau de bord** | État du PC : carte et profil, modèle du casque, runtime OpenXR, antivirus, versions DLSS, valeurs Toolkit et leur origine (profil, réglage manuel, mesure, référence), sauvegarde d'origine. Contrôle de chaque module (✔ / ✖ avec le détail). Choix manuel du dossier ACE. Case **« Afficher le casque de pilote virtuel (helmet) »**, avec ce que Le Dour a réellement fait au dernier lancement d'ACE |
| **Installation** | Carte : **automatique** ou **manuelle** (RTX 5090, 5080, 4090 ou pourcentage personnalisé). Versions **DLSS SR** et **DLSS 5 NR**. **Modules à cocher**. **Installation propre**. Essai à blanc / Installer |
| **Crop et résolution** | **Crop haut et bas** (% de l'angle gardé) et **supersampling**, avec curseurs et **résolution finale calculée en direct**. Valeurs de référence, **reprise des réglages faits en jeu** dans le menu Toolkit, application. **Mesure du casque** |
| **Profils de réglages** | **Enregistrer** la configuration actuelle sous un nom (Toolkit + casque Le Dour + Cheeky en option), **appliquer**, **comparer** avec l'actuel, dupliquer, renommer, **exporter / importer** (pour passer d'un PC à l'autre), supprimer |
| **Désinstallation** | Analyse des **résidus** (cases à cocher), **retour à une sauvegarde**, **désinstallation complète**, gestion de la **quarantaine** (restaurer, vider) |
| **Journaux** | Tous les journaux du kit, à copier pour un diagnostic |
| **QuadView / NR** | Choix du rendu, préréglages, budget de pixels, suivi du regard, réglages NR, protections de compatibilité et lancement VR avec restauration |

En bas de la fenêtre, le **journal en direct** affiche chaque action en couleur : vert = OK, orange = attention, rouge = échec.

---

## Données propres à chaque PC : `%LOCALAPPDATA%\ACE_VR_Kit\`

Elles **survivent à la suppression du dossier du kit** : on peut remplacer le kit par une nouvelle version sans rien perdre.

| Élément | Contenu |
|---|---|
| `backups\<date>\` | Sauvegarde complète avant chaque installation ou désinstallation : fichiers du jeu, DLL Toolkit, réglages du casque, registre Toolkit, **ordre des couches OpenXR**. La **première** est l'**état d'origine** (★) |
| `quarantaine\<date>\` | Tout ce que le kit a retiré (résidus, fichiers remplacés), **restaurable** à sa place d'origine |
| `profils\` | Profils de réglages (`.json`), exportables |
| `calibration.json` | Mesure du casque (résolution native, angles), reprise par l'installation et la vérification |
| `state.json` | Choix mémorisés : dossier ACE, carte, versions DLSS SR et NR, modules, profil actif, **crop et supersampling réglés à la main** |
| `logs\` | Journaux. En cas d'échec, une copie est posée sur le **Bureau** (`ACE_VR_Kit_ERREUR_<date>.log`) |

---

## Installation propre et résidus

L'installation propre met d'abord en **quarantaine** ce qui reste des anciennes manipulations. Rien n'est supprimé.

- **Chargeurs** : tout `version.dll` (ancien chargeur Cheeky ou autre mod), `dxgi2.dll`, `dxgi.dll` d'un autre mod (ReShade…).
- **Cheeky ancien** : add-on ReShade `CheekyFoveatedDLSS*.addon*`, `CheekyVulkanLayer.dll`.
- **ReShade / RenoDX** : `ReShade.ini`, journaux, `reshade-shaders\`, add-ons orphelins (`renodx-*.addon64`…).
- **OptiScaler** : `OptiScaler.ini/.log/.dll`, `nvngx.dll`.
- **Archives anciennes** : `ACE_BACKUP_CHEEKY\`, `_backup_dlss5vrfix_*\`, `_DISABLED_MODS\`.
- **Journaux Cheeky** : seulement les **gros** journaux (plus de 50 Mo, le Standalone dépasse souvent 100 Mo), ainsi que le diagnostic et les rapports `support\` de **plus de 7 jours**. Les journaux recréés à chaque lancement d'ACE ne sont pas des résidus.
- **Couches OpenXR mortes** (manifeste disparu) et **couches Cheeky en double**.
- **Restes NLSG** : programme NLSG CC, clés `elhydro_*`, dossiers `NLSG-CC`, `ShenronZero`, `OpenXR-Toolkit\helmet_assets`.
- **Non coché par défaut** : sauvegardes de DLSS Swapper (`*.dlsss`).

Le kit **ne touche jamais** au mod manager Ronin, au contenu du jeu ni aux DLL d'origine d'ACE (`amd_fidelityfx_*`, etc.).

---

## Désinstallation

| Niveau | Effet |
|---|---|
| **Revenir à une sauvegarde** | Remet fichiers, réglages et ordre des couches tels qu'ils étaient à cette date. Désinstalle Cheeky et Le Dour s'ils n'étaient pas là. Accepte aussi les `_backups` de l'ancien kit (fichiers seulement) |
| **Désinstallation complète** | Retire Cheeky (fichiers + couche), le casque Le Dour, les réglages Toolkit d'ACE, remet le DLSS d'origine si l'état d'origine est connu. **OpenXR Toolkit reste installé** (utilisé par d'autres jeux, comme LMU ou MSFS). Option : remettre la DLL Toolkit d'origine |
| **Nettoyer les résidus** | Voir la liste ci-dessus |

Tout ce qui est retiré part en **quarantaine**, restaurable depuis l'interface. Seul « Vider » supprime définitivement.

---

## Crop, supersampling et résolution

**Référence du 17/10** (Dream Air + RTX 5090) : crop Toolkit **31 % en haut et 75 % en bas**, réglé en jeu pour s'arrêter **exactement au bord du casque Le Dour** (plus aucun pixel calculé derrière la visière). Supersampling PrimaShock **110 %**, soit **5709×2430 par œil**. C'est à peu près le même nombre de pixels que l'ancienne référence (5184×2704 avec 69/78), mais concentrés dans la zone visible.

**Calcul de la résolution** (formule du « performance crop » de PrimaShock, retrouvée dans les journaux d'ACE) :
- largeur = largeur native × supersampling ;
- hauteur = hauteur native × (haut + bas) / 200 × supersampling.

Les pourcentages de crop s'appliquent à l'**angle** du casque (code source de Toolkit). Réserve : si c'est bien le cas, la formule de PrimaShock donne environ 15 % de pixels en plus en vertical qu'en horizontal avec ce crop. Le kit la garde quand même pour afficher les mêmes valeurs que le menu Toolkit.

| Carte | Profil | Supersampling par défaut | Résolution (Dream Air, 31/75) |
|---|---|---|---|
| RTX 5090 | référence, facteur 1,00 | 110 % | 5709×2430 |
| RTX 5080 / RTX 4090 | facteur 0,81 par côté (5090 = 152 % d'une 5080) | 89 % | 4619×1966 |
| Autre NVIDIA RTX | profil 5080 par défaut, avec avertissement | 89 % | 4619×1966 |
| Personnalisé | `% des pixels de la 5090` (66 % = niveau 5080) | 110 % × facteur | calculée |
| Non RTX (AMD, Intel, GTX) | **installation refusée** : Cheeky et le DLSS exigent une RTX | — | — |

Les valeurs Toolkit viennent, par ordre de priorité :
1. du **profil actif** ;
2. du **réglage manuel** fait dans l'onglet Crop et résolution (ou repris du menu Toolkit en jeu) ;
3. du **calcul** à partir de la mesure du casque, sinon des valeurs du Dream Air.

**Onglet Crop et résolution**
- Curseurs **Haut**, **Bas** et **Supersampling**, avec la **résolution finale par œil** recalculée en direct, le nombre de pixels et l'écart avec ce qui est dans Toolkit.
- **Valeurs de référence** : remet les curseurs à la référence pour ce casque et cette carte.
- **Reprendre les réglages actuels du Toolkit** : après un réglage en jeu (menu Toolkit, `CTRL+F2`), mémorise ces valeurs sans rien réécrire. Sinon, le contrôle signalerait un écart et l'installation les écraserait.
- **Appliquer** : écrit les valeurs dans Toolkit (ACE fermé, anciennes valeurs sauvegardées dans `backups\<date>-crop\`).
- Si un profil est actif, une case permet de **le mettre à jour** avec ces valeurs (seulement le crop, le supersampling et la résolution). Sinon il est désactivé.
- Sans interface : `install.ps1 -Crop Preview|Apply|Adopt|Reset [-CropUp 31 -CropDown 75 -Supersampling 110] [-UpdateActiveProfile]`.

## Mesure du casque (autres casques que le Dream Air)

Principe : garder **les mêmes angles** que la référence, **13,8° en haut et 33,4° en bas**, quel que soit le casque. La visière du casque Le Dour est à angle fixe : le crop et la visière coïncident. Exemple : Pimax Crystal Light (51,9° en haut et en bas) → crop 27/64.

1. Après l'installation, lancer ACE en VR **jusqu'au menu**, attendre 10 s, **quitter**. Le Dour mesure alors la résolution native et les angles réels du casque (`%LOCALAPPDATA%\XR_APILAYER_MLEDOUR_fov_crop\acevo.log`).
2. Onglet **Crop et résolution > Mesurer le casque et recalculer**, ou `CALIBRER.bat`.
3. Relancer ACE et vérifier la ligne `recommended <largeur>x<hauteur>` dans le log d'ACE.

**Mesurer à nouveau** après un changement de casque, ou de résolution ou de champ de vision dans Pimax Play. La mesure remplace un réglage manuel du crop et désactive le profil actif, qui reste enregistré. Une mesure faite par le kit 3.0 est reprise telle quelle, avec les nouveaux angles de référence.

## Afficher ou masquer le casque de pilote virtuel

- **Interface** : onglet **Tableau de bord**, case **« Afficher le casque de pilote virtuel (helmet) »**.
- **Sans interface** : `powershell -ExecutionPolicy Bypass -File 6_Scripts\install.ps1 -HelmetOverlay Off` (ou `On`).
- Seul `helmet_overlay.enabled` change dans `%LOCALAPPDATA%\XR_APILAYER_MLEDOUR_fov_crop\acevo_settings.json`. L'image, la distance, la luminosité et le crop Le Dour (à 0) ne bougent pas.
- **Effet au prochain lancement d'ACE.** Le Dour lit ce réglage au démarrage de la VR : si le casque est masqué à ce moment-là, il ne le prépare pas, et le recocher en pleine partie ne le fait pas apparaître. L'interface prévient si ACE est ouvert au moment du clic.
- Sous la case, le tableau de bord affiche ce que Le Dour a **réellement fait au dernier lancement d'ACE** (« casque affiché » ou « casque masqué », avec l'heure), lu dans `acevo.log`.
- Un casque masqué n'est pas un écart : `VERIFIER.bat` reste conforme et l'indique en information.
- Un profil de réglages enregistre aussi cet état : l'appliquer remet le casque tel qu'il était dans le profil.

---

## Ordre des couches OpenXR ⚠

Ordre obligatoire : **Toolkit → Le Dour → Cheeky**. Si Cheeky passe avant Le Dour, **ACE plante 2 secondes après le démarrage d'OpenXR** (`0xC0000005` à l'adresse 0x0). L'installation remet cet ordre et `VERIFIER.bat` le contrôle. À vérifier après toute mise à jour séparée de Cheeky, Le Dour ou Toolkit. `6_Scripts\ordre_couches.ps1` le corrige seul.

---

## Dépannage

- **Un fichier « disparaît »** après l'extraction ou la copie : c'est l'antivirus. Sur le PC de référence, Kaspersky supprime le `version.dll` de Cheeky dès qu'il apparaît. Il faut une exclusion pour le dossier du kit et celui d'ACE, puis **ré-extraire le zip**.
- **Échec d'installation** : le journal est copié sur le Bureau. L'installation s'arrête net à l'étape qui a échoué, et ce qui a déjà été fait reste sauvegardé.
- **Vérification Steam (intégrité des fichiers)** : elle remet le DLSS d'origine d'ACE. Il faut alors relancer l'installation. Attention, si un mod manager (Ronin) a modifié le jeu, la vérification écrase ses changements.
- **DLSS SR 310.9.16** : plus récente que la version validée. En cas de souci avec Cheeky, réinstaller en choisissant la 310.9.1.
- **DLSS 5 NR 310.9.16 compat-fp16** : non signée et modifiée par un tiers (section de données ajoutée), provenance consignée dans le kit d’origine le 17/10. Nouveau modèle annoncé jusqu'à 2× plus rapide par NVIDIA, avec deux réglages (A = ancien modèle, B = nouveau, par défaut). À valider en jeu avec Cheeky (F8 > NR). En cas de souci, réinstaller en choisissant la NR 310.8.
- **Le contrôle signale un écart de crop après un réglage en jeu** : onglet Crop et résolution > **Reprendre les réglages actuels du Toolkit**.

---

## Installation manuelle (secours, si le script ne peut pas tourner)

**0. Prérequis**
- Pilote NVIDIA à jour (validé avec la 617.42).
- **Pimax Play** (validé avec la 2.0.4.329), eye tracking calibré, runtime OpenXR Pimax actif.
- ACE lancé une fois en VR, puis fermé.
- **Visual C++ 2015-2022 x64 ≥ 14.44** : `0_Prerequis\vc_redist.x64.exe`.

**1. Cheeky**
- Copier `1_Cheeky\jeu\*` dans le dossier d'ACE, là où se trouve `AssettoCorsaEVO.exe`.
- Ne jamais écraser le `dxgi.dll` d'un autre mod : le déplacer d'abord. Retirer aussi tout `version.dll` et `dxgi2.dll`.
- Lancer `1_Cheeky\CheekyOpenXRSetup.exe`.

**2. DLSS** : copier `4_DLSS\SR_310.9.16\nvngx_dlss.dll` (ou `SR_310.9.1`) et `4_DLSS\NR_310.9.16\nvngx_dlssnr.dll` (ou `NR_310.8`) dans le dossier d'ACE.

**3. Toolkit**
- Installer `2_OpenXR-Toolkit\OpenXR-Toolkit-1.3.2.msi`. Son certificat de 2023 est expiré, c'est attendu.
- Dans `C:\Program Files\OpenXR-Toolkit\`, renommer la DLL existante en `XR_APILAYER_MBUCCHIA_toolkit_original.dll`.
- Copier à sa place `2_OpenXR-Toolkit\XR_APILAYER_MBUCCHIA_toolkit.dll`, la DLL PrimaShock de 3 470 336 octets.

**4. Casque Le Dour**
- Lancer `3_Helmet_LeDour\...Setup.exe`.
- Copier `3_Helmet_LeDour\config\*.json` dans `%LOCALAPPDATA%\XR_APILAYER_MLEDOUR_fov_crop\`. Le `settings.json` global est désactivé exprès, et `acevo_settings.json` garde le crop à 0.

**5. Registre** : double-cliquer sur `5_Registre\RTX5090_toolkit_AcEvo.reg` (ou `RTX5080_…`).

**6. Ordre des couches** : clic droit sur `6_Scripts\ordre_couches.ps1` → Exécuter avec PowerShell.

**7. Réglages dans ACE** : Pixel Density 90 %, DLSS Balanced, eye tracked foveated rendering activé.

**8. Vérification** : la ligne `recommended 5709x2430` (RTX 5090, ou `4619x1966` pour une 5080) doit apparaître dans `%USERPROFILE%\Saved Games\ACE\Logs\log-*.txt`. Avec le casque, `acevo.log` doit contenir `HelmetOverlay: armed`. En jeu, F8 ouvre le menu Cheeky : le NR doit y être actif.
