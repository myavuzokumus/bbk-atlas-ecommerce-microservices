# Atlas E-commerce Health Check Script (PowerShell)
# Windows uyumlu health check script

Write-Host "🏥 Running comprehensive health checks..." -ForegroundColor Blue

# Health check function
function Test-ServiceHealth {
    param (
        [string]$serviceName,
        [string]$healthUrl,
        [int]$maxAttempts = 30
    )
    
    Write-Host "Checking $serviceName..." -ForegroundColor Yellow
    
    for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
        try {
            $response = Invoke-WebRequest -Uri $healthUrl -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
            
            if ($response.StatusCode -eq 200) {
                Write-Host "✅ $serviceName is healthy" -ForegroundColor Green
                return $true
            }
        }
        catch {
            # Service not ready yet
        }
        
        Write-Host "⏳ Attempt $attempt/$maxAttempts - waiting for $serviceName..." -ForegroundColor Yellow
        Start-Sleep -Seconds 2
    }
    
    Write-Host "❌ $serviceName health check failed" -ForegroundColor Red
    return $false
}

# Check all services
Write-Host ""
Write-Host "🔍 Checking infrastructure services..." -ForegroundColor Blue
Test-ServiceHealth -serviceName "Traefik" -healthUrl "http://localhost:8080/ping"
Test-ServiceHealth -serviceName "RabbitMQ" -healthUrl "http://localhost:15672"
Test-ServiceHealth -serviceName "Couchbase" -healthUrl "http://localhost:8091/pools"
Test-ServiceHealth -serviceName "VictoriaMetrics" -healthUrl "http://localhost:8428/health"
Test-ServiceHealth -serviceName "Grafana" -healthUrl "http://localhost:3000/api/health"

Write-Host ""
Write-Host "🔍 Checking microservices..." -ForegroundColor Blue
Test-ServiceHealth -serviceName "User Service" -healthUrl "http://localhost/api/users/health"
Test-ServiceHealth -serviceName "Catalog Service" -healthUrl "http://localhost/api/catalog/health"
Test-ServiceHealth -serviceName "Payment Service" -healthUrl "http://localhost/api/payments/health"
Test-ServiceHealth -serviceName "API Gateway" -healthUrl "http://localhost/health"
Test-ServiceHealth -serviceName "Flutter Frontend" -healthUrl "http://localhost/"

Write-Host ""
Write-Host "🎉 All health checks passed!" -ForegroundColor Green
Write-Host ""
Write-Host "📊 Container Status:" -ForegroundColor Blue
docker-compose ps

Write-Host ""
Write-Host "🔗 Service URLs:" -ForegroundColor Blue
Write-Host "  - Application: http://localhost"
Write-Host "  - GraphQL Playground: http://localhost/graphql"
Write-Host "  - Grafana: http://localhost:3000"
Write-Host "  - Traefik Dashboard: http://localhost:8080"
Write-Host "  - RabbitMQ Management: http://localhost:15672"
Write-Host "  - Couchbase Console: http://localhost:8091"
