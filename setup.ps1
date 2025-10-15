Write-Host "🔧 Setting up Windows environment..."

# Install Chocolatey if not installed
if (!(Get-Command choco -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Chocolatey..."
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
}

# Install software
$packages = @(
    "git",
    "vscode",
    "googlechrome",
    "7zip",
    "nodejs"
)

foreach ($pkg in $packages) {
    choco install $pkg -y
}

# Copy config files
Copy-Item "$PSScriptRoot\gitconfig" "$env:USERPROFILE\.gitconfig" -Force

Write-Host "✅ Done!"

