# Fixes "Could not connect to Kotlin compile daemon".
#
# The failing compilation happens inside Flutter's own Gradle plugin, which is a
# separate included build and ignores the project's gradle.properties. The fix
# has to go in the USER-level Gradle config, which every build reads.

$ErrorActionPreference = "Stop"
function Say($m, $c = "White") { Write-Host $m -ForegroundColor $c }

Say ""
Say "==================================================" Cyan
Say "   Fix Kotlin compile daemon" Cyan
Say "==================================================" Cyan
Say ""

# --- 1. stop leftover processes -------------------------------------------
Say "[1/4] Stopping leftover Java/Gradle processes..."
foreach ($n in @("java", "kotlin-daemon", "adb")) {
    Get-Process -Name $n -ErrorAction SilentlyContinue |
        Stop-Process -Force -ErrorAction SilentlyContinue
}
Start-Sleep -Seconds 2
Say "  Done." Green
Say ""

# --- 2. show available memory ---------------------------------------------
$freeMB = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1KB, 0)
$totalMB = [math]::Round((Get-CimInstance Win32_OperatingSystem).TotalVisibleMemorySize / 1KB, 0)
Say "[2/4] Memory: $freeMB MB free of $totalMB MB total"
if ($freeMB -lt 2000) {
    Say "  Low on free memory. Close Chrome and other apps before building." Yellow
}
Say ""

# --- 3. write user-level gradle.properties --------------------------------
Say "[3/4] Writing user-level Gradle settings..."

$gradleHome = Join-Path $env:USERPROFILE ".gradle"
if (-not (Test-Path $gradleHome)) { New-Item -ItemType Directory -Path $gradleHome | Out-Null }
$propsFile = Join-Path $gradleHome "gradle.properties"

if (Test-Path $propsFile) {
    $backup = "$propsFile.backup"
    Copy-Item $propsFile $backup -Force
    Say "  Existing file backed up to gradle.properties.backup" Gray
}

$content = @(
    "# Written by fix-kotlin-daemon.ps1",
    "# Runs the Kotlin compiler inside the Gradle process instead of a",
    "# separate daemon, which fails to start on some Windows setups.",
    "kotlin.compiler.execution.strategy=in-process",
    "kotlin.daemon.jvmargs=-Xmx1024m",
    "org.gradle.jvmargs=-Xmx3072m -XX:MaxMetaspaceSize=1024m -Dfile.encoding=UTF-8",
    "org.gradle.daemon=true",
    "org.gradle.parallel=false"
)
[System.IO.File]::WriteAllLines($propsFile, $content, (New-Object System.Text.UTF8Encoding($false)))
Say "  Written: $propsFile" Green
Say ""

# --- 4. clear stale Kotlin daemon state -----------------------------------
Say "[4/4] Clearing stale Kotlin daemon files..."
$paths = @(
    (Join-Path $gradleHome "kotlin-profile"),
    (Join-Path $env:LOCALAPPDATA "kotlin\daemon"),
    (Join-Path $env:TEMP "kotlin-daemon*")
)
foreach ($p in $paths) {
    Get-Item $p -ErrorAction SilentlyContinue |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
}
Say "  Done." Green
Say ""

Say "==================================================" Green
Say "   READY" Green
Say "==================================================" Green
Say ""
Say "NEXT: close other heavy apps (browser, editors)," Yellow
Say "then run build-release.bat" Yellow
Say ""
Read-Host "Press Enter to close"
