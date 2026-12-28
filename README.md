# Smart Folder

Double-cliquez sur Demarrer.cmd sous Windows. Choisissez un dossier, ajustez les règles puis cliquez sur Analyser. Trier maintenant recalcule la liste et demande confirmation. Les fichiers sont déplacés dans des sous-dossiers. Aucun fichier existant ne sera remplacé.

Les règles sont évaluées de haut en bas. Modifiez la première ligne pour placer une règle spécifique avant une catégorie générale. Pour supprimer une ligne, sélectionnez son en-tête puis appuyez sur Suppr.

- Extensions séparées par des virgules ou * pour toutes.
- Nom complet avec extension. * représente zéro ou plusieurs caractères et ? un caractère.
- Âge en jours complets depuis la dernière modification. 0 accepte les fichiers récents.
- Sous-dossier simple. {AAAA} et {MM} utilisent la date de modification.

Exemple : pdf | *facture* | 7 | Factures {AAAA}-{MM}

Les analyses enregistrent les règles et le chemin dans preferences.json. Le tri automatique fonctionne uniquement pendant la session et ignore les fichiers créés ou modifiés depuis moins de 30 secondes. Décochez la case pour modifier les règles.

Seuls les fichiers directement dans le dossier choisi sont traités. Les fichiers cachés, liens, téléchargements temporaires courants et fichiers sans règle restent en place. Annuler le dernier tri restaure le dernier lot déplacé, même après redémarrage. Chaque nouveau tri avec déplacements remplace cet historique. Le mode automatique est arrêté lors de la restauration. Les fichiers modifiés ou en conflit restent en place et une nouvelle tentative est possible. Les sous-dossiers vides sont conservés.

Test local sur fichiers temporaires : powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\SmartFolder.ps1 -Test


## Raptor Hub

Compatibilité partielle avec la découverte 1.0. Le tri reste autonome. Sous Windows x64, lancez smart-folder.exe dans le ZIP extrait, ou ouvrez le Setup pour choisir une installation par utilisateur. Windows PowerShell 5.1 et .NET Framework 4.8 sont nécessaires. Les paramètres et le dernier tri sont conservés dans %LOCALAPPDATA%\Raptor\smart-folder.

[Guide technique](docs/RAPTOR_HUB.md) · [English](README.en.md) · [Historique](CHANGELOG.md)

![Aperçu de tri sur trois fichiers de test](assets/raptor/screenshots/tri.png)
