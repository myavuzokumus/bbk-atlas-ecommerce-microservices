# Atlas E-commerce Microservices Platform

Modern, scalable, and cloud-native e-commerce platform built with microservices architecture, featuring real-time monitoring, event-driven communication, and zero-downtime deployments.

## 🚀 Features

- **Microservices Architecture**: Independent, scalable services with clear separation of concerns
- **GraphQL API Gateway**: Single endpoint for efficient data fetching and type-safe operations
- **Event-Driven Communication**: Asynchronous messaging with RabbitMQ for loose coupling
- **Multi-Model Database**: Couchbase for flexible data storage (document, key-value, SQL++)
- **Real-time Monitoring**: Comprehensive observability with VictoriaMetrics and Grafana
- **Zero-Downtime Deployments**: Rolling updates with health checks and automatic failover
- **Cloud-Native**: Container-first design with Kubernetes-ready architecture
- **Production-Ready**: Load balancing, SSL termination, and security best practices

## 🏗️ Architecture Overview

![Architecture Diagram](docs/presentation/diagrams/atlas-architecture-system-architecture.drawio.png)

### Core Components

- **API Gateway**: GraphQL federation layer aggregating all microservices
- **User Service**: Authentication, user management, and profiles
- **Catalog Service**: Product catalog, inventory, and search functionality
- **Payment Service**: Payment processing and transaction management
- **Message Queue**: Event-driven communication between services
- **Database**: Multi-model data storage with automatic scaling
- **Monitoring Stack**: Metrics collection, alerting, and visualization

## 🔄 Data Flow

![Data Flow Diagram](docs/presentation/diagrams/atlas-architecture-data-flow.drawio.png)

## 🚀 CI/CD Pipeline

![CI/CD Pipeline Diagram](docs/presentation/diagrams/atlas-architecture-deployment-flow.drawio.png)

## 📋 Prerequisites

### Required
- Docker & Docker Compose
- Git
- 4GB+ RAM
- 2+ CPU cores

### Optional (for production deployment)
- **Cloudflare Wrangler CLI** (for failover deployment):
  ```bash
  # Install Wrangler
  npm install -g wrangler
  
  # Login to Cloudflare
  wrangler login
  
  # Verify installation
  wrangler whoami
  ```

### Build Scripts
The project includes build scripts for both platforms:
- **Linux/macOS**: `scripts/linux/build-flutter.sh`, `scripts/linux/build-cloudflare.sh`
- **Windows**: `scripts/windows/build-flutter.ps1`, `scripts/windows/build-cloudflare.ps1`

## ⚡ Quick Start

### Setup

```bash
# Clone and setup
git clone https://github.com/your-username/atlas-ecommerce-microservices.git
cd atlas-ecommerce-microservices

# Copy environment template
cp .env.example .env

# Update .env with your configuration
# Edit DOMAIN, SUBDOMAIN_PREFIX, and other settings
```

### Configure Environment

Update `.env` file with your settings:

```bash
# Domain Configuration
DOMAIN=your-domain.com
SUBDOMAIN_PREFIX=atlas
FULL_DOMAIN=atlas.your-domain.com

# Database credentials
COUCHBASE_USERNAME=admin
COUCHBASE_PASSWORD=your-secure-password

# Other configurations...
```

### Start the Platform

```bash
# Start all services
docker-compose up -d

# Check service health
docker-compose ps
curl http://localhost/health
```

### 4. Access Services

- **Main Application**: http://localhost
- **GraphQL Playground**: http://localhost/graphql
- **Traefik Dashboard**: http://localhost:8080
- **Grafana Monitoring**: http://localhost:3000
- **RabbitMQ Management**: http://localhost:15672
- **Couchbase Console**: http://localhost:8091

## 📸 Screenshots

### Main Dashboard
![Main Dashboard](docs/presentation/screenshots/dashboard.png)
*Atlas E-commerce main dashboard showing system overview and quick actions*

### Traefik Dashboard
![Traefik Dashboard](docs/presentation/screenshots/traefik.png)
*Traefik reverse proxy dashboard showing services, routers, and load balancing*

### Grafana Monitoring
![Grafana Dashboard](docs/presentation/screenshots/grafana.png)
*Real-time system metrics and performance monitoring*

### Couchbase Management
![Couchbase Console](docs/presentation/screenshots/couchbase.png)
*Database management interface showing buckets and query tools*

### Failover Page
![Failover Page](docs/presentation/screenshots/failover.png)
*Maintenance page served during system downtime via Cloudflare Workers*

## 🔧 Configuration

### Environment Variables

Key configuration options in `.env`:

| Variable | Description | Default |
|----------|-------------|---------|
| `DOMAIN` | Your domain name | `your-domain.com` |
| `SUBDOMAIN_PREFIX` | Subdomain prefix for services | `atlas` |
| `FULL_DOMAIN` | Complete domain for main app | `atlas.your-domain.com` |
| `COUCHBASE_USERNAME` | Database admin username | `admin` |
| `COUCHBASE_PASSWORD` | Database admin password | `admin123` |
| `RABBITMQ_USERNAME` | Message queue username | `admin` |
| `RABBITMQ_PASSWORD` | Message queue password | `admin123` |
| `ALERT_EMAIL_ADDRESS` | Email for Grafana alerts | `support@your-domain.com` |

### Cloudflare Configuration

For production deployment with Cloudflare failover:

1. **Install and setup Wrangler CLI**:
   ```bash
   # Install Wrangler
    npm install -g wrangler
   
   # Login to Cloudflare
   wrangler login
   
   # Verify your account
   wrangler whoami
   ```

2. **Update `cloudflare-worker/wrangler.toml`**:
   ```toml
   account_id = "your-cloudflare-account-id"
   
   [[routes]]
   pattern = "your-domain.com/*"
   zone_name = "your-domain.com"
   
   [vars]
   FULL_DOMAIN = "your-domain.com"
   ```

3. **Set Cloudflare environment variables in `.env`**:
   ```bash
   CLOUDFLARE_API_TOKEN=your-api-token
   CLOUDFLARE_ZONE_ID=your-zone-id
   CLOUDFLARE_TUNNEL_TOKEN=your-tunnel-token
   CLOUDFLARE_ACCOUNT_ID=your-account-id
   ```

4. **Deploy failover worker**:
   ```bash
   # Using build scripts
   ./scripts/linux/build-cloudflare.sh        # Linux/macOS
   .\scripts\windows\build-cloudflare.ps1     # Windows
   
   # Or manually
   cd cloudflare-worker && wrangler deploy
   ```



### Build Scripts Usage

**Linux/macOS:**
```bash
# Build Flutter web
./scripts/linux/build-flutter.sh

# Deploy Cloudflare Worker
./scripts/linux/build-cloudflare.sh
```

**Windows:**
```powershell
# Build Flutter web
.\scripts\windows\build-flutter.ps1

# Deploy Cloudflare Worker
.\scripts\windows\build-cloudflare.ps1

# Get help
.\scripts\windows\build-flutter.ps1 -Help
```

## 🔄 Operations

### Scaling Services

```bash
# Scale user service to 3 instances
docker-compose up -d --scale atlas-user-service=3

# Scale multiple services
docker-compose up -d --scale atlas-user-service=3 --scale atlas-catalog-service=2
```

### Rolling Updates

```bash
# Update single service (zero-downtime)
docker-compose up -d --no-deps --build atlas-user-service

# Update all services
./scripts/deploy.sh
```

### Health Monitoring

```bash
# Check all service health
curl http://localhost/health

# Check individual service
curl http://localhost/api/users/health

# View metrics
curl http://localhost:8428/api/v1/query?query=up
```

### Backup & Recovery

```bash
# Backup Couchbase data
docker exec atlas-couchbase cbbackup http://localhost:8091 /backup

# Backup Docker volumes
docker run --rm -v atlas_couchbase_data:/data -v $(pwd):/backup alpine tar czf /backup/couchbase-backup.tar.gz /data
```

## 🐛 Troubleshooting

### Common Issues

**Services not starting:**
```bash
# Check logs
docker-compose logs atlas-couchbase

# Restart specific service
docker-compose restart atlas-couchbase
```

**Database connection issues:**
```bash
# Verify Couchbase is ready
curl http://localhost:8091/pools

# Check service connectivity
docker-compose exec atlas-user-service ping atlas-couchbase
```

**Memory issues:**
```bash
# Check resource usage
docker stats

# Increase memory limits in docker-compose.yml
```

![Docker Stats](docs/presentation/screenshots/docker-stats.png)
*Docker container resource usage monitoring*

## 📊 Monitoring & Observability

### Grafana Dashboards

Access Grafana at http://localhost:3000 (admin/admin123):

- **System Overview**: Overall platform health and performance
- **Microservices**: Service-specific metrics and SLAs
- **Infrastructure**: Container resources and Docker metrics
- **RabbitMQ**: Message queue performance and throughput

### Key Metrics

- **Response Time**: API endpoint latency (target: <200ms)
- **Throughput**: Requests per second (target: 1000+ RPS)
- **Error Rate**: Failed requests percentage (target: <1%)
- **Resource Usage**: CPU and memory utilization (target: <80%)

### Alerting

Configure alerts in Grafana for:
- High error rates (>5%)
- Slow response times (>500ms)
- Resource exhaustion (>90% CPU/memory)
- Service downtime

#### Email Alert Example

![Email Alert - Service Down](docs/presentation/screenshots/alert-email-service-down.png)
*Email notification when a microservice becomes unavailable*

## 🚀 Deployment

### Development

```bash
# Local development with hot reload
docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d
```

### Production

```bash
# Production deployment
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# With Cloudflare Tunnel
docker-compose up -d atlas-cloudflared
```

### Kubernetes Migration

```bash
# Convert to Kubernetes manifests
kompose convert -f docker-compose.yml --out k8s/

# Deploy to Kubernetes
kubectl apply -f k8s/
```

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋‍♂️ FAQ

### Why microservices over monolith?

Microservices provide better scalability, technology diversity, and fault isolation. Each service can be developed, deployed, and scaled independently.

### Why Couchbase over separate databases?

Couchbase is a multi-model database that handles document, key-value, and analytical workloads in a single platform, reducing operational complexity while maintaining performance.

### Why VictoriaMetrics over Prometheus?

VictoriaMetrics offers better resource efficiency (7x less RAM usage) while maintaining 100% Prometheus compatibility, making it ideal for resource-constrained environments.

### How does zero-downtime deployment work?

We use rolling updates with health checks. Traefik automatically removes unhealthy containers from load balancing rotation, ensuring continuous service availability.

### Can this run on Kubernetes?

Yes! The architecture is Kubernetes-ready. Use `kompose convert` to generate Kubernetes manifests, or manually create Helm charts for production deployments.

### What's the resource requirement?

Minimum: 4GB RAM, 2 CPU cores. Recommended: 8GB RAM, 4 CPU cores for production workloads.

### How to add a new microservice?

1. Create service directory under `services/`
2. Add Dockerfile and health endpoint
3. Update `docker-compose.yml` with service definition
4. Add Traefik labels for routing
5. Update API Gateway schema if needed

### Is this production-ready?

Yes, with proper configuration. Ensure you:
- Use strong passwords in `.env`
- Configure SSL certificates
- Set up proper monitoring and alerting
- Implement backup strategies
- Configure resource limits appropriately

---

**Built with ❤️ for modern e-commerce platforms**