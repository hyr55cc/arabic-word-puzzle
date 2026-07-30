# Diagnoses and fixes "Release app bundle failed to strip debug symbols".
#
# That step uses the Android NDK. It fails when no NDK is installed, or when
# the version Flutter expects is not the one present. This script finds what
# is actually installed and pins the project to it.

$ErrorActionPreference = "Stop"
function Say($m, $c = "White") { Write-Host $m -ForegroundColor $c }

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$appGradle   = Join-Path $projectRoot "android\app\build.gradle"

Say ""
Say "==================================================" Cyan
Say "   Android NDK check" Cyan
Say "==================================================" Cyan
Say ""

# --- locate the Android SDK ------------------------------------------------
Say "[1/3] Locating the Android SDK..."

$sdk = $null
foreach ($candidate in @(
    $env:ANDROID_SDK_ROOT,
    $env:ANDROID_HOME,
    "$env:LOCALAPPDATA\Android\Sdk",
    "$env:ProgramFiles\Android\Sdk",
    "C:\Android\Sdk"
)) {
    if ($candidate -and (Test-Path $candidate)) { $sdk = $candidate; break }
}

# local.properties written by Flutter often has it too.
if (-not $sdk) {
    $lp = Join-Path $projectRoot "android\local.properties"
    if (Test-Path $lp) {
        $line = Get-Content $lp | Where-Object { $_ -match "^sdk\.dir=" }
        if ($line) {
            $sdk = ($line -replace "^sdk\.dir=", "") -replace "\\\\", "\"
        }
    }
}

if (-not $sdk -or -not (Test-Path $sdk)) {
    Say "  Android SDK not found." Red
    Say ""
    Say "  Install Android Studio from https://developer.android.com/studio" Yellow
    Say "  then run this file again." Yellow
    Say ""
    Read-Host "Press Enter to close"
    exit 1
}
Say "  SDK: $sdk" Green
Say ""

# --- list installed NDKs ---------------------------------------------------
Say "[2/3] Looking for installed NDK versions..."

$ndkRoot = Join-Path $sdk "ndk"
# @() مهم: بدونه يتحول العنصر الواحد إلى نص فيؤخذ منه حرف واحد بدل الاسم.
$versions = @()
if (Test-Path $ndkRoot) {
    $names = @(Get-ChildItem $ndkRoot -Directory -ErrorAction SilentlyContinue |
               Select-Object -ExpandProperty Name)
    $valid = @($names | Where-Object { $_ -match '^\d+\.\d+\.\d+' })
    $versions = @($valid | Sort-Object { [version](($_ -split '-')[0]) })
}

if (-not $versions -or $versions.Count -eq 0) {
    Say "  No NDK installed." Red
    Say ""
    Say "  Install it through Android Studio:" Yellow
    Say "    1. Open Android Studio" Yellow
    Say "    2. Settings  ->  Languages and Frameworks  ->  Android SDK" Yellow
    Say "    3. Tab: SDK Tools" Yellow
    Say "    4. Tick 'NDK (Side by side)' and 'CMake'" Yellow
    Say "    5. Apply, wait for the download, then run this file again" Yellow
    Say ""
    Say "  Alternative without Android Studio - run this in a terminal:" Gray
    Say "    `"$sdk\cmdline-tools\latest\bin\sdkmanager.bat`" `"ndk;27.0.12077973`"" Gray
    Say ""
    Read-Host "Press Enter to close"
    exit 1
}

Say "  Found:" Green
foreach ($v in $versions) { Say "    $v" Gray }
$chosen = $versions[$versions.Count - 1]
if ($chosen -isnot [string] -or $chosen.Length -lt 5) {
    Say "  Unexpected NDK name: '$chosen'. Aborting to avoid corrupting the build file." Red
    Read-Host "Press Enter to close"
    exit 1
}
Say ""
Say "  Using: $chosen" Green
Say ""

# --- pin the project to it -------------------------------------------------
Say "[3/3] Pinning the project to NDK $chosen..."

$content = Get-Content $appGradle -Raw
if ($content -match 'ndkVersion\s*=\s*"[^"]*"') {
    $content = $content -replace 'ndkVersion\s*=\s*"[^"]*"', "ndkVersion = `"$chosen`""
} else {
    $content = $content -replace 'ndkVersion\s*=\s*flutter\.ndkVersion',
                                 "ndkVersion = `"$chosen`""
}
[System.IO.File]::WriteAllText($appGradle, $content, (New-Object System.Text.UTF8Encoding($false)))

Say "  Done." Green
Say ""
Say "==================================================" Green
Say "   READY" Green
Say "==================================================" Green
Say ""
Say "NEXT: run build-release.bat" Yellow
Say ""
Read-Host "Press Enter to close"
