# Notes — variante RTX 5080 (calculée, NON testée)

**Profil aussi appliqué à la RTX 4090**, et par défaut à toute autre carte NVIDIA RTX.
La 4090 est généralement au moins au niveau de la 5080 et a 24 Go de mémoire vidéo, donc ce profil est prudent pour elle. Il reste calibré pour le **Dream Air**.

## Calcul

- Écart de performance : la RTX 5090 fait environ **152 %** d'une RTX 5080 en 4K, en rendu classique (classement TechPowerUp repris par TechFuelHQ ; GamersNexus annonce +45 à +55 %). Une 5080 fait donc **≈ 66 %** d'une 5090.
- Le coût GPU suit le **nombre de pixels**, donc on applique le ratio à la **surface** de l'image, pas à chaque côté :
  - chaque côté × √0,66 ≈ 0,81
  - depuis le kit 3.1 (17/10), le facteur s'applique au **supersampling** : 110 % × 0,81 ≈ **89 %**
  - Dream Air, crop 31/75 : **4619×1966** (9,1 MP par œil, soit 65,5 % des pixels de la config 5090 à 5709×2430)
  - avant le 17/10 (crop 69/78) : 5184×2704 → 4200×2192
- Tout le reste est identique à la 5090 : crop 31/75, Pixel Density ACE 90 %, DLSS Balanced, casque.
- Fichier : `5_Registre\RTX5080_toolkit_AcEvo.reg`
- Pimax Crystal Light (3e PC, mesuré le 17/10 : 3838×4540, 51,9° en haut et en bas) : crop **27/64**, supersampling 89 % → **3416×1838**.

## Limites

- **C'est un point de départ, pas une valeur validée.** Aucun test sur une 5080.
- **Mémoire vidéo : 16 Go sur la 5080, contre 32 Go sur la 5090.** En VR avec DLSS et le NR de Cheeky, la mémoire peut saturer **avant** la puissance de calcul. Le symptôme : saccades brutales et irrégulières, et non une baisse régulière des FPS. Dans ce cas, baisser d'abord la qualité des textures dans ACE, pas la résolution.
- Si c'est trop fluide (de la marge), remonter le **supersampling** par paliers de 2 à 3 % (onglet Crop et résolution : la résolution s'affiche en direct).
- Si ce n'est pas assez fluide, deux options :
  - baisser la Pixel Density d'ACE à 80 % (plus simple, en jeu) ;
  - ou passer le DLSS en Performance.

## Modifier la résolution à la main

Le plus simple : interface du kit, onglet **Crop et résolution** (curseurs crop haut/bas et supersampling, résolution affichée en direct, puis Appliquer).

Si le réglage est fait en jeu dans le menu Toolkit (`CTRL+F2`), il faut ensuite cliquer sur **Reprendre les réglages actuels du Toolkit** : sinon le contrôle signale un écart et l'installation remet les valeurs du kit.
Vérification : le log ACE doit afficher `(recommended <largeur>x<hauteur>)` sur la ligne `Pixel Density`.

## Sources

- TechFuelHQ (TechPowerUp) : https://techfuelhq.com/gpu-reviews/rtx-5090-vs-5080-2026/
- GamersNexus : https://gamersnexus.net/gpus/nvidia-geforce-rtx-5080-founders-edition-review-benchmarks-vs-5090-7900-xtx-4080-more
