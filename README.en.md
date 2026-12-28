# Smart Folder

A French-language Windows x64 utility for sorting files by name, extension and last modification date. Requires Windows PowerShell 5.1 and .NET Framework 4.8. Run Demarrer.cmd from source, launch smart-folder.exe from the extracted portable ZIP, or use the Setup executable.

Choose a folder and click **Analyser** to preview. The first matching rule wins. Use *facture* for an invoice name filter and {AAAA}-{MM} for year and month. **Trier maintenant** asks for confirmation. Conflicts receive numbered names. **Annuler le dernier tri** restores the last batch, pauses automatic sorting and skips conflicting or changed files. Automatic sorting runs every 30 seconds while the app is open.

## Raptor Hub

Select **Stable** under Settings in [Raptor Hub 0.4.0-alpha.1](https://github.com/raptorzenith/Raptor-Hub/releases/tag/v0.4.0-alpha.1), then **Catalog → Install**. Enable automatic updates in Settings if desired. Close the app before updating. **Library → Uninstall** keeps user data.


The app runs independently offline. Run --version, --raptor-info or --check-health to inspect the portable executable. Setup supports --install, --restore and --uninstall followed by an optional directory. Close the app first. Settings and undo history remain in %LOCALAPPDATA%\Raptor\smart-folder after removal.

[Integration guide in French](docs/RAPTOR_HUB.md) · [Français](README.md) · [Changes](CHANGELOG.md)
