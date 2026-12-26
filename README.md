# Chromecast avec Google TV : nettoyage et nouvel accueil

Configuration appliquée à une Chromecast HD (Android TV 14, build UTTA.260813.002) :

- 12 applications de télémétrie, de publicité ou préinstallées sont désactivées, sans rien désinstaller ;
- un accueil épuré, inspiré de l'Apple TV, remplace celui de Google, et le Cast depuis le téléphone continue de marcher ;
- un raccourci « JW Broadcasting » ouvre les vidéos de jw.org dans le navigateur BrowseHere.

La méthode vient de [CleanYourTV](https://github.com/Gathin23/cleanyourtv) (licence MIT), présentée dans [cet article d'IT-Connect](https://www.it-connect.fr/cleanyourtv-nettoyer-box-android-tv/).

## Aperçu

L'accueil au démarrage :

![Accueil avec la rangée principale de cinq applications](captures/accueil.png)

La grille d'applications, plus bas :

![Grille des applications sous la rangée principale](captures/grille.png)

## Contenu

| Dossier | Rôle |
|---|---|
| `scripts/` | Désactiver les 12 applications (`desactiver.ps1`), les réactiver (`restaurer.ps1`), remettre l'accueil de Google (`remettre-accueil-google.ps1`) |
| `raccourci-jw/` | Code du raccourci et script de compilation (`construire.ps1`) |
| `accueil/` | Réglages de l'accueil CleanYourTV, sous forme de patch |

## Se connecter à la Chromecast

1. Installer ADB sur le PC : `winget install Google.PlatformTools`.
2. Sur la TV, dans Paramètres > Système > À propos, appuyer 7 fois sur la ligne « Build ».
3. Dans les Options pour les développeurs, activer « Débogage USB » et « Débogage sans fil ».
4. Choisir « Associer l'appareil avec un code d'association », puis lancer `adb pair <ip>:<port>` avec le code affiché.
5. Lancer `adb connect <ip>:<port>` avec le port de l'écran « Débogage sans fil », différent de celui de l'association.

Une fois les modifications terminées, révoquer les autorisations et désactiver les deux débogages.

## Installer l'accueil

```powershell
git clone https://github.com/Gathin23/cleanyourtv
cd cleanyourtv
git checkout 3fec8ad83ab18090aa54b6e74e224f738ab8a088
git apply ..\accueil\config.patch
cd launcher
.\gradlew.bat assembleRelease
adb install -r app\build\outputs\apk\release\app-release.apk
adb shell am start -n com.gathin.tvhome/.MainActivity
adb shell settings put secure enabled_accessibility_services com.gathin.tvhome/.HomeKeyService
adb shell settings put secure accessibility_enabled 1
```

Ces commandes se lancent depuis la racine de ce dépôt. La compilation demande un JDK 17 et le SDK Android 34. La commande `enabled_accessibility_services` remplace la liste existante : si un autre service d'accessibilité est actif, il faut l'ajouter à la suite, séparé par `:`.

À savoir :

- L'accueil de Google et `com.google.android.tungsten.setupwraith` restent actifs : le Cast en dépend.
- Un « Forcer l'arrêt » de l'accueil coupe son service. Pour le remettre : Paramètres > Système > Accessibilité > « Bouton Accueil ».
- L'ordre des applications de la grille est enregistré sur la TV, pas dans ce dépôt.

## Compiler le raccourci

```powershell
.\raccourci-jw\construire.ps1 -Sdk <dossier du SDK> -Cle <fichier .jks>
adb install -r raccourci-jw\raccourci-jw.apk
```

La clé de signature n'est pas dans ce dépôt. Sans la clé d'origine, il faut désinstaller le raccourci avant d'installer une nouvelle version.

## SmartTube

SmartTube a été installée depuis [F-Droid](https://f-droid.org/packages/app.smarttube.fdroid/). Elle ne se met pas à jour toute seule avec cette méthode : il faut reprendre l'APK sur F-Droid.
