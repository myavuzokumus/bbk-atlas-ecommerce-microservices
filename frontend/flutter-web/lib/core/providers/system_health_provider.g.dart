// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'system_health_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SystemHealth)
const systemHealthProvider = SystemHealthProvider._();

final class SystemHealthProvider
    extends $AsyncNotifierProvider<SystemHealth, SystemHealthModel> {
  const SystemHealthProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'systemHealthProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$systemHealthHash();

  @$internal
  @override
  SystemHealth create() => SystemHealth();
}

String _$systemHealthHash() => r'adf54f90db24230565244f80b149065bf7f2bef7';

abstract class _$SystemHealth extends $AsyncNotifier<SystemHealthModel> {
  FutureOr<SystemHealthModel> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref =
        this.ref as $Ref<AsyncValue<SystemHealthModel>, SystemHealthModel>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<SystemHealthModel>, SystemHealthModel>,
        AsyncValue<SystemHealthModel>,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}
