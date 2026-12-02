import 'package:dio/dio.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/core/network/api_endpoints.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/health/models/health_stats_dto.dart';
import 'package:fullxpet/features/pet/repositories/pet_repository.dart';
import 'package:fullxpet/locator.dart';

class HealthRepository {
  final Dio _dio = locator<ApiClient>().dio;
  final PetRepository _petRepo = locator<PetRepository>();

  Future<HealthStatsDto> getDeviceHealthStats({
    required String deviceId,
    required HealthPeriod period,
    required String anchorDate,
    required bool includeHourly,
  }) async {
    final homeId = await _petRepo.getDefaultHomeId();
    if (homeId.isEmpty) {
      throw const ApiException(message: '未找到有效的家庭信息');
    }

    final res = await _dio.get(
      ApiEndpoints.deviceHealthStats(homeId, deviceId),
      queryParameters: {'period': period.apiValue, 'anchorDate': anchorDate, 'includeHourly': includeHourly.toString()},
    );

    final data = res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const <String, dynamic>{};
    return HealthStatsDto.fromJson(data);
  }
}
