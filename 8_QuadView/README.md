# QuadView intégré au kit

DLL locale issue de https://github.com/Williem3/Sim-QVFR, commit `1c85a96296191e4ed5a06bb8a68f4cce9c67eb3e` (2026.11.1.10-alpha), avec `source.patch`. Patch compilé Release x64 avec MSVC 2022 / SDK 10.0.26100.0. Ce paquet utilise le coordinateur PowerShell du kit plutôt que le launcher upstream.

Required Notice: Copyright (c) 2026 Williem3 (https://github.com/Williem3/Sim-QVFR).

Licence PolyForm Noncommercial 1.0.0 : voir LICENSE.md et THIRD_PARTY_NOTICES.md ; notices tierces dans licenses/. Le mod reconnaît l'exécutable ACE et contrôle ses points d'accroche avant de modifier le rendu en mémoire. Aucun changement du fichier AssettoCorsaEVO.exe.

## Portée du patch

Les captures de diagnostic montrent quatre vues rendues dans le coin supérieur gauche d'une texture plus grande. Lire des quarts de la texture entière mélange les vues et lit du noir. Le patch calcule les rectangles dans la région occupée puis normalise les coordonnées par l'allocation complète.

`views4_source_auto=1` déduit cette région du premier viewport observé. Ce n'est pas une détection du contenu des pixels ; un nouveau chemin de post-traitement peut invalider l'hypothèse. Redémarrage nécessaire après modification du DLSS ou de la densité ; ne pas activer la résolution dynamique. Les clés numerator/denominator restent disponibles pour le diagnostic, mais le kit utilise auto avec repli 1/1. Ce patch ne répare pas la reconstruction DLSS ni les historiques temporels. Le profil de référence utilise DLSS désactivé.

## Intégration

Le kit crée des manifestes explicites par lancement, avec chemins absolus et sans enable/disable_environment, et désactive les copies implicites uniquement dans l'environnement du processus ACE. Toolkit précède Le Dour après QuadView. Les cases peuvent sélectionner une couche installée même si elle est désactivée globalement. Les couches inconnues sont suspendues ; si une couche active ne peut pas être suspendue, le lancement refuse de garantir un ordre incorrect.

Les proxies Cheeky identifiés par leur contenu sont renommés pendant la session. Les valeurs Toolkit incompatibles sont sauvegardées individuellement puis neutralisées dans le profil AcEvo. Le coordinateur attend la sortie d'ACE et restaure en finally. `active-session.json` permet une récupération après interruption ; les conflits de fichiers ou de registre sont signalés sans écrasement. Le moteur d'installation refuse une mutation des modules tant que cette session attend sa restauration.

Le kit 3.3 propose aussi des sessions Cheeky SR, NR seul ou SR + NR, sans QuadView. Les paramètres INI gérés sont journalisés et restaurés après la session. Le rendu NR avec QuadView reste bloqué. Le précontrôle compare l'exécutable ACE à `aceSha256` dans `integrity.json` avant toute injection QuadView ; une mise à jour du jeu nécessite une nouvelle version du patch. Le plafond estimé est vérifié avant de lancer et les corrections sont visibles. Les réglages internes d'ACE restent à vérifier manuellement.

Pour vérifier sans casque, dans `6_Scripts` : `test-quadview.ps1` (fixtures fichiers/registre), `test-quadview-guards.ps1` (combinaisons interdites, budgets, reprise des réglages NR), `test-quadview-ui.ps1` (WPF, lancer avec `powershell.exe -STA`), `test-quadview-launch.ps1` (faux exécutable ACE, Steam et la couche OpenXR Cheeky doivent être installés). Le dernier test n'ouvre jamais le jeu installé et utilise un répertoire d'état isolé. Le faux exécutable est volontairement refusé pour QuadView ; il exerce les sessions gérées sans QuadView et leurs restaurations. Aucun test ne prétend valider le rendu VR combiné.

Vérifications réalisées : compositor_test / quad_flow_test, tests de validation, ordre des couches, aller-retour des proxies/valeurs Toolkit, conflits de récupération, lancement simulé normal et en erreur, activation/désactivation, capture des sept onglets de l'interface.
