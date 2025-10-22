import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import 'widget/feature_card.dart';
import 'widget/service_status_widget.dart';
import 'products_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 900),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 40),
                  _buildFeaturesGrid(context),
                  const SizedBox(height: 40),
                  const ServiceStatusWidget(),
                  const SizedBox(height: 30),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      children: [
        Text(
          '🚀 ${AppConstants.appName}',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        SizedBox(height: 12),
        Text(
          AppConstants.appSubtitle,
          style: TextStyle(
            fontSize: 20,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturesGrid(BuildContext context) {
    final links = AppConstants.externalLinks;
    final features = [
      {
        'icon': '🛒',
        'title': 'Alışveriş',
        'description': 'Ürünleri görüntüle ve sepete ekle',
        'isInternal': true,
      },
      {
        'icon': '⚡',
        'title': 'GraphQL',
        'description': 'GraphQL Playground',
        'url': links[0]['url']!,
      },
      {
        'icon': '🔧',
        'title': 'Traefik',
        'description': 'Reverse proxy dashboard',
        'url': links[1]['url']!,
      },
      {
        'icon': '📊',
        'title': 'Grafana',
        'description': 'Sistem metrikleri ve monitoring',
        'url': links[2]['url']!,
      },
      {
        'icon': '🐰',
        'title': 'RabbitMQ',
        'description': 'Message queue yönetimi',
        'url': links[3]['url']!,
      },
      {
        'icon': '🗄️',
        'title': 'Couchbase',
        'description': 'Veritabanı yönetimi',
        'url': links[4]['url']!,
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 6 : 3;
        final aspectRatio = constraints.maxWidth > 600 ? 1.2 : 1.0;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: aspectRatio,
          ),
          itemCount: features.length,
          itemBuilder: (context, index) {
            final feature = features[index];
            return InkWell(
              onTap: () {
                if (feature['isInternal'] == true) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ProductsScreen()),
                  );
                } else {
                  _launchUrl(feature['url']! as String);
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: FeatureCard(
                icon: feature['icon']! as String,
                title: feature['title']! as String,
                description: feature['description']! as String,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFooter() {
    return const Text(
      'Atlas E-commerce Platform - Modern, Scalable, Secure',
      style: TextStyle(
        fontSize: 14,
        color: AppTheme.textSecondary,
      ),
      textAlign: TextAlign.center,
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
