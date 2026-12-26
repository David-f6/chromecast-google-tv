# Remet l'accueil Google TV d'origine : coupe le service du nouvel accueil, puis désactive l'application.
# Avant : activer « Débogage sans fil » sur la TV. Usage : .\remettre-accueil-google.ps1
# Si plusieurs appareils sont connectés : ajouter -Serial <nom donné par "adb devices">
# Pour le retrouver ensuite : adb shell pm enable com.gathin.tvhome, puis réactiver son service dans Paramètres > Accessibilité.
param([string]$Serial)
$sel = if ($Serial) { @('-s', $Serial) } else { @() }
$svc = 'com.gathin.tvhome/.HomeKeyService'
$actuel = "$(& adb @sel shell settings get secure enabled_accessibility_services)".Trim()
if ($LASTEXITCODE -ne 0) { Write-Host 'Échec : la Chromecast ne répond pas.'; exit 1 }
$reste = @($actuel -split ':' | Where-Object { $_ -and $_ -ne 'null' -and $_ -notlike 'com.gathin.tvhome/*' }) -join ':'
if ($reste) { & adb @sel shell settings put secure enabled_accessibility_services $reste }
else { & adb @sel shell settings delete secure enabled_accessibility_services; & adb @sel shell settings put secure accessibility_enabled 0 }
& adb @sel shell pm disable-user --user 0 com.gathin.tvhome
& adb @sel shell input keyevent KEYCODE_HOME
Write-Host 'Appuie sur Accueil : Google TV doit revenir.'
