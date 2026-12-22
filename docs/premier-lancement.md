# Ton premier profil VR · Pulse 4.3.26

[English](first-run.md) · [Télécharger pour Windows x64](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/download/v4.3.26/ACE-VR-Pulse-4.3.26-win-x64.zip) · [Vérifier le ZIP](../PUBLICATION.md)

**Commence en Équilibre adaptatif. Teste sur ton parcours habituel. Garde le réglage que tu as essayé, pas une proposition encore jamais testée.**

Les captures utilisent un matériel simulé pour illustrer les commandes. Garde **Auto** et vérifie la fréquence signalée par ton casque. Les FPS, la densité et le recadrage des exemples ne sont pas des valeurs à recopier.

## 1. Démarrer Pulse

1. Installe EVO via Steam. Ouvre Steam et le logiciel du casque, active le bon environnement OpenXR et allume le casque. Ferme EVO.
2. Télécharge le **ZIP Windows x64**, pas **Code → Download ZIP**. [Vérifie la signature et l’empreinte](../PUBLICATION.md). Extrais tout le contenu dans un nouveau dossier, hors du jeu.
3. Lance **ACE-VR-Pulse.exe** normalement. Vérifie le casque et la carte graphique en haut de l’écran. Au premier lancement, le panneau **Dernière session** est vide : c’est normal.

![Accueil : casque et GPU détectés, objectif, suivi des FPS et bouton de lancement](images/home-fr.png)

## DLSS SR

Avant de lancer EVO, ouvre **Avancé → Réglages détaillés → Installation**. Sous **DLSS Super Resolution**, choisis :

- **3.8.10** — valeur par défaut en stéréo DLSS gérée.
- **310.9.16** — autre version SR proposée.
- **Conserver la DLL présente dans le jeu** — aucun remplacement ni téléchargement SR. À choisir si tu es hors ligne sans DLL en cache ou si le dossier du jeu est protégé en écriture.

Le choix est enregistré immédiatement. Clique sur **← Retour à Pulse**. Le panneau **Modules VR** affiche la version du fichier installé et la cible, pas une confirmation du modèle actif dans le pilote.

![Choix de la version SR et retour à Pulse en haut à droite](images/dlss-sr.png)

Si nécessaire, Pulse télécharge la version depuis le serveur de DLSS Swapper, vérifie les empreintes du ZIP et de la DLL ainsi que la signature NVIDIA, puis garde une copie en cache. Pulse restaure la DLL initiale à la fermeture. Après une interruption, utilise **Restaurer la session**. Ne modifie pas la DLL avec un autre outil pendant la session. Pas de remplacement pendant l’initialisation, en mode protégé, FSR, Quad-view natif ou FG ×2.

Si le matériel apparaît mais qu’EVO ne signale pas encore DLSS ou FSR, clique sur **Initialiser EVO en VR**, attends le menu VR puis quitte normalement. Si la résolution est inconnue, réveille le casque et actualise.

## 2. Préparer le PC une seule fois

Ouvre **Modules VR → Préparer ce PC**. Vérifie les composants proposés avant de confirmer. Si les modules nécessaires sont déjà prêts, passe à la suite. Si Pulse propose d’initialiser EVO en VR, lance le jeu une fois, attends le menu principal, quitte normalement et reviens dans Pulse.

Avec une RTX compatible, active **Cheeky** et **Menu VR et suivi du regard** si tu utilises le suivi oculaire. Calibre-le dans le logiciel du casque. Laisse **DLSS 5 NR** désactivé pour ce premier essai : Cheeky fonctionne sans NR.

![Modules VR : bouton Préparer ce PC en bas, Cheeky activé et NR désactivé](images/modules-fr.png)

### Recadrage dans tous les modes

Les curseurs **Haut** et **Bas** sont partagés entre les modes stéréo pour ce casque et ce runtime, avec ou sans visière. En Quad-view natif, en FG ×2 ou sans Toolkit, tu peux les régler pour le prochain lancement stéréo compatible. S’ils sont grisés, réveille le casque et clique sur **Actualiser**.

Si Pulse propose de réparer Le Dour, lis le message avant de confirmer. Si **DLSS 5 NR** reste indisponible, regarde la raison dans **Modules VR**. Il faut une RTX compatible, le DLSS actif, Cheeky VR et un module NR signé par NVIDIA. Désactive la génération d’images et le NR natifs dans EVO. Pulse suspend le VRS natif en conflit uniquement pour la session Personnalisé gérée.

## 3. Choisir le profil de départ

Dans **Avancé**, sélectionne **Équilibre adaptatif**. Laisse les **Réglages 3D** sur **Profil**. Sur l’accueil, garde le **Suivi des FPS** activé.

Si la fluidité passe avant les détails, essaie **Marge de fluidité**. Pour mieux distinguer les objets éloignés, essaie **Netteté prioritaire**. Chaque mode a son propre historique : garde le même pendant toute la série.

![Avancé : Équilibre adaptatif sélectionné dans les modes de rendu](images/profiles-fr.png)

*Note pour la 4.3.26 : le descriptif Hardcore indique encore que l’apprentissage est désactivé. Ce mode apprend bien, avec des ajustements plus légers pour préserver la qualité.*

## 4. Régler la cible et rouler

Dans **Paramètres**, laisse **Cible FPS → Auto** et vérifie les Hz actifs. Active **Apprentissage automatique**. Sélectionne le scénario qui correspond à ton essai : **Free Roam en ligne**, **Free Roam solo** ou **Circuit**.

![Paramètres : cible Auto, apprentissage activé et Free Roam en ligne sélectionné](images/settings-fr.png)

1. Clique sur **Terminé → Lancer EVO en VR**. Laisse Pulse ouvert. Pour le Free Roam en ligne, rejoins un serveur fréquenté plutôt qu’un circuit vide.
2. Roule **au moins trois minutes** après le chargement. Reprends la même voiture, le même parcours et des conditions de météo et de trafic comparables. Ne change ni les graphismes, ni le recadrage, ni les modules, ni la fréquence entre les essais.
3. Quitte EVO normalement. Attends que Pulse restaure la session et affiche le bilan. Les ajustements s’appliquent **au prochain lancement**, pas en roulant.

## 5. Lire le résultat et conserver le bon essai

Dans **Paramètres**, survole le bloc d’apprentissage **ⓘ**. Tu verras les sessions analysées, la stabilité, la cible, le diagnostic et la prochaine modification. **0/2 ne signifie pas zéro session analysée.**

| Affichage | Que faire ? |
| --- | --- |
| 0/2 avec une modification proposée | Relance le même essai. Si la densité passe de 77 à 75 %, tu viens de tester 77 %. Essaie 75 % avant de le conserver. |
| Chargements ou apparition de véhicules | Roule plus longtemps après ton arrivée. Un essai analysé peut être écarté du calcul de stabilité. |
| 1/2 | Recommence avec les mêmes réglages. |
| 2/2 | Deux essais comparables ont tenu la cible. Vérifie aussi le confort et la netteté. |
| En pause | Lis la raison affichée. Vérifie le suivi des FPS, les Hz et le mode. Le Quad-view et la génération d’images sont exclus. |

**EVO fermé**, vérifie la date et la densité du **dernier essai validé**. Si le résultat te convient, clique sur **Garder l’essai et désactiver l’apprentissage**, puis confirme. Pulse sauvegarde ton ancien profil VR, écrit une fois dans EVO les réglages 3D et FPS **réellement testés**, puis désactive l’apprentissage. Couper seulement l’interrupteur **n’enregistre pas** l’essai.

![Exemple de fin d’apprentissage sur un profil de démonstration : 2/2 et bouton pour garder l’essai](images/final-fr.png)

*La dernière capture utilise un profil de démonstration. Ce n’est pas un résultat de performance.* Relance une dernière fois sur ton parcours habituel pour vérifier le résultat. Si tu changes de casque, de cible ou de type de parcours, réactive l’apprentissage pour une nouvelle série.

### Si Pulse te demande de refaire un essai

Garde le même serveur, la même voiture, le même trajet et des conditions de trafic et d’éclairage comparables. Pulse peut détecter certains changements de serveur ou de météo initiale, pas l’ensoleillement réel. Équilibre peut tester le détail global ou les ombres avant de réduire la densité. Si le résultat est incertain, répète l’essai. Sans gain mesurable, Pulse peut rétablir les réglages précédents au prochain lancement. Attends le nouveau bilan avant d’enregistrer.

### Enregistrer tes modifications dans Personnalisé

Après un lancement géré par Pulse, applique tes modifications graphiques ou VR dans EVO, puis quitte normalement. Pulse te demande confirmation une fois par session modifiée, même en Personnalisé. **OK** crée ou remplace le profil Personnalisé et le sélectionne immédiatement. **Ignorer**, Échap ou la fermeture de la fenêtre conservent ton profil et ton mode Pulse précédents. Cette action est distincte de la validation d’un essai d’apprentissage. Les ajustements automatiques ne déclenchent pas la fenêtre.

![Confirmation en fin de session avec Ignorer et OK](images/custom-fr.png)

## Quad view

1. Initialise EVO en VR et vérifie que le casque est détecté. Ce mode utilise le DLSS sur une carte RTX. Laisse l’apprentissage activé pour accéder aux profils ; Quad view est exclu des ajustements automatiques.
2. Ouvre **Avancé → Quad view → Réglages et lancement**. Commence avec **Profil F** : Replay, DLAA, densité EVO 75 %, reflets élevés et ombres d’écran désactivées. Cheeky et Le Dour sont suspendus.
3. Ajuste la zone nette et le recadrage vertical, puis clique sur **Enregistrer** ou **Lancer EVO en VR**. Ctrl + F2 ouvre Toolkit ; Ctrl + Alt + flèches ouvre le menu Replay.
4. Si tu modifies les graphismes dans EVO, applique les réglages puis ferme normalement le jeu. **OK** enregistre les changements compatibles et sélectionne **Quad view → Personnalisé**. **Ignorer** laisse les profils Pulse intacts. Conserve le DLAA, le mode Single Pass Stereo et la désactivation du MSAA, de la fovéation native et de la génération d’images.

![Réglages de Quad view](images/quad-fr.png)

## Diagnostic facultatif

1. **Avant de rouler**, active **Paramètres → Collecte des logs bêta**. Elle est désactivée par défaut et indépendante de l’apprentissage. Garde le **Suivi des FPS** actif pour inclure les mesures de performance.
2. Reproduis le problème, quitte EVO et reviens dans **Paramètres**. Clique sur **Exporter les logs** et choisis où enregistrer le fichier **.log**. Le bouton reste grisé tant qu’aucune session n’a été enregistrée.
3. Relis le fichier dans un éditeur de texte. Envoie-le toi-même par le moyen de ton choix, avec une courte description du problème. Pulse ne le transmet jamais. Désactive la collecte pour arrêter les nouveaux enregistrements ; les précédents restent exportables.

Le fichier regroupe jusqu’à cinq sessions avec heure UTC, matériel, réglages VR, codes d’incident et statistiques FPS si disponibles. Il ne contient ni journaux bruts du jeu ni coordonnées du regard. Une session non finalisée ne prouve pas que le PC a planté.

![Collecte activée et deux sessions de démonstration prêtes à exporter](images/beta-fr.png)

### Prochaines mises à jour

Ferme EVO et restaure toute session en attente. Clique sur **Actualiser**. Si **Mettre à jour maintenant** apparaît en bas, clique dessus. Pulse vérifie le téléchargement signé puis redémarre. Si GitHub est inaccessible, consulte la [page des versions](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/latest).

## Dépannage

**Lecteur absent ou options grisées :** ferme EVO et les réglages détaillés. Clique sur **Actualiser**. Pulse ignore les bibliothèques Steam déconnectées. Si le jeu est sur le disque absent, reconnecte-le. Sinon, clique sur **Localiser EVO** et sélectionne **AssettoCorsaEVO.exe** dans le dossier du jeu. Pulse mémorise ce chemin sans modifier Steam.

**Conflit avec version.dll :**

1. Clique sur **Examiner le conflit**. Vérifie le chemin, le produit déclaré, le signataire s’il est disponible et l’empreinte SHA-256. Le nom du fichier ne suffit pas à identifier le mod. La capture montre un fichier de démonstration.
2. Clique sur **Annuler** si tu as besoin de ce mod ou en cas de doute. Ne supprime jamais une DLL système de Windows.
3. Si tu acceptes de désactiver ce chargeur, clique sur **Sauvegarder et mettre en quarantaine**. Pulse vérifie la copie avant de retirer uniquement version.dll du dossier du jeu.
4. Accepte **Préparer ce PC** si Pulse le propose. Sinon, si Cheeky manque, ouvre **Modules VR → Préparer ce PC**. Actualise puis lance EVO en VR.

![Vérification d’un chargeur de démonstration avant la mise en quarantaine](images/repair-fr.png)

Pour revenir en arrière, ferme EVO et ouvre **Avancé → Réglages détaillés → Désinstallation → Quarantaine**. Sélectionne l’entrée Pulse correspondante et clique sur **Restaurer**. Restaurer le fichier peut réintroduire le conflit. Une sauvegarde modifiée ou un fichier déjà présent à la destination bloque la restauration.

### En cas de problème

- **Hz non lus :** ouvre le logiciel du casque, réveille le casque, reviens dans Pulse puis clique sur **Actualiser**. Si nécessaire, sélectionne une fréquence prise en charge dans le logiciel de ton casque.
- **Menu Cheeky absent :** clique dans la fenêtre EVO sur le bureau puis appuie sur **F8**. Vérifie **Stereo / Gaze → Eye Tracking Ready**. **Ctrl + F2** ouvre Toolkit.
- **Session interrompue :** ferme EVO puis utilise **Restaurer la session** avant de relancer. Si un essai a expiré, refais-le pour ne pas écraser des réglages plus récents.
- **Alerte antivirus :** arrête le lancement, garde la protection active et [vérifie le paquet](../PUBLICATION.md). N’ajoute pas d’exclusion.
