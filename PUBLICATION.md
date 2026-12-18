# ACE VR Pulse 4.3.0 · Vérification / Verification

**ZIP Windows x64** · `ACE-VR-Pulse-4.3.0-win-x64.zip` · **5 653 758 octets**

SHA-256 : `57c7d4879028f274a5e7f01700d8b86cc85969b410c14f8fc842fab09c2e9d23`

Empreinte SHA-256 de la clé publique RSA (DER SubjectPublicKeyInfo) :
`5139637f6e8b416abb0c66cfba0e56650953d15dfc29e3874ce8556f52467296`

## Avant de lancer

Depuis la [publication officielle](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v4.3.0), télécharger dans le même dossier le ZIP Windows, `SHA256SUMS.txt` et `SHA256SUMS.txt.sig`. Prendre le [vérificateur PowerShell](Verify-Pulse.ps1) depuis le dépôt officiel, pas depuis une archive non vérifiée. Le script est lisible, ne télécharge rien et contient la clé publique.

```powershell
.\Verify-Pulse.ps1 -Folder .
```

Si l’exécution des scripts est restreinte, **ne pas désactiver la protection Windows**. Contrôle simple de l’empreinte à comparer à celle de cette page :

```powershell
Get-FileHash -LiteralPath .\ACE-VR-Pulse-4.3.0-win-x64.zip -Algorithm SHA256
```

Alternative avec OpenSSL et la [clé publique](Pulse-public.pem) :

```text
openssl dgst -sha256 -verify Pulse-public.pem -signature SHA256SUMS.txt.sig SHA256SUMS.txt
```

Vérifier ensuite que l’empreinte du ZIP correspond à celle du fichier signé. La signature est détachée, **ce n’est pas une signature Authenticode**. Windows peut indiquer « éditeur inconnu ». Ne pas exécuter un archiveur ou un programme tiers pour contourner un avertissement.

## Périmètre

- L’application Windows contient le moteur de calcul et les classes de traitement compilés, ainsi que l’interface et la logique de coordination PowerShell embarquées. Le dépôt ne contient pas les sources de développement de Pulse 4.3. Cette distribution n’est pas indécompilable.
- À chaque démarrage, l’application compare le manifeste externe au manifeste intégré, puis vérifie la taille et l’empreinte des fichiers attendus. La signature du ZIP sert à vérifier également le lanceur. Ces contrôles ne protègent pas contre le remplacement simultané de toutes les références de confiance.
- L’archive est créée à partir d’une liste de fichiers sélectionnés. Elle ne contient ni profils de joueurs, ni sauvegardes, export de registre, capture de test, journal, historique d’apprentissage, clé privée, identifiant Steam, fichiers du jeu ou DLL NVIDIA de remplacement. Le modèle Cheeky n’embarque pas la calibration apprise du poste de préparation.
- Les modules optionnels et leurs licences sont décrits dans [les notices](THIRD_PARTY_NOTICES.md). Les outils historiques ne sont pas un moyen de contourner le contrôle de version.
- Version précédente : [3.3.3](https://github.com/IzzeddineBENAISSA/ACE_VR_Kit/releases/tag/v3.3.3). Ne pas extraire cette version par-dessus Pulse.

## English

Download the Windows ZIP, checksum list and detached signature from the official release. Use the verifier from this repository or verify the signature with OpenSSL and compare the ZIP digest. The signature covers the checksum list, not an Authenticode publisher identity. Pulse checks its packaged runtime files against a manifest embedded in the launcher. A modified launcher would not be a trusted verifier: check the ZIP before running it.

This is a Windows binary distribution. The original Pulse source tree, personal data and developer machine backups are not included. Historical releases and third-party software retain their original terms. No guarantee of FPS, compatibility or absolute tamper resistance is implied.
