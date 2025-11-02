class AppConstants {
  static const String appName = 'Atlas';
  static const String appSubtitle = 'Modern E-commerce Platform';

  // Runtime auto-detection: accessing from localhost or production domain?
  static String get apiBaseUrl {
    // Use build time override if available
    const buildTimeUrl = String.fromEnvironment('API_BASE_URL');
    if (buildTimeUrl.isNotEmpty) {
      return buildTimeUrl;
    }

    // Get current URL with Uri.base at runtime (for web)
    final currentUrl = Uri.base;
    final host = currentUrl.host;

    // Production domain check - Get from FULL_DOMAIN environment variable at build time
    const productionDomain = String.fromEnvironment('FULL_DOMAIN',
        defaultValue: 'atlas.your-domain.com');
    if (host.contains(productionDomain)) {
      return 'https://$productionDomain';
    }

    // Localhost or other cases
    if (host == 'localhost' || host == '127.0.0.1') {
      return 'http://localhost';
    }

    // IP address or another domain
    final scheme = currentUrl.scheme;
    return '$scheme://$host';
  }

  static String get apiEndpoint => '$apiBaseUrl/graphql';
  static String get healthEndpoint => '$apiBaseUrl/health';
  static String get servicesHealthEndpoint => '$apiBaseUrl/health/services';

  // Are we running in production or localhost?
  static bool get isProduction {
    final host = Uri.base.host;
    const productionDomain = String.fromEnvironment('FULL_DOMAIN',
        defaultValue: 'atlas.your-domain.com');
    return host.contains(productionDomain);
  }

  static const Duration healthCheckInterval = Duration(seconds: 30);

  static const List<Map<String, String>> features = [
    {
      'icon': '🔧',
      'title': 'Microservices',
      'description': 'Scalable architecture with independent services',
    },
    {
      'icon': '⚡',
      'title': 'GraphQL API',
      'description': 'Efficient data fetching with single endpoint',
    },
    {
      'icon': '📊',
      'title': 'Real-time Monitoring',
      'description': 'Comprehensive metrics and observability',
    },
    {
      'icon': '🔒',
      'title': 'Secure Payments',
      'description': 'Reliable payment processing system',
    },
  ];

  static List<Map<String, String>> get externalLinks {
    if (isProduction) {
      // Production: Subdomain-based routing via Traefik
      const fullDomain = String.fromEnvironment('FULL_DOMAIN',
          defaultValue: 'atlas.your-domain.com');
      const domain =
          String.fromEnvironment('DOMAIN', defaultValue: 'your-domain.com');
      const subdomainPrefix =
          String.fromEnvironment('SUBDOMAIN_PREFIX', defaultValue: 'atlas');

      return [
        {
          'title': 'GraphQL Playground',
          'url': 'https://$fullDomain/graphql',
        },
        {
          'title': 'Traefik Dashboard',
          'url': 'https://traefik-$subdomainPrefix.$domain',
        },
        {
          'title': 'Grafana Monitoring',
          'url': 'https://$fullDomain/monitoring',
        },
        {
          'title': 'RabbitMQ Management',
          'url': 'https://rabbitmq-$subdomainPrefix.$domain',
        },
        {
          'title': 'Couchbase Management',
          'url': 'https://couchbase-$subdomainPrefix.$domain',
        },
      ];
    } else {
      // Localhost: Path-based routing via Traefik
      return [
        {
          'title': 'GraphQL Playground',
          'url': 'http://localhost/graphql',
        },
        {
          'title': 'Traefik Dashboard',
          'url': 'http://localhost:8080',
        },
        {
          'title': 'Grafana Monitoring',
          'url': 'http://localhost:3000/monitoring',
        },
        {
          'title': 'RabbitMQ Management',
          'url': 'http://localhost:15672',
        },
        {
          'title': 'Couchbase Management',
          'url': 'http://localhost:8091',
        },
      ];
    }
  }
}
