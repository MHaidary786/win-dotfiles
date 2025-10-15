<#
.SYNOPSIS
    Automated setup script with hardcoded SMB path.
.DESCRIPTION
    This script installs software, asks for credentials once, 
    and maps a predefined SMB network drive automatically.
#>

Write-Host "🚀 Starting setup..." -ForegroundColor Cyan

# --- Hardcoded SMB path ---
$SMBPath = "\\$Username.smb3.hidrive.strato.com\root"  # <--- Change this to your SMB share path

# --- Ask for user input ---
$DriveLetter = Read-Host "Enter drive letter (e.g. Z)"
$Username = Read-Host "Enter SMB username (e.g. DOMAIN\User)"
$Password = Read-Host "Enter SMB password" -AsSecureString

# Convert to credential object
$Credential = New-Object System.Management.Automation.PSCredential ($Username, $Password)

# --- Confirm info ---
Write-Host "`nYou entered:" -ForegroundColor Yellow
Write-Host "SMB Path: $SMBPath"
Write-Host "Drive Letter: $DriveLetter"
Write-Host "Username: $Username"
$Confirm = Read-Host "Proceed with setup? (Y/N)"
if ($Confirm -notin @('Y', 'y')) {
    Write-Host "❌ Setup cancelled."
    exit
}

# --- Ensure Chocolatey is available ---
if (!(Get-Command choco -ErrorAction SilentlyContinue)) {
    Write-Host "`nInstalling Chocolatey..."
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
}
Write-Host "✅ Chocolatey ready."

# --- Install basic tools (optional) ---
$packages = @("git", "vscode", "7zip")
Write-Host "`n📦 Installing packages: $($packages -join ', ')"
foreach ($pkg in $packages) {
    choco install $pkg -y --no-progress
}

# --- Map SMB network drive ---
Write-Host "`n🔗 Mapping SMB drive..." -ForegroundColor Cyan

if (Test-Path "$DriveLetter`:") {
    Write-Host "Drive $DriveLetter`: already exists. Removing old mapping..."
    net use "$DriveLetter`:" /delete /yes | Out-Null
}

New-PSDrive -Name $DriveLetter.TrimEnd(':') -PSProvider "FileSystem" -Root $SMBPath -Credential $Credential -Persist

Write-Host "✅ SMB drive mapped successfully: $DriveLetter`: -> $SMBPath" -ForegroundColor Green

Write-Host "`n🎉 Setup complete!"

