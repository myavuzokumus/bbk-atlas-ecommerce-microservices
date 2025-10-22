import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../constants/app_constants.dart';
import '../models/service_health.dart';

part 'system_health_provider.g.dart';

@riverpod
class SystemHealth extends _$SystemHealth {
  Timer? _timer;

  @override
  Future<SystemHealthModel> build() async {
    ref.onDispose(() {
      _timer?.cancel();
    });

    _startPeriodicCheck();
    return await _checkHealth();
  }

  void _startPeriodicCheck() {
    _timer = Timer.periodic(AppConstants.healthCheckInterval, (_) {
      ref.invalidateSelf();
    });
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _checkHealth());
  }

  Future<SystemHealthModel> _checkHealth() async {
    try {
      final response = await http
          .get(
            Uri.parse(AppConstants.servicesHealthEndpoint),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // API Gateway'den gelen response'u parse et
        if (data['services'] != null) {
          final servicesMap = data['services'] as Map<String, dynamic>;

          final services = servicesMap.entries
              .map((e) => ServiceHealthItem.fromJson(e.key, e.value.toString()))
              .toList();

          return SystemHealthModel(services: services);
        } else {
          // Beklenmeyen response formatı
          return SystemHealthModel.error();
        }
      } else {
        // API Gateway'e ulaşıldı ama hata döndü (500, 503, vs.)
        return SystemHealthModel.error();
      }
    } on TimeoutException {
      // Timeout - API Gateway'e ulaşılamadı
      return SystemHealthModel.error();
    } on http.ClientException {
      // Connection refused - API Gateway çalışmıyor
      return SystemHealthModel.error();
    } catch (e) {
      // Diğer network hataları veya parsing hataları
      // API Gateway'e ulaşılamadı
      return SystemHealthModel.error();
    }
  }
}
