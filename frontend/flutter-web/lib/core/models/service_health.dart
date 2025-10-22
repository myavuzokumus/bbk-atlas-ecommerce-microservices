class ServiceHealthItem {
  final String name;
  final String status;
  final bool isHealthy;

  ServiceHealthItem({
    required this.name,
    required this.status,
  }) : isHealthy = status == 'healthy';

  factory ServiceHealthItem.fromJson(String name, String status) {
    return ServiceHealthItem(
      name: name,
      status: status,
    );
  }
}

class SystemHealthModel {
  final List<ServiceHealthItem> services;
  final bool allHealthy;

  SystemHealthModel({
    required this.services,
  }) : allHealthy = services.every((s) => s.isHealthy);

  factory SystemHealthModel.empty() {
    return SystemHealthModel(services: []);
  }

  factory SystemHealthModel.error() {
    return SystemHealthModel(
      services: [
        ServiceHealthItem(
          name: 'Connection Error',
          status: 'Cannot reach API Gateway',
        ),
      ],
    );
  }
}
