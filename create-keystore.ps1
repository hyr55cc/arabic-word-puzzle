# Creates the release signing key for Google Play and wires it into the project.
#
# The keystore and its passwords stay on this machine only. They are never
# committed to Git (see .gitignore).

$ErrorActionPreference = "Stop"
function Say($m, $c = "White") { Write-Host $m -ForegroundColor $c }

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$keyDir      = Join-Path $projectRoot "android"
$keystore    = Join-Path $keyDir "upload-keystore.jks"
$propsFile   = Join-Path $keyDir "key.properties"

Say ""
Say "==================================================" Cyan
Say "   Create release signing key" Cyan
Say "==================================================" Cyan
Say ""

if (Test-Path $keystore) {
    Say "A keystore already exists at:" Yellow
    Say "  $keystore" Yellow
    Say ""
    Say "Creating a new one would make it IMPOSSIBLE to update an app" Red
    Say "already published with the old key. Nothing was changed." Red
    Say ""
    Read-Host "Press Enter to close"
    exit 0
}

# --- find keytool ----------------------------------------------------------
Say "[1/4] Looking for keytool (ships with Java)..."

$keytool = $null
$candidates = @()

$cmd = Get-Command keytool -ErrorAction SilentlyContinue
if ($cmd) { $candidates += $cmd.Source }

$searchRoots = @(
    "$env:ProgramFiles\Android\Android Studio\jbr\bin",
    "$env:ProgramFiles\Android\Android Studio\jre\bin",
    "$env:LOCALAPPDATA\Programs\Android Studio\jbr\bin",
    "$env:ProgramFiles\Java",
    "$env:ProgramFiles\Eclipse Adoptium",
    "$env:ProgramFiles\Microsoft\jdk"
)
foreach ($root in $searchRoots) {
    if (Test-Path $root) {
        $hit = Get-ChildItem -Path $root -Filter "keytool.exe" -Recurse -ErrorAction SilentlyContinue |
               Select-Object -First 1
        if ($hit) { $candidates += $hit.FullName }
    }
}

foreach ($c in $candidates) {
    if ($c -and (Test-Path $c)) { $keytool = $c; break }
}

if (-not $keytool) {
    Say ""
    Say "  keytool not found." Red
    Say ""
    Say "  It ships with Java. Install Android Studio from" Yellow
    Say "  https://developer.android.com/studio" Cyan
    Say "  or a JDK from https://adoptium.net" Cyan
    Say "  then run this file again." Yellow
    Say ""
    Read-Host "Press Enter to close"
    exit 1
}
Say "  Found: $keytool" Green
Say ""

# --- collect details -------------------------------------------------------
Say "[2/4] A few details for the certificate."
Say "  (Press Enter to accept the value in brackets.)" Gray
Say ""

$name = Read-Host "  Your name or company [hith]"
if (-not $name) { $name = "hith" }
$name = $name -replace '[,=+<>#;\\"]', ' '

$country = Read-Host "  Country code, 2 letters [SA]"
if (-not $country) { $country = "SA" }

Say ""
Say "  Now choose a password for the key." Yellow
Say "  At least 6 characters. Nothing appears as you type - that is normal." Gray
Say "  WRITE IT DOWN. It cannot be recovered." Red
Say ""

$pass1 = Read-Host "  Password" -AsSecureString
$pass2 = Read-Host "  Repeat password" -AsSecureString

$p1 = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($pass1))
$p2 = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($pass2))

if ($p1 -ne $p2) {
    Say ""
    Say "  Passwords do not match. Nothing was created." Red
    Read-Host "Press Enter to close"
    exit 1
}
if ($p1.Length -lt 6) {
    Say ""
    Say "  Password too short (minimum 6 characters)." Red
    Read-Host "Press Enter to close"
    exit 1
}
Say ""

# --- generate --------------------------------------------------------------
Say "[3/4] Generating the key (valid for 100 years)..."

$dname = "CN=$name, OU=Mobile, O=$name, L=Unknown, ST=Unknown, C=$country"

# keytool writes normal progress text to stderr. PowerShell would otherwise
# treat that as a terminating error, so relax the preference just for this call
# and judge success by whether the file appeared.
$prevEAP = $ErrorActionPreference
$ErrorActionPreference = "Continue"

$keytoolOutput = & $keytool -genkeypair `
    -keystore  $keystore `
    -storetype JKS `
    -keyalg    RSA `
    -keysize   2048 `
    -validity  36500 `
    -alias     upload `
    -storepass $p1 `
    -keypass   $p1 `
    -dname     $dname 2>&1

$ErrorActionPreference = $prevEAP

if (-not (Test-Path $keystore)) {
    Say ""
    Say "  Key generation failed. keytool said:" Red
    Say ""
    $keytoolOutput | ForEach-Object { Say "    $_" Gray }
    Say ""
    Read-Host "Press Enter to close"
    exit 1
}

$sizeKB = [math]::Round((Get-Item $keystore).Length / 1KB, 1)
Say "  Created: $keystore  ($sizeKB KB)" Green
Say ""

# --- write key.properties --------------------------------------------------
Say "[4/4] Writing android/key.properties..."

$lines = @(
    "storePassword=$p1",
    "keyPassword=$p1",
    "keyAlias=upload",
    "storeFile=upload-keystore.jks"
)
# UTF8 في PowerShell يضيف علامة BOM تكسر قراءة أول سطر في Java،
# لذا نكتب الملف بترميز UTF-8 بلا BOM.
[System.IO.File]::WriteAllLines(
    $propsFile, $lines, (New-Object System.Text.UTF8Encoding($false)))

Say "  Done." Green
Say ""

Say "==================================================" Green
Say "   SUCCESS" Green
Say "==================================================" Green
Say ""
Say "!!! BACK THESE UP NOW !!!" Red
Say ""
Say "  $keystore" Cyan
Say "  $propsFile" Cyan
Say ""
Say "Copy both to a USB drive or cloud storage." Yellow
Say "If you lose them you can NEVER update your app on Google" Red
Say "Play again - you would have to publish it as a new app" Red
Say "and lose all users, reviews and rankings." Red
Say ""
Say "Neither file goes to GitHub - both are in .gitignore." Gray
Say ""
Say "NEXT: run build-release.bat" Yellow
Say ""
Read-Host "Press Enter to close"
