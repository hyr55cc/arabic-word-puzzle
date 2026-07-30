# Clean-installs a modern Flutter SDK.
#   1. Finds the current (old) Flutter and moves it aside - nothing is deleted
#   2. Downloads the official SDK zip from Google
#   3. Extracts it to C:\flutter
#   4. Cleans the user PATH and points it at the new SDK
#   5. Verifies the result
#
# Source: https://storage.googleapis.com/flutter_infra_release/  (official Google host)

$ErrorActionPreference = "Stop"

function Say($msg, $color = "White") { Write-Host $msg -ForegroundColor $color }

Say ""
Say "==================================================" Cyan
Say "   Clean install - Flutter SDK" Cyan
Say "==================================================" Cyan
Say ""

$version  = "3.44.7"
$target   = "C:\flutter"
$zipName  = "flutter_windows_$version-stable.zip"
$url      = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/$zipName"
$savePath = Join-Path "$env:USERPROFILE\Downloads" $zipName
$stamp    = Get-Date -Format "yyyyMMdd-HHmmss"

# --- Disk space check ------------------------------------------------------
$freeGB = [math]::Round((Get-PSDrive C).Free / 1GB, 1)
Say "Free space on C: $freeGB GB"
if ($freeGB -lt 6) {
    Say "  Not enough free space. Need at least 6 GB." Red
    Read-Host "Press Enter to close"
    exit 1
}
Say ""

# --- Step 1: move the old SDK aside ---------------------------------------
Say "[1/5] Checking for an existing Flutter install..."

$oldCmd = Get-Command flutter -ErrorAction SilentlyContinue
$oldRoots = New-Object System.Collections.Generic.List[string]

if ($oldCmd) {
    # ...\flutter\bin\flutter.bat  ->  ...\flutter
    $oldRoot = Split-Path (Split-Path $oldCmd.Source -Parent) -Parent
    Say "  Found on PATH: $oldRoot" Yellow
    $oldRoots.Add($oldRoot) | Out-Null
}
if ((Test-Path $target) -and (-not $oldRoots.Contains($target))) {
    Say "  Found folder: $target" Yellow
    $oldRoots.Add($target) | Out-Null
}

foreach ($root in $oldRoots) {
    $backup = "$root`_old_$stamp"
    try {
        Move-Item -Path $root -Destination $backup -Force
        Say "  Moved aside -> $backup" Green
    }
    catch {
        Say ""
        Say "  Could not move $root" Red
        Say "  $($_.Exception.Message)" Red
        Say ""
        Say "  Close any open terminals, editors or Android Studio," Yellow
        Say "  then run this file again." Yellow
        Say ""
        Read-Host "Press Enter to close"
        exit 1
    }
}
if ($oldRoots.Count -eq 0) { Say "  None found - clean machine." Green }
Say ""

# --- Step 2: download ------------------------------------------------------
Say "[2/5] Getting Flutter $version..."

$haveZip = (Test-Path $savePath) -and ((Get-Item $savePath).Length -gt 300MB)

if ($haveZip) {
    Say "  Using already-downloaded $zipName" Green
}
else {
    Say "  Downloading (about 1 GB, 5-20 minutes)..." Yellow
    Say "  $url" Gray
    try {
        $client = New-Object System.Net.WebClient
        Register-ObjectEvent -InputObject $client -EventName DownloadProgressChanged -SourceIdentifier FDL -Action {
            $mb  = [math]::Round($EventArgs.BytesReceived / 1MB, 0)
            $tot = [math]::Round($EventArgs.TotalBytesToReceive / 1MB, 0)
            Write-Progress -Activity "Downloading Flutter $using:version" `
                           -Status "$mb MB of $tot MB" -PercentComplete $EventArgs.ProgressPercentage
        } | Out-Null

        $task = $client.DownloadFileTaskAsync($url, $savePath)
        while (-not $task.IsCompleted) { Start-Sleep -Milliseconds 400 }
        if ($task.IsFaulted) { throw $task.Exception.InnerException }

        Write-Progress -Activity "Downloading" -Completed
        Unregister-Event -SourceIdentifier FDL -ErrorAction SilentlyContinue
        $client.Dispose()
    }
    catch {
        Write-Progress -Activity "Downloading" -Completed
        Say ""
        Say "  Download failed: $($_.Exception.Message)" Red
        Say "  Check your connection and run this file again." Yellow
        Say ""
        Read-Host "Press Enter to close"
        exit 1
    }

    if (-not (Test-Path $savePath) -or (Get-Item $savePath).Length -lt 300MB) {
        Say "  Downloaded file is too small - incomplete." Red
        Read-Host "Press Enter to close"
        exit 1
    }
    Say "  Downloaded." Green
}
Say ""

# --- Step 3: extract -------------------------------------------------------
Say "[3/5] Extracting to C:\flutter (2-5 minutes)..."
try {
    Expand-Archive -Path $savePath -DestinationPath "C:\" -Force
}
catch {
    Say "  Extraction failed: $($_.Exception.Message)" Red
    Read-Host "Press Enter to close"
    exit 1
}
if (-not (Test-Path "$target\bin\flutter.bat")) {
    Say "  flutter.bat not found after extraction - zip may be corrupt." Red
    Say "  Delete $savePath and run this file again." Yellow
    Read-Host "Press Enter to close"
    exit 1
}
Say "  Done." Green
Say ""

# --- Step 4: PATH ----------------------------------------------------------
Say "[4/5] Updating PATH..."

$binPath  = "$target\bin"
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($null -eq $userPath) { $userPath = "" }

# Drop any entry that points at a flutter bin folder (old or backed-up).
$kept = $userPath -split ';' | Where-Object {
    $_ -and ($_ -notmatch '(?i)flutter.*\\bin\\?$')
}
$newPath = (($kept + $binPath) -join ';')
[Environment]::SetEnvironmentVariable("Path", $newPath, "User")
$env:Path = "$binPath;$env:Path"
Say "  PATH now points at $binPath" Green
Say ""

# --- Step 5: verify --------------------------------------------------------
Say "[5/5] Verifying (first run builds a cache, ~1 minute)..."
Say ""
& "$binPath\flutter.bat" --version
Say ""

Say "==================================================" Green
Say "   DONE" Green
Say "==================================================" Green
Say ""
Say "Check the version above: Dart should be 3.6 or newer." Yellow
Say ""
Say "Your old SDK was NOT deleted. It is here:" Gray
foreach ($root in $oldRoots) { Say "  $root`_old_$stamp" Gray }
Say "Delete it yourself later if everything works." Gray
Say ""
Say "NEXT: close every Command Prompt window, then run run-game.bat" Yellow
Say ""
Read-Host "Press Enter to close"
