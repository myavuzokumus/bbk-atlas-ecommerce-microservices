#!/bin/bash

# Atlas E-commerce - Flutter Web Build Script
# This script builds Flutter web with environment variables from .env

set -e  # Exit on any error

echo "🚀 Building Flutter Web for Atlas E-commerce..."

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo "❌ Error: .env file not found!"
    echo "Please copy .env.example to .env and configure your settings."
    exit 1
fi

# Load environment variables from .env file
source .env

# Validate required variables
if [ -z "$FULL_DOMAIN" ] || [ -z "$DOMAIN" ] || [ -z "$SUBDOMAIN_PREFIX" ]; then
    echo "❌ Error: Missing required environment variables!"
    echo "Please ensure FULL_DOMAIN, DOMAIN, and SUBDOMAIN_PREFIX are set in .env"
    exit 1
fi

echo "📋 Configuration:"
echo "  Full Domain: $FULL_DOMAIN"
echo "  Domain: $DOMAIN"
echo "  Subdomain Prefix: $SUBDOMAIN_PREFIX"

# Navigate to Flutter web directory
cd frontend/flutter-web

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Error: Flutter is not installed or not in PATH"
    echo "Please install Flutter: https://flutter.dev/docs/get-started/install"
    exit 1
fi

# Build Flutter web with environment variables
echo "🔨 Building Flutter web..."
flutter build web \
  --dart-define=FULL_DOMAIN="$FULL_DOMAIN" \
  --dart-define=DOMAIN="$DOMAIN" \
  --dart-define=SUBDOMAIN_PREFIX="$SUBDOMAIN_PREFIX" \
  --dart-define=API_BASE_URL="https://$FULL_DOMAIN" \
  --release

echo "✅ Flutter web build completed successfully!"
echo "📁 Build output: frontend/flutter-web/build/web"
echo ""
echo "🐳 To rebuild Docker container:"
echo "   docker-compose build atlas-flutter-frontend"
echo "   docker-compose up -d atlas-flutter-frontend"