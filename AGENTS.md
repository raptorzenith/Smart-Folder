# Smart Folder et Raptor Hub

Conserver l’identifiant smart-folder, le fonctionnement hors ligne et les données utilisateur. Suivre [le contrat de découverte 1.0 et le schéma catalogue v1 épinglé](docs/RAPTOR_HUB.md#contrat). Vérifier les évolutions officielles avant publication. Maintenir raptor.json, les deux README, le changelog et RAPTOR_HUB_STATUS.md. Lancer pwsh -File tools/build.ps1 avant publication. Ne pas modifier le Hub ou le catalogue.

Valider raptor.json contre le [schéma RAPTOR 1.0 vérifié](https://github.com/raptorzenith/Raptor-Catalog/blob/fa47584d04c9ca09965f6d0bf7e791e64b98ffaf/schemas/raptor.schema.json). Lors d’une migration, vérifier le schéma publié et mettre à jour cette référence et les tests.
