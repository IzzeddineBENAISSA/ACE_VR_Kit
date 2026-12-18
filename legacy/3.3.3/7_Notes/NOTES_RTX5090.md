# Notes — configuration de référence RTX 5090 (validée le 13/10/2026, crop revu le 17/10/2026)

## Matériel et versions

| Élément | Valeur |
|---|---|
| GPU | RTX 5090, 32 Go, pilote 617.42 |
| Casque | Pimax Dream Air, eye tracking actif |
| Runtime | Pimax OpenXR (PimaxXR 0.4.4, Pimax Play 2.0.4.329) |
| Jeu | ACE 0.9.1+release.6 (buildid Steam 25170311), D3D12 |
| Cheeky | 0.5.5 Standalone, chargé par `dxgi.dll` |
| Toolkit | 1.3.2 + DLL PrimaShock (3 470 336 octets, datée du 07/04/2026, non signée) |
| Le Dour | fov_crop 0.5.0 (signé Michael Le Dour), casque seulement |
| DLSS (13/10) | `nvngx_dlss.dll` 310.9.1 (signée NVIDIA), `nvngx_dlssnr.dll` 310.8.SF.0 (non signée) |
| DLSS (kit 3.1, 17/10) | SR 310.9.16 (signée NVIDIA), NR 310.9.16 compat-fp16 (non signée, 276 Mo, section `.nrcubin` ajoutée par un tiers ; provenance consignée dans le kit d’origine) |

## Chaîne OpenXR (ordre de chargement, côté jeu → côté casque)

Toolkit → OBSMirror → OpenKneeboard → **Le Dour → Cheeky** → Pimax OpenXR

OBSMirror et OpenKneeboard ne font pas partie du kit. Le Dour doit être **avant** Cheeky (voir README, étape 6).

## Valeurs

- Résolution native par œil (Dream Air) : 5190×4168
  - Angles mesurés par Le Dour : haut 0,777 rad, bas 0,777 rad, gauche/droite −0,961 / 0,795.
- **Depuis le 17/10 (référence actuelle)** : crop Toolkit `fov_up=31`, `fov_down=75` en % de l'angle, soit **13,8° en haut et 33,4° en bas**. Réglé en jeu pour que le crop s'arrête exactement au bord du casque Le Dour : plus aucun pixel n'est calculé derrière la visière.
  - Supersampling PrimaShock (`performance_crop_supersampling`) : **110 %** → résolution forcée **5709×2430** (13,9 MP par œil). Formule PrimaShock : largeur = 5190 × 1,10 ; hauteur = 4168 × (31 + 75) / 200 × 1,10. Vérifiée dans le log d'ACE (SS 130 % → 6747×2872, SS 110 % → 5709×2430).
  - Presque autant de pixels qu'avant (14,0 MP), mais dans la zone visible : image plus dense à coût GPU égal.
- Jusqu'au 17/10 : crop `fov_up=69`, `fov_down=78` (60 % de la moitié haute et 70 % de la moitié basse), résolution forcée 5184×2704 (14,0 MP par œil).
- ACE : Pixel Density 90 % → tampon d'image par œil 4666×2434, rendu interne 5489×1431, DLSS Balanced
- Casque Le Dour : `helmet-F1_medium.png`, distance 0,15 m, largeur 125°, hauteur −14°, luminosité 0,25

## Ce qui a été testé le 13/10

| Solution | Résultat |
|---|---|
| Crop fait par Le Dour (20 % haut / 15 % bas), Toolkit sans crop | Fonctionne, mais **ressentie moins fluide** |
| **Crop fait par Toolkit PrimaShock + casque Le Dour (retenue)** | **Ressentie plus fluide, même avec +27 % de pixels** (Pixel Density 90 % contre 80 %) |
| NLSG CC (Toolkit modifié par ElHydro/ShenronZero, casque dynamique) | Abandonné : il écrase la DLL et impose 5444×2924 (+14 % de pixels) |

Ces comparaisons sont **ressenties**, sans mesure en millisecondes. Même circuit (Donington).

## Pièges rencontrés

- **Ordre des couches** : Cheeky avant Le Dour fait planter ACE au démarrage.
- **Double crop** : Le Dour ne doit pas couper si Toolkit coupe déjà, sinon le HUD flotte et l'image est déformée.
- **Le `settings.json` global de Le Dour** est actif par défaut avec 40/32 % : il faut le désactiver, sinon tous les jeux VR sont coupés.
- **Toolkit réécrit `stereo_projection_shift=9`** de lui-même : c'est normal, la valeur est conservée dans le `.reg`.
- **LMU** : un ticket GitHub (#37) signale qu'EAC bloque le démarrage avec Le Dour 0.5.0 sur PSVR2/SteamVR. Ça ne concerne pas ACE.
