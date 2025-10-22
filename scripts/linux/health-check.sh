#!/bin/bash
set -e

echo "🏥 Running comprehensive health checks..."

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Health check function
check_service() {
    local service_name=$1
    local health_url=$2
    local max_attempts=30
    local attempt=1
    
    echo -e "${YELLOW}Checking ${service_name}...${NC}"
    
    while [ $attempt -le $max_attempts ]; do
        if curl -sf "$health_url" > /dev/null 2>&1; then
            echo -e "${GREEN}✅ ${service_name} is healthy${NC}"
            return 0
        fi
        
        echo -e "${YELLOW}⏳ Attempt $attempt/$max_attempts - waiting for ${service_name}...${NC}"
        sleep 2
        attempt=$((attempt + 1))
    done
    
    echo -e "${RED}❌ ${service_name} health check failed${NC}"
    return 1
}

# Check all services
echo ""
echo "🔍 Checking infrastructure services..."
check_service "Traefik" "http://localhost:8080/ping"
check_service "RabbitMQ" "http://localhost:15672"
check_service "Couchbase" "http://localhost:8091/pools"
check_service "VictoriaMetrics" "http://localhost:8428/health"
check_service "Grafana" "http://localhost:3000/api/health"

echo ""
echo "🔍 Checking microservices..."
check_service "User Service" "http://localhost/api/users/health"
check_service "Catalog Service" "http://localhost/api/catalog/health"
check_service "Payment Service" "http://localhost/api/payments/health"
check_service "API Gateway" "http://localhost/health"
check_service "Flutter Frontend" "http://localhost/"

echo ""
echo -e "${GREEN}🎉 All health checks passed!${NC}"
echo ""
echo "📊 Container Status:"
docker-compose ps

echo ""
echo "🔗 Service URLs:"
echo "  - Application: http://localhost"
echo "  - GraphQL Playground: http://localhost/graphql"
echo "  - Grafana: http://localhost:3000"
echo "  - Traefik Dashboard: http://localhost:8080"
echo "  - RabbitMQ Management: http://localhost:15672"
echo "  - Couchbase Console: http://localhost:8091"
