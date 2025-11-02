#!/bin/bash

# Atlas E-commerce - Cloudflare Worker Build & Deploy Script
# This script configures and deploys Cloudflare Worker with environment variables from .env

set -e  # Exit on any error

echo "☁️ Deploying Cloudflare Worker for Atlas E-commerce..."

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo "❌ Error: .env file not found!"
    echo "Please copy .env.example to .env and configure your settings."
    exit 1
fi

# Load environment variables from .env file
source .env

# Validate required variables
if [ -z "$CLOUDFLARE_ACCOUNT_ID" ] || [ -z "$FULL_DOMAIN" ] || [ -z "$DOMAIN" ]; then
    echo "❌ Error: Missing required Cloudflare environment variables!"
    echo "Please ensure CLOUDFLARE_ACCOUNT_ID, FULL_DOMAIN, and DOMAIN are set in .env"
    exit 1
fi

echo "📋 Configuration:"
echo "  Account ID: $CLOUDFLARE_ACCOUNT_ID"
echo "  Full Domain: $FULL_DOMAIN"
echo "  Zone Name: $DOMAIN"

# Check if wrangler is installed
if ! command -v wrangler &> /dev/null; then
    echo "❌ Error: Wrangler CLI is not installed"
    echo "Please install: npm install -g wrangler"
    echo "Then login: wrangler login"
    exit 1
fi

# Check if user is logged in to Cloudflare
if ! wrangler whoami &> /dev/null; then
    echo "❌ Error: Not logged in to Cloudflare"
    echo "Please run: wrangler login"
    exit 1
fi

# Update wrangler.toml with environment variables
echo "🔧 Updating wrangler.toml configuration..."
cd cloudflare-worker

# Create backup of original wrangler.toml
cp wrangler.toml wrangler.toml.backup

# Update configuration using sed
sed -i "s/account_id = \".*\"/account_id = \"$CLOUDFLARE_ACCOUNT_ID\"/" wrangler.toml
sed -i "s/pattern = \".*\"/pattern = \"$FULL_DOMAIN\/*\"/" wrangler.toml
sed -i "s/zone_name = \".*\"/zone_name = \"$DOMAIN\"/" wrangler.toml
sed -i "s/FULL_DOMAIN = \".*\"/FULL_DOMAIN = \"$FULL_DOMAIN\"/" wrangler.toml

echo "📄 Updated wrangler.toml:"
cat wrangler.toml

# Deploy to Cloudflare
echo "🚀 Deploying to Cloudflare..."
wrangler deploy

echo "✅ Cloudflare Worker deployed successfully!"
echo "🌐 Your failover worker is now active at: https://$FULL_DOMAIN"
echo ""
echo "🔄 To rollback configuration:"
echo "   mv cloudflare-worker/wrangler.toml.backup cloudflare-worker/wrangler.toml"