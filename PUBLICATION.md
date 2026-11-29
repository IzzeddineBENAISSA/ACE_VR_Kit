# Contrôle de publication — ACE VR Kit 3.3.3

Le dépôt public contient les scripts et modèles de la version 3.3.3 du 2 novembre 2026.
L’archive complète est distribuée séparément dans Releases.

## Nettoyage avant publication

- Exclusion des sauvegardes locales et exports historiques du registre (`_backups/`, `7_Notes/backups/`).
- Aucun profil utilisateur, journal d’exécution, capture, dump mémoire ou fichier d’identification Windows ajouté.
- Suppression des références au nom d’utilisateur de la machine de développement dans trois fichiers texte ; pas de modification fonctionnelle des scripts.
- Utilisation de l’adresse GitHub `noreply` pour le commit initial : aucune adresse personnelle dans son auteur.
- Nouvelle histoire Git indépendante du dossier parent : aucun fichier des autres projets n’est importé.
- Conservation des modèles de registre RTX : valeurs de réglage génériques, sans SID ni chemin de compte utilisateur.
- Conservation à l’identique des binaires du kit d’origine : aucune DLL signée n’est modifiée.

Le contrôle porte sur les fichiers publiés et les chaînes lisibles des binaires. Les chemins de compilation et certificats publics des éditeurs tiers ne sont pas des données de l’utilisateur du kit et restent inchangés.
La détection automatique de secrets et les contrôles complémentaires ne constituent pas une garantie absolue d’absence de toute donnée sensible.

## Limites de version

La publication ne met pas à niveau le moteur de novembre vers une version d’ACE plus récente.
Le contrôle de compatibilité QuadView par empreinte de l’exécutable ACE reste actif.
Les tests automatiques ne prouvent pas le rendu ou les performances sur chaque casque.

Les licences existantes sont conservées. Rendre le dépôt public ne change pas les licences des composants tiers.

## Vérifications de cette publication

- Gitleaks 8.30.1 : aucune fuite détectée dans les sources et les fichiers du paquet.
- Analyse complémentaire des chaînes ASCII et UTF-16 des binaires pour les identifiants locaux, secrets usuels et SID personnels.
- Analyse syntaxique de tous les scripts PowerShell réussie.
- Cinq suites automatiques réussies : QuadView, protections, anciennes sauvegardes, relais d’élévation et interface WPF. Tests sur fichiers/registre temporaires et faux jeu ; aucun lancement du jeu installé.
- Les binaires requis sont distribués dans Releases plutôt que dans l’historique Git.
