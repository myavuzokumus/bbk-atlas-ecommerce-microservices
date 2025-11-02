# Atlas E-commerce - Cloudflare Worker Build & Deploy Script (PowerShell)
# This script configures and deploys Cloudflare Worker with environment variables from .env

param(
    [switch]$Help
)

if ($Help) {
    Write-Host "Atlas E-commerce Cloudflare Deploy Script" -ForegroundColor Green
    Write-Host "Usage: .\build-cloudflare.ps1" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Prerequisites:"
    Write-Host "  1. npm install -g wrangler"
    Write-Host "  2. wrangler login"
    Write-Host ""
    Write-Host "This script:"
    Write-Host "  1. Loads Cloudflare configuration from .env"
    Write-Host "  2. Updates wrangler.toml with your settings"
    Write-Host "  3. Deploys worker to Cloudflare"
    exit 0
}

Write-Host "☁️ Deploying Cloudflare Worker for Atlas E-commerce..." -ForegroundColor Green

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
if (-not $CLOUDFLARE_ACCOUNT_ID -or -not $FULL_DOMAIN -or -not $DOMAIN) {
    Write-Host "❌ Error: Missing required Cloudflare environment variables!" -ForegroundColor Red
    Write-Host "Please ensure CLOUDFLARE_ACCOUNT_ID, FULL_DOMAIN, and DOMAIN are set in .env" -ForegroundColor Yellow
    exit 1
}

Write-Host "📋 Configuration:" -ForegroundColor Blue
Write-Host "  Account ID: $CLOUDFLARE_ACCOUNT_ID" -ForegroundColor Gray
Write-Host "  Full Domain: $FULL_DOMAIN" -ForegroundColor Gray
Write-Host "  Zone Name: $DOMAIN" -ForegroundColor Gray

# Check if wrangler is installed
try {
    $wranglerVersion = wrangler --version 2>$null
    Write-Host "✅ Wrangler CLI found" -ForegroundColor Green
} catch {
    Write-Host "❌ Error: Wrangler CLI is not installed" -ForegroundColor Red
    Write-Host "Please install: npm install -g wrangler" -ForegroundColor Yellow
    Write-Host "Then login: wrangler login" -ForegroundColor Yellow
    exit 1
}

# Check if user is logged in to Cloudflare
try {
    $whoami = wrangler whoami 2>$null
    Write-Host "✅ Logged in to Cloudflare" -ForegroundColor Green
} catch {
    Write-Host "❌ Error: Not logged in to Cloudflare" -ForegroundColor Red
    Write-Host "Please run: wrangler login" -ForegroundColor Yellow
    exit 1
}

# Navigate to cloudflare-worker directory
Set-Location "cloudflare-worker"

# Create backup of original wrangler.toml
Write-Host "🔧 Updating wrangler.toml configuration..." -ForegroundColor Blue
Copy-Item "wrangler.toml" "wrangler.toml.backup" -Force

# Update configuration
try {
    $content = Get-Content "wrangler.toml" -Raw
    $content = $content -replace 'account_id = ".*"', "account_id = `"$CLOUDFLARE_ACCOUNT_ID`""
    $content = $content -replace 'pattern = ".*"', "pattern = `"$FULL_DOMAIN/*`""
    $content = $content -replace 'zone_name = ".*"', "zone_name = `"$DOMAIN`""
    $content = $content -replace 'FULL_DOMAIN = ".*"', "FULL_DOMAIN = `"$FULL_DOMAIN`""
    Set-Content "wrangler.toml" $content

    Write-Host "📄 Updated wrangler.toml:" -ForegroundColor Blue
    Get-Content "wrangler.toml" | Write-Host -ForegroundColor Gray

    # Deploy to Cloudflare
    Write-Host "🚀 Deploying to Cloudflare..." -ForegroundColor Blue
    wrangler deploy

    Write-Host "✅ Cloudflare Worker deployed successfully!" -ForegroundColor Green
    Write-Host "🌐 Your failover worker is now active at: https://$FULL_DOMAIN" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "🔄 To rollback configuration:" -ForegroundColor Blue
    Write-Host "   Move-Item cloudflare-worker\wrangler.toml.backup cloudflare-worker\wrangler.toml -Force" -ForegroundColor Gray

} catch {
    Write-Host "❌ Error: Deployment failed" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Yellow
    
    # Restore backup
    if (Test-Path "wrangler.toml.backup") {
        Move-Item "wrangler.toml.backup" "wrangler.toml" -Force
        Write-Host "🔄 Configuration restored from backup" -ForegroundColor Yellow
    }
    exit 1
}

# Return to root directory
Set-Location ".."