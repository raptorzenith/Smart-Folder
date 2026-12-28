# Intégrer Smart Folder

## Contrat

Smart Folder est une application de bureau de la catégorie utilities. Son identifiant permanent est smart-folder. Elle fonctionne en français sur Windows x64 avec Windows PowerShell 5.1, WinForms et .NET Framework 4.8. Elle fonctionne hors ligne sans Raptor Hub.

Le profil de découverte provisoire 1.0 lit id, name, type, category, description.fr, description.en et version dans raptor.json. Référence locale du 28 décembre 2026, Raptor-Catalog/scripts/discovery.mjs, empreinte SHA-256 0898E696A5DCF55B94036BE2ABFD63A7A3C91935FE89556C8CAE5DD2B2BBCF33. La comparaison de la fiche du Hub se fait en lecture seule.

Pour les paquets, [schéma catalogue v1](../tools/catalog-v1.schema.json) issu de Raptor-Catalog, révision Git a573248161f966d4d50bf67f492ba3df9ad519b6. Le build vérifie son empreinte et valide une enveloppe contenant la fiche générée catalog-entry.json. Elle désigne le fichier EXE portable, type portable, plateforme win-x64, canal Stable par défaut. Son URL est prévisionnelle avant publication. Le mainteneur du catalogue doit vérifier le dépôt, le tag, la taille et la provenance du binaire avant signature.

## Installation et utilisation

- Sources — lancer Demarrer.cmd. Conserver SmartFolder.ps1 et raptor.json ensemble.
- Portable — ouvrir directement SmartFolder-Portable-x64-vVERSION.exe ou extraire le ZIP puis lancer smart-folder.exe à sa racine. Le lanceur décompresse le script et son manifeste dans un répertoire temporaire dédié. Le processus PowerShell utilise la politique Bypass pour cette session seulement, sous réserve des stratégies de groupe. Aucune modification de la politique Windows persistante.
- Installation — ouvrir SmartFolder-Setup-x64-vVERSION.exe et choisir un dossier dédié. Le chemin proposé est %LOCALAPPDATA%\Programs\Raptor\Smart-Folder. Aucun raccourci ni service. Conserver le programme Setup pour la maintenance.

Commandes depuis PowerShell, avec le nom du Setup adapté à la version téléchargée.

~~~powershell
$setup = '.\SmartFolder-Setup-x64-v1.0.0.exe'
& $setup --install
& $setup --install "D:\Applications\Smart Folder"
& "$env:LOCALAPPDATA\Programs\Raptor\Smart-Folder\smart-folder.exe" --version
~~~

Chaque opération de maintenance accepte le même chemin facultatif. En son absence, elle cible le dossier par défaut. Choisir toujours le même chemin pour éviter plusieurs copies. Le fichier .smart-folder-install et le programme smart-folder.exe identifient le dossier géré.

| Option du programme | Résultat |
|---|---|
| --help | Commandes disponibles |
| --version | Version SemVer |
| --raptor-info | Manifeste JSON UTF-8 |
| --check-health | Chargement du manifeste et de WinForms, contrôle de base des préférences |
| --open-data-folder | Ouvre les données dans l’Explorateur |
| --self-test | Test isolé du tri dans la version EXE |

Codes de retour du lanceur et du Setup — 0 succès, 1 erreur, 2 arguments invalides ou annulation, 3 instance active, 4 dossier sans marqueur compatible. Demarrer.cmd accepte les cinq premières options. Aucun serveur réseau.

## Mise à jour et restauration

Lire --version et comparer avec SemVer sur le même canal. Ne pas promouvoir une préversion en stable. Demander à l’utilisateur de fermer le logiciel avant maintenance. Le Setup refuse une instance EXE active dans la même session. Les lancements directs du script ne sont pas détectés. Aucun arrêt forcé ni mise à jour en arrière-plan.

Relancer le nouveau Setup avec --install pour mettre à jour ou réparer. Il teste le binaire avant et après remplacement, sauvegarde la copie précédente dans smart-folder.exe.previous et la restaure en cas d’échec du contrôle final. Utiliser --restore avec le même chemin pour revenir à la copie précédente. Pour une version portable, conserver l’ancien dossier, extraire le nouveau à côté, contrôler --check-health et remettre l’ancien dossier si nécessaire.

--uninstall retire le binaire géré, sa copie précédente et le marqueur. Pour une version portable, retirer uniquement les fichiers du programme. Les données restent disponibles. Toute suppression de données exige un accord explicite.

## Données

Sous %LOCALAPPDATA%\Raptor\smart-folder, config\preferences.json contient les règles et le dernier chemin, data\dernier-tri.json le dernier lot. backups est réservé aux sauvegardes manuelles. Aucun journal distant. Avant migration, sauvegarder les deux fichiers. Au premier lancement, placer l’EXE dans le dossier historique ou lancer Demarrer.cmd depuis celui-ci. Les deux anciens JSON adjacents sont copiés si absents de la destination. Les originaux restent intacts. migration-v1.done évite de réimporter un historique annulé. En cas d’erreur, fermer le programme et restaurer les JSON depuis une sauvegarde. Les documents triés restent à leur emplacement.

## Publication

Depuis Windows x64 avec PowerShell 7.5 ou supérieur et le compilateur C# du Framework, modifier version dans raptor.json, ajouter la section correspondante dans CHANGELOG.md puis exécuter pwsh -File tools/build.ps1 -Sync. Le script synchronise les noms, le tag attendu et le canal. Contrôler les changements avant le commit. Le workflow valide main et les demandes de fusion. Un tag vMAJEUR.MINEUR.CORRECTIF éventuellement suivi de -beta.N, -alpha.N ou -nightly.N déclenche la publication vérifiée. Le catalogue peut lire raptor.json et catalog-entry.json dans les ressources de la release.

Vérifier SHA256SUMS.txt avec Get-FileHash avant exécution. Le manifeste, la fiche catalogue, les notes et les trois paquets sont couverts. Une somme de contrôle ne certifie pas l’auteur. Aucun certificat Authenticode n’est fourni. Vérifier la provenance sur GitHub.

## Gestion depuis le Hub

Dans [Raptor Hub 0.4.0-alpha.1](https://github.com/raptorzenith/Raptor-Hub/releases/tag/v0.4.0-alpha.1), choisir le canal **Stable** dans Paramètres, puis **Catalogue → Installer**. Activer les mises à jour automatiques dans Paramètres si souhaité. Fermer le logiciel avant de le mettre à jour. **Bibliothèque → Désinstaller** conserve les données personnelles.

Le catalogue signé de révision 2 autorise l’exécutable portable. Le Hub ne prend pas le contrôle des copies installées séparément.
