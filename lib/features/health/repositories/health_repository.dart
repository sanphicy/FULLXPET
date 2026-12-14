import 'package:dio/dio.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/common/repositories/home_repository.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/core/network/api_endpoints.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/features/health/models/health_stats_dto.dart';
import 'package:fullxpet/locator.dart';

class HealthRepository {
  final Dio _dio = locator<ApiClient>().dio;
  final HomeRepository _homeRepo = locator<HomeRepository>();
  final DeviceRepository _deviceRepo = locator<DeviceRepository>();

  Future<HealthStatsDto> getDeviceHealthStats({
    required String deviceId,
    required HealthPeriod period,
    required String anchorDate,
    required bool includeHourly,
  }) async {
    // 优先从设备底表读取 homeId（兼容多家庭），缺失时统一回退至全局 HomeRepository
    var homeId = _deviceRepo.getDeviceBasic(deviceId)?.homeId ?? '';
    if (homeId.isEmpty) {
      homeId = await _homeRepo.getDefaultHomeId();
    }
    if (homeId.isEmpty) {
      throw ApiException(
        message: locator<LocaleProvider>().l10n.homeInfoFailed,
      );
    }

    final res = await _dio.get(
      ApiEndpoints.deviceHealthStats(homeId, deviceId),
      queryParameters: {
        'period': period.apiValue,
        'anchorDate': anchorDate,
        'includeHourly': includeHourly.toString(),
      },
    );

    final data = res.data is Map<String, dynamic>
        ? res.data as Map<String, dynamic>
        : const <String, dynamic>{};
    return HealthStatsDto.fromJson(data);
  }
}
