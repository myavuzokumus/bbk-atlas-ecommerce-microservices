# Stage 1: Build Flutter Web
FROM ghcr.io/cirruslabs/flutter:stable AS build

# Build arguments for environment variables
ARG FULL_DOMAIN=atlas.your-domain.com
ARG DOMAIN=your-domain.com
ARG SUBDOMAIN_PREFIX=atlas
ARG API_BASE_URL=https://atlas.your-domain.com

WORKDIR /app

# Copy pubspec files
COPY pubspec.* ./

# Get dependencies
RUN flutter pub get

# Copy source code
COPY . .

# Enable web support and build with environment variables
RUN flutter config --enable-web && \
    flutter build web \
      --dart-define=FULL_DOMAIN=${FULL_DOMAIN} \
      --dart-define=DOMAIN=${DOMAIN} \
      --dart-define=SUBDOMAIN_PREFIX=${SUBDOMAIN_PREFIX} \
      --dart-define=API_BASE_URL=${API_BASE_URL} \
      --release --verbose

# Stage 2: Serve with Caddy
FROM caddy:2-alpine

# Copy built Flutter web files
COPY --from=build /app/build/web /usr/share/caddy

# Copy Caddy configuration
COPY Caddyfile /etc/caddy/Caddyfile

# Expose port
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost/ || exit 1
