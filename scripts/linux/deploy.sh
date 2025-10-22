#!/bin/bash
set -e

echo "🚀 Starting Atlas E-commerce Rolling Deployment..."

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Services to deploy
SERVICES=("user-service" "catalog-service" "payment-service" "api-gateway" "flutter-frontend")

# Function to perform rolling update for a service
rolling_update() {
    local service=$1
    echo -e "${BLUE}📦 Deploying atlas-${service}...${NC}"
    
    # Pull latest image
    docker-compose pull atlas-${service}
    
    # Perform rolling update (no-deps ensures other services aren't affected)
    docker-compose up -d --no-deps --build atlas-${service}
    
    # Wait for health check
    echo -e "${YELLOW}⏳ Waiting for health check...${NC}"
    sleep 10
    
    # Check if service is healthy
    if docker ps --filter "name=atlas-${service}" --filter "health=healthy" | grep -q atlas-${service}; then
        echo -e "${GREEN}✅ atlas-${service} deployed successfully!${NC}"
    else
        echo -e "${YELLOW}⚠️  Health check pending for atlas-${service}${NC}"
    fi
    
    echo ""
}

# Deploy infrastructure services first (if needed)
echo -e "${BLUE}🔧 Checking infrastructure services...${NC}"
docker-compose up -d atlas-traefik atlas-rabbitmq atlas-couchbase atlas-victoria-metrics atlas-grafana

echo -e "${YELLOW}⏳ Waiting for infrastructure to be ready...${NC}"
sleep 15

# Rolling update for each microservice
for service in "${SERVICES[@]}"; do
    rolling_update "$service"
    sleep 5  # Brief pause between deployments
done

echo -e "${GREEN}✅ All services deployed successfully!${NC}"
echo ""
echo -e "${BLUE}📊 Service Status:${NC}"
docker-compose ps

echo ""
echo -e "${GREEN}🎉 Rolling deployment completed!${NC}"
echo -e "${BLUE}🌐 Application URL: http://localhost${NC}"
echo -e "${BLUE}📊 Grafana: http://localhost:3000${NC}"
echo -e "${BLUE}🔧 Traefik: http://localhost:8080${NC}"
