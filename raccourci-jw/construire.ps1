# Compile et signe le raccourci JW Broadcasting (raccourci-jw.apk).
# Il faut un JDK 11 ou plus récent dans le PATH et le SDK Android (build-tools 34.0.0 et plateforme android-34).
# Usage : .\construire.ps1 -Sdk <dossier du SDK> -Cle <fichier .jks> [-Alias raccourci]
# La clé est créée si le fichier n'existe pas. Il faut garder la même clé pour mettre à jour l'application.
param(
    [string]$Sdk = $(if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { "$env:LOCALAPPDATA\Android\Sdk" }),
    [Parameter(Mandatory)][string]$Cle,
    [string]$Alias = 'raccourci',
    [string]$MotDePasse = $env:CLE_MOT_DE_PASSE
)
if (-not $MotDePasse) { $MotDePasse = Read-Host 'Mot de passe de la clé' -MaskInput }
$env:CLE_MOT_DE_PASSE = $MotDePasse
$bt = "$Sdk\build-tools\34.0.0"; $jar = "$Sdk\platforms\android-34\android.jar"
foreach ($f in "$bt\aapt2.exe", $jar) { if (-not (Test-Path $f)) { throw "Introuvable : $f" } }
$src = "$PSScriptRoot\src"; $b = "$PSScriptRoot\build"
function Test-Etape($nom) { if ($LASTEXITCODE -ne 0) { throw "Échec : $nom" } }
New-Item -ItemType Directory -Force "$b\classes" | Out-Null
& "$bt\aapt2.exe" compile --dir "$src\res" -o "$b\res.zip"; Test-Etape 'ressources'
& "$bt\aapt2.exe" link -o "$b\app.apk" -I $jar --manifest "$src\AndroidManifest.xml" "$b\res.zip"; Test-Etape 'assemblage'
& javac -encoding UTF-8 --release 11 -classpath $jar -d "$b\classes" (Get-ChildItem "$src\java" -Recurse -Filter *.java).FullName; Test-Etape 'javac'
& java -cp "$bt\lib\d8.jar" com.android.tools.r8.D8 --min-api 26 --lib $jar --output $b (Get-ChildItem "$b\classes" -Recurse -Filter *.class).FullName; Test-Etape 'd8'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$z = [IO.Compression.ZipFile]::Open("$b\app.apk", 'Update')
[void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z, "$b\classes.dex", 'classes.dex'); $z.Dispose()
& "$bt\zipalign.exe" -f 4 "$b\app.apk" "$b\aligne.apk"; Test-Etape 'zipalign'
if (-not (Test-Path $Cle)) {
    & keytool -genkeypair -keystore $Cle -storepass:env CLE_MOT_DE_PASSE -alias $Alias -keyalg RSA -keysize 2048 -validity 10000 -dname 'CN=Raccourci JW'; Test-Etape 'clé'
}
& java -jar "$bt\lib\apksigner.jar" sign --ks $Cle --ks-key-alias $Alias --ks-pass env:CLE_MOT_DE_PASSE --out "$PSScriptRoot\raccourci-jw.apk" "$b\aligne.apk"; Test-Etape 'signature'
Write-Host "Prêt : $PSScriptRoot\raccourci-jw.apk"
