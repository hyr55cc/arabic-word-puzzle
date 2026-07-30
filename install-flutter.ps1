# Installs Flutter on Windows.
#   1. Downloads the official SDK zip from Google (if not already present)
#   2. Extracts it to C:\flutter
#   3. Adds C:\flutter\bin to the user PATH
#
# Source: https://storage.googleapis.com/flutter_infra_release/  (official Google host)

$ErrorActionPreference = "Stop"

function Say($msg, $color = "White") { Write-Host $msg -ForegroundColor $color }

Say ""
Say "============================================" Cyan
Say "   Flutter installer" Cyan
Say "============================================" Cyan
Say ""

$target    = "C:\flutter"
$version   = "3.44.7"
$zipName   = "flutter_windows_$version-stable.zip"
$baseUrl   = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows"
$url       = "$baseUrl/$zipName"
$saveDir   = "$env:USERPROFILE\Downloads"
$savePath  = Join-Path $saveDir $zipName

# --- Already installed? ----------------------------------------------------
if (Test-Path "$target\bin\flutter.bat") {
    Say "Flutter already found at $target - skipping download and extraction." Yellow
    Say ""
}
else {

    # --- Step 1: find an existing zip, or download it -----------------------
    Say "[1/3] Locating the Flutter SDK..."

    $searchDirs = @(
        "$env:USERPROFILE\Downloads",
        "$env:USERPROFILE\Desktop",
        "$env:USERPROFILE\Documents",
        "$env:USERPROFILE"
    )

    $zip = $null
    foreach ($dir in $searchDirs) {
        if (Test-Path $dir) {
            $found = Get-ChildItem -Path $dir -Filter "flutter_windows*.zip" -ErrorAction SilentlyContinue |
                     Where-Object { $_.Length -gt 300MB } |
                     Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($found) { $zip = $found; break }
        }
    }

    if ($zip) {
        $sizeGB = [math]::Round($zip.Length / 1GB, 2)
        Say "  Found existing file: $($zip.Name)  ($sizeGB GB)" Green
        Say ""
    }
    else {
        Say "  No local copy found. Downloading from Google..." Yellow
        Say "  $url" Gray
        Say "  About 1 GB. This can take 5-20 minutes." Yellow
        Say ""

        # Faster than Invoke-WebRequest for large files.
        $ProgressPreference = 'SilentlyContinue'
        try {
            $client = New-Object System.Net.WebClient

            Register-ObjectEvent -InputObject $client -EventName DownloadProgressChanged -SourceIdentifier WebDL -Action {
                $pct = $EventArgs.ProgressPercentage
                $mb  = [math]::Round($EventArgs.BytesReceived / 1MB, 0)
                $tot = [math]::Round($EventArgs.TotalBytesToReceive / 1MB, 0)
                Write-Progress -Activity "Downloading Flutter SDK" `
                               -Status "$mb MB of $tot MB" -PercentComplete $pct
            } | Out-Null

            $task = $client.DownloadFileTaskAsync($url, $savePath)
            while (-not $task.IsCompleted) { Start-Sleep -Milliseconds 400 }
            if ($task.IsFaulted) { throw $task.Exception.InnerException }

            Write-Progress -Activity "Downloading Flutter SDK" -Completed
            Unregister-Event -SourceIdentifier WebDL -ErrorAction SilentlyContinue
            $client.Dispose()
        }
        catch {
            Write-Progress -Activity "Downloading Flutter SDK" -Completed
            Say ""
            Say "  Download failed: $($_.Exception.Message)" Red
            Say ""
            Say "  Download it manually instead, from:" Yellow
            Say "  https://docs.flutter.dev/install/manual" Cyan
            Say "  Save it in your Downloads folder, then run this file again." Yellow
            Say ""
            Read-Host "Press Enter to close"
            exit 1
        }

        if (-not (Test-Path $savePath) -or (Get-Item $savePath).Length -lt 300MB) {
            Say ""
            Say "  The downloaded file is too small - download was incomplete." Red
            Say "  Check your internet connection and run this file again." Yellow
            Say ""
            Read-Host "Press Enter to close"
            exit 1
        }

        $zip = Get-Item $savePath
        $sizeGB = [math]::Round($zip.Length / 1GB, 2)
        Say "  Downloaded: $($zip.Name)  ($sizeGB GB)" Green
        Say ""
    }

    # --- Step 2: extract ---------------------------------------------------
    Say "[2/3] Extracting to C:\flutter (2-5 minutes, please wait)..."
    try {
        Expand-Archive -Path $zip.FullName -DestinationPath "C:\" -Force
    }
    catch {
        Say ""
        Say "  Extraction failed: $($_.Exception.Message)" Red
        Say "  Try right-clicking this file and choosing 'Run as administrator'." Yellow
        Say ""
        Read-Host "Press Enter to close"
        exit 1
    }

    if (-not (Test-Path "$target\bin\flutter.bat")) {
        Say ""
        Say "  Extracted, but $target\bin\flutter.bat was not found." Red
        Say "  The zip may be corrupted. Delete it and run this file again." Yellow
        Say ""
        Read-Host "Press Enter to close"
        exit 1
    }
    Say "  Done." Green
    Say ""
}

# --- Step 3: PATH ----------------------------------------------------------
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
Say "   SUCCESS - Flutter is installed." Green
Say "============================================" Green
Say ""
Say "NEXT: close every open Command Prompt window," Yellow
Say "then double-click  run-game.bat  in this folder." Yellow
Say ""
Read-Host "Press Enter to close"
