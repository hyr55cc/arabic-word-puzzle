# Prepares the values you need to paste into GitHub repository secrets.
#
# Nothing is sent anywhere. The keystore is converted to text (base64) and
# written to a local file that you copy from, then delete.

$ErrorActionPreference = "Stop"
function Say($m, $c = "White") { Write-Host $m -ForegroundColor $c }

$root      = Split-Path -Parent $MyInvocation.MyCommand.Path
$keystore  = Join-Path $root "android\upload-keystore.jks"
$propsFile = Join-Path $root "android\key.properties"
$outFile   = Join-Path $root "GITHUB-SECRETS.txt"

Say ""
Say "==================================================" Cyan
Say "   Prepare GitHub secrets" Cyan
Say "==================================================" Cyan
Say ""

if (-not (Test-Path $keystore)) {
    Say "Keystore not found at:" Red
    Say "  $keystore" Red
    Say ""
    Say "Run create-keystore.bat first." Yellow
    Read-Host "Press Enter to close"
    exit 1
}

Say "[1/2] Converting the keystore to text..."
$bytes  = [System.IO.File]::ReadAllBytes($keystore)
$base64 = [System.Convert]::ToBase64String($bytes)
Say "  Done ($($base64.Length) characters)." Green
Say ""

Say "[2/2] Reading alias from key.properties..."
$alias = "upload"
if (Test-Path $propsFile) {
    $line = Get-Content $propsFile | Where-Object { $_ -match "^keyAlias=" }
    if ($line) { $alias = ($line -replace "^keyAlias=", "").Trim() }
}
Say "  Alias: $alias" Green
Say ""

$content = @()
$content += "GitHub repository secrets for arabic-word-puzzle"
$content += "Add these at:"
$content += "  https://github.com/hyr55cc/arabic-word-puzzle/settings/secrets/actions"
$content += ""
$content += "Click 'New repository secret' once per item below."
$content += "DELETE THIS FILE when you are done."
$content += ""
$content += "=================================================="
$content += "Secret name:  KEY_ALIAS"
$content += "Secret value: $alias"
$content += ""
$content += "=================================================="
$content += "Secret name:  STORE_PASSWORD"
$content += "Secret value: <the password you chose in create-keystore>"
$content += ""
$content += "=================================================="
$content += "Secret name:  KEY_PASSWORD"
$content += "Secret value: <the same password>"
$content += ""
$content += "=================================================="
$content += "Secret name:  KEYSTORE_BASE64"
$content += "Secret value: the single long line below (select it all)"
$content += ""
$content += $base64
$content += ""

[System.IO.File]::WriteAllLines($outFile, $content, (New-Object System.Text.UTF8Encoding($false)))

Say "==================================================" Green
Say "   READY" Green
Say "==================================================" Green
Say ""
Say "Created: GITHUB-SECRETS.txt" Cyan
Say ""
Say "It is opening now. Follow the instructions inside." Yellow
Say ""
Say "IMPORTANT: that file contains your signing key." Red
Say "Delete it as soon as you have added the secrets." Red
Say "(It is already in .gitignore so it will not reach GitHub.)" Gray
Say ""

Start-Process notepad.exe $outFile

Read-Host "Press Enter to close"
