# Installs Flutter on Windows: extracts the downloaded SDK zip to C:\flutter
# and adds C:\flutter\bin to the user PATH.

$ErrorActionPreference = "Stop"

function Say($msg, $color = "White") { Write-Host $msg -ForegroundColor $color }

Say ""
Say "============================================" Cyan
Say "   Flutter installer" Cyan
Say "============================================" Cyan
Say ""

$target = "C:\flutter"

# --- Step 1: already installed? -------------------------------------------
if (Test-Path "$target\bin\flutter.bat") {
    Say "Flutter already found at $target - skipping extraction." Yellow
}
else {
    # --- Step 2: locate the downloaded zip --------------------------------
    Say "[1/3] Looking for the Flutter zip file..."

    $searchDirs = @(
        "$env:USERPROFILE\Downloads",
        "$env:USERPROFILE\Desktop",
        "$env:USERPROFILE"
    )

    $zip = $null
    foreach ($dir in $searchDirs) {
        if (Test-Path $dir) {
            $found = Get-ChildItem -Path $dir -Filter "flutter_windows*.zip" -ErrorAction SilentlyContinue |
                     Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($found) { $zip = $found; break }
        }
    }

    if (-not $zip) {
        Say ""
        Say "  Could not find a file named flutter_windows*.zip" Red
        Say ""
        Say "  Please download it first from:" Yellow
        Say "  https://docs.flutter.dev/get-started/install/windows" Yellow
        Say ""
        Say "  Leave it in your Downloads folder, then run this file again." Yellow
        Say ""
        Read-Host "Press Enter to close"
        exit 1
    }

    Say "  Found: $($zip.FullName)" Green
    Say ""

    # --- Step 3: extract --------------------------------------------------
    Say "[2/3] Extracting to C:\flutter (this takes 2-5 minutes)..."
    try {
        Expand-Archive -Path $zip.FullName -DestinationPath "C:\" -Force
    }
    catch {
        Say ""
        Say "  Extraction failed: $($_.Exception.Message)" Red
        Say "  Try running this file as Administrator (right-click > Run as administrator)." Yellow
        Say ""
        Read-Host "Press Enter to close"
        exit 1
    }

    if (-not (Test-Path "$target\bin\flutter.bat")) {
        Say ""
        Say "  Extracted, but $target\bin\flutter.bat was not found." Red
        Say "  The zip may be incomplete. Re-download it and try again." Yellow
        Say ""
        Read-Host "Press Enter to close"
        exit 1
    }
    Say "  Done." Green
    Say ""
}

# --- Step 4: PATH ----------------------------------------------------------
Say "[3/3] Adding C:\flutter\bin to your PATH..."

$binPath = "$target\bin"
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($null -eq $userPath) { $userPath = "" }

if ($userPath -split ';' -contains $binPath) {
    Say "  Already in PATH." Green
}
else {
    $newPath = if ($userPath.TrimEnd(';') -eq "") { $binPath }
               else { $userPath.TrimEnd(';') + ";" + $binPath }
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
    Say "  Added." Green
}

Say ""
Say "============================================" Green
Say "   Flutter is installed." Green
Say "============================================" Green
Say ""
Say "IMPORTANT: close every open Command Prompt window." Yellow
Say "Then run:  " -NoNewline
Say "shghl-all3ba.bat  (the run-game file)" Cyan
Say ""
Read-Host "Press Enter to close"
