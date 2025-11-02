# Atlas E-commerce - Flutter Web Build Script (PowerShell)
# This script builds Flutter web with environment variables from .env

param(
    [switch]$Help
)

if ($Help) {
    Write-Host "Atlas E-commerce Flutter Build Script" -ForegroundColor Green
    Write-Host "Usage: .\build-flutter.ps1" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "This script:"
    Write-Host "  1. Loads configuration from .env file"
    Write-Host "  2. Builds Flutter web with environment variables"
    Write-Host "  3. Provides Docker rebuild instructions"
    exit 0
}

Write-Host "🚀 Building Flutter Web for Atlas E-commerce..." -ForegroundColor Green

# Check if .env file exists
if (-not (Test-Path ".env")) {
    Write-Host "❌ Error: .env file not found!" -ForegroundColor Red
    Write-Host "Please copy .env.example to .env and configure your settings." -ForegroundColor Yellow
    exit 1
}

# Load environment variables from .env file
Write-Host "📋 Loading configuration from .env..." -ForegroundColor Blue
Get-Content .env | ForEach-Object {
    if ($_ -match '^([^#][^=]+)=(.*)$') {
        $name = $matches[1].Trim()
        $value = $matches[2].Trim()
        Set-Variable -Name $name -Value $value -Scope Global
    }
}

# Validate required variables
if (-not $FULL_DOMAIN -or -not $DOMAIN -or -not $SUBDOMAIN_PREFIX) {
    Write-Host "❌ Error: Missing required environment variables!" -ForegroundColor Red
    Write-Host "Please ensure FULL_DOMAIN, DOMAIN, and SUBDOMAIN_PREFIX are set in .env" -ForegroundColor Yellow
    exit 1
}

Write-Host "📋 Configuration:" -ForegroundColor Blue
Write-Host "  Full Domain: $FULL_DOMAIN" -ForegroundColor Gray
Write-Host "  Domain: $DOMAIN" -ForegroundColor Gray
Write-Host "  Subdomain Prefix: $SUBDOMAIN_PREFIX" -ForegroundColor Gray

# Navigate to Flutter web directory
Set-Location "frontend\flutter-web"

# Check if Flutter is installed
try {
    $flutterVersion = flutter --version 2>$null
    Write-Host "✅ Flutter found" -ForegroundColor Green
} catch {
    Write-Host "❌ Error: Flutter is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Flutter: https://flutter.dev/docs/get-started/install" -ForegroundColor Yellow
    exit 1
}

# Build Flutter web with environment variables
Write-Host "🔨 Building Flutter web..." -ForegroundColor Blue
try {
    flutter build web `
        --dart-define=FULL_DOMAIN="$FULL_DOMAIN" `
        --dart-define=DOMAIN="$DOMAIN" `
        --dart-define=SUBDOMAIN_PREFIX="$SUBDOMAIN_PREFIX" `
        --dart-define=API_BASE_URL="https://$FULL_DOMAIN" `
        --release

    Write-Host "✅ Flutter web build completed successfully!" -ForegroundColor Green
    Write-Host "📁 Build output: frontend\flutter-web\build\web" -ForegroundColor Gray
    Write-Host ""
    Write-Host "🐳 To rebuild Docker container:" -ForegroundColor Blue
    Write-Host "   docker-compose build atlas-flutter-frontend" -ForegroundColor Gray
    Write-Host "   docker-compose up -d atlas-flutter-frontend" -ForegroundColor Gray
} catch {
    Write-Host "❌ Error: Flutter build failed" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Yellow
    exit 1
}

# Return to root directory
Set-Location "..\..\"