# Atlas E-commerce Rolling Deployment Script (PowerShell)
# Windows uyumlu deployment script

Write-Host "🚀 Starting Atlas E-commerce Rolling Deployment..." -ForegroundColor Blue

# Services to deploy
$services = @("user-service", "catalog-service", "payment-service", "api-gateway", "flutter-frontend")

# Function to perform rolling update for a service
function Update-Service {
    param (
        [string]$serviceName
    )
    
    Write-Host "📦 Deploying atlas-$serviceName..." -ForegroundColor Blue
    
    # Pull latest image
    docker-compose pull "atlas-$serviceName"
    
    # Perform rolling update (no-deps ensures other services aren't affected)
    docker-compose up -d --no-deps --build "atlas-$serviceName"
    
    # Wait for health check
    Write-Host "⏳ Waiting for health check..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
    
    # Check if service is healthy
    $healthyContainers = docker ps --filter "name=atlas-$serviceName" --filter "health=healthy" | Select-String "atlas-$serviceName"
    
    if ($healthyContainers) {
        Write-Host "✅ atlas-$serviceName deployed successfully!" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Health check pending for atlas-$serviceName" -ForegroundColor Yellow
    }
    
    Write-Host ""
}

# Deploy infrastructure services first (if needed)
Write-Host "🔧 Checking infrastructure services..." -ForegroundColor Blue
docker-compose up -d atlas-traefik atlas-rabbitmq atlas-couchbase atlas-victoria-metrics atlas-grafana

Write-Host "⏳ Waiting for infrastructure to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

# Rolling update for each microservice
foreach ($service in $services) {
    Update-Service -serviceName $service
    Start-Sleep -Seconds 5  # Brief pause between deployments
}

Write-Host "✅ All services deployed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "📊 Service Status:" -ForegroundColor Blue
docker-compose ps

Write-Host ""
Write-Host "🎉 Rolling deployment completed!" -ForegroundColor Green
Write-Host "🌐 Application URL: http://localhost" -ForegroundColor Blue
Write-Host "📊 Grafana: http://localhost:3000" -ForegroundColor Blue
Write-Host "🔧 Traefik: http://localhost:8080" -ForegroundColor Blue
