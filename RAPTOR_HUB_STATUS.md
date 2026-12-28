# smart-folder — 2026-12-27

Contrat provisoire 1.0. Fiche du projet testée dans le répertoire embarqué. Vérification du cycle installation, réparation, mise à jour et désinstallation via le Hub encore nécessaire.

## 2026-12-28 — 1.0.0

Compatibilité partielle. La fiche smart-folder correspond à la découverte 1.0 du Hub local. Le [contrat épinglé](docs/RAPTOR_HUB.md#contrat) valide la structure catalogue v1 de la fiche EXE. Le contrôle local de découverte a validé 10 manifestes et 8 fiches.

- Vérifié hors Hub sous Windows x64 dans un profil temporaire — compilation, ZIP, coordonnées du manifeste, empreintes SHA-256, lecture de version, ouverture WinForms, migration des deux fichiers JSON historiques, tri et annulation, collision, refus de maintenance pendant le lancement, réinstallation de la même version, sauvegarde et restauration, désinstallation et conservation des préférences, rejet du JSON corrompu.
- Hors périmètre — service, réseau permanent, base de données, installation système et traduction de l’interface.
- À vérifier — mise à niveau entre deux versions publiées, signature Authenticode, exécution GitHub Actions et cycle réel depuis le Hub. Le Hub doit approuver la source GitHub Smart-Folder et le catalogue doit authentifier la fiche avant distribution. Ne pas importer automatiquement la fiche de développement.

## Vérification du 28 décembre 2026

Manifeste conforme au [schéma 1.0](https://github.com/raptorzenith/Raptor-Catalog/blob/fa47584d04c9ca09965f6d0bf7e791e64b98ffaf/schemas/raptor.schema.json). Les tests du Hub couvrent la lecture du répertoire local et sa séparation des paquets signés. La conformité du manifeste ne valide pas les opérations d’installation et de mise à jour depuis le Hub.

## Intégration vérifiée avec le Hub 0.4.0-alpha.1

Canal Stable, catalogue signé de révision 2. Téléchargement public, contrôle SHA-256, installation en dossier isolé, lancement --version et désinstallation réussis. Mise à jour automatique vérifiée avec une ancienne version simulée et téléchargement réel. Une migration entre deux releases distinctes reste à tester. Ce résultat remplace les limites de découverte antérieures.
