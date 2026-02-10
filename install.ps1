# kak Installation Script for Windows
# Run this in PowerShell as Administrator (optional) or as your user

Write-Host "Installing kak - Natural Language to PowerShell CLI Tool" -ForegroundColor Green

# Check if Rust is installed
if (!(Get-Command cargo -ErrorAction SilentlyContinue)) {
    Write-Host "Rust is not installed. Please install it first from: https://rustup.rs/" -ForegroundColor Yellow
    Write-Host "After installing Rust, close and reopen PowerShell, then run this script again." -ForegroundColor Yellow
    exit 1
}

# Build the project
Write-Host "Building kak..." -ForegroundColor Cyan
cargo build --release

if ($LASTEXITCODE -ne 0) {
    Write-Host "Build failed!" -ForegroundColor Red
    exit 1
}

Write-Host "Build successful!" -ForegroundColor Green

# Ask user where to install
Write-Host "`nWhere would you like to install kak?" -ForegroundColor Yellow
Write-Host "1. C:\Windows\System32 (requires admin, globally available)"
Write-Host "2. $env:USERPROFILE\bin (user-only, you'll need to add to PATH)"
Write-Host "3. Custom location"
$choice = Read-Host "Enter your choice (1-3)"

switch ($choice) {
    "1" {
        $installPath = "C:\Windows\System32\kak.exe"
        try {
            Copy-Item ".\target\release\kak.exe" $installPath -Force
            Write-Host "Installed to $installPath" -ForegroundColor Green
        } catch {
            Write-Host "Failed to copy to System32. Please run PowerShell as Administrator." -ForegroundColor Red
            exit 1
        }
    }
    "2" {
        $binDir = "$env:USERPROFILE\bin"
        if (!(Test-Path $binDir)) {
            New-Item -ItemType Directory -Path $binDir | Out-Null
        }
        $installPath = "$binDir\kak.exe"
        Copy-Item ".\target\release\kak.exe" $installPath -Force
        Write-Host "Installed to $installPath" -ForegroundColor Green
        
        # Check if bin is in PATH
        if ($env:PATH -notlike "*$binDir*") {
            Write-Host "`nAdding $binDir to your PATH..." -ForegroundColor Yellow
            $currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
            [Environment]::SetEnvironmentVariable("PATH", "$currentPath;$binDir", "User")
            Write-Host "PATH updated. Please restart your terminal for changes to take effect." -ForegroundColor Green
        }
    }
    "3" {
        $customPath = Read-Host "Enter full path (including kak.exe)"
        Copy-Item ".\target\release\kak.exe" $customPath -Force
        Write-Host "Installed to $customPath" -ForegroundColor Green
    }
    default {
        Write-Host "Invalid choice" -ForegroundColor Red
        exit 1
    }
}

# Setup API key
Write-Host "`n" -NoNewline
$setupKey = Read-Host "Would you like to setup your OpenAI API key now? (y/n)"
if ($setupKey -eq "y" -or $setupKey -eq "Y") {
    $apiKey = Read-Host "Enter your OpenAI API key" -AsSecureString
    $apiKeyPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($apiKey)
    )
    $apiKeyPlain | Out-File "$env:USERPROFILE\.kak" -Encoding utf8 -NoNewline
    Write-Host "API key saved to $env:USERPROFILE\.kak" -ForegroundColor Green
} else {
    Write-Host "You can setup your API key later by running:" -ForegroundColor Yellow
    Write-Host "  echo `"your-api-key-here`" > ~\.kak" -ForegroundColor Cyan
}

Write-Host "`nInstallation complete! Try it out:" -ForegroundColor Green
Write-Host "  kak `"find all txt files`"" -ForegroundColor Cyan
