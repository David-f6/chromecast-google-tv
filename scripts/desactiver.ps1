# Désactive sur la Chromecast les applications listées dans a-desactiver.txt (rien n'est désinstallé).
# Avant : activer « Débogage sans fil » sur la TV et associer le PC. Usage : .\desactiver.ps1
# Si plusieurs appareils sont connectés : .\desactiver.ps1 -Serial <nom donné par "adb devices">
param([string]$Serial)
$sel = if ($Serial) { @('-s', $Serial) } else { @() }
$liste = Get-Content "$PSScriptRoot\a-desactiver.txt" | Where-Object { $_.Trim() }
foreach ($p in $liste) { & adb @sel shell pm disable-user --user 0 $p }
$off = & adb @sel shell pm list packages -d --user 0
if ($LASTEXITCODE -ne 0) { Write-Host 'Échec : la Chromecast ne répond pas.'; exit 1 }
$reste = $liste | Where-Object { $off -notcontains "package:$_" }
if ($reste) { Write-Host "Encore actives : $($reste -join ', ')" } else { Write-Host 'Tout est désactivé.' }
