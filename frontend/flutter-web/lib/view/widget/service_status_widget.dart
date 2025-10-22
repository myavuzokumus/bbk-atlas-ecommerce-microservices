import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/models/service_health.dart';
import '../../core/providers/system_health_provider.dart';

class ServiceStatusWidget extends ConsumerWidget {
  const ServiceStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthState = ref.watch(systemHealthProvider);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '📈 Service Status',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  ref.read(systemHealthProvider.notifier).refresh();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          healthState.when(
            data: (health) => _buildServiceGrid(health.services),
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (error, _) => _buildServiceGrid([
              ServiceHealthItem(
                name: 'Connection Error',
                status: 'Cannot reach API Gateway',
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceGrid(List<ServiceHealthItem> services) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: services.map((service) => _buildServiceChip(service)).toList(),
    );
  }

  Widget _buildServiceChip(ServiceHealthItem service) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: service.isHealthy
            ? AppTheme.successColor.withValues(alpha: 0.1)
            : AppTheme.errorColor.withValues(alpha: 0.1),
        border: Border.all(
          color:
              service.isHealthy ? AppTheme.successColor : AppTheme.errorColor,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            service.isHealthy ? Icons.check_circle : Icons.error,
            color:
                service.isHealthy ? AppTheme.successColor : AppTheme.errorColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                service.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                service.status,
                style: TextStyle(
                  fontSize: 12,
                  color: service.isHealthy
                      ? AppTheme.successColor
                      : AppTheme.errorColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
