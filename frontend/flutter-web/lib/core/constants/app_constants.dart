class AppConstants {
  static const String appName = 'Atlas';
  static const String appSubtitle = 'Modern E-commerce Platform';

  // Runtime'da otomatik algılama: localhost'tan mı yoksa production domain'den mi erişiliyor?
  static String get apiBaseUrl {
    // Build time override varsa onu kullan
    const buildTimeUrl = String.fromEnvironment('API_BASE_URL');
    if (buildTimeUrl.isNotEmpty) {
      return buildTimeUrl;
    }

    // Runtime'da Uri.base ile mevcut URL'i al (web için)
    final currentUrl = Uri.base;
    final host = currentUrl.host;

    // Production domain kontrolü
    if (host.contains('atlas.sc-riber.com')) {
      return 'https://atlas.sc-riber.com';
    }

    // Localhost veya diğer durumlar
    if (host == 'localhost' || host == '127.0.0.1') {
      return 'http://localhost';
    }

    // IP adresi veya başka bir domain
    final scheme = currentUrl.scheme;
    return '$scheme://$host';
  }

  static String get apiEndpoint => '$apiBaseUrl/graphql';
  static String get healthEndpoint => '$apiBaseUrl/health';
  static String get servicesHealthEndpoint => '$apiBaseUrl/health/services';

  // Production'da mı yoksa localhost'ta mı çalışıyoruz?
  static bool get isProduction {
    final host = Uri.base.host;
    return host.contains('atlas.sc-riber.com');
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
      return [
        {
          'title': 'GraphQL Playground',
          'url': 'https://atlas.sc-riber.com/graphql',
        },
        {
          'title': 'Traefik Dashboard',
          'url': 'https://traefik-atlas.sc-riber.com',
        },
        {
          'title': 'Grafana Monitoring',
          'url': 'https://atlas.sc-riber.com/monitoring',
        },
        {
          'title': 'RabbitMQ Management',
          'url': 'https://rabbitmq-atlas.sc-riber.com',
        },
        {
          'title': 'Couchbase Management',
          'url': 'https://couchbase-atlas.sc-riber.com',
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
