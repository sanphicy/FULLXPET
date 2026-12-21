import 'package:dio/dio.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/common/repositories/home_repository.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/core/network/api_endpoints.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';
import '../models/feeder_event_dto.dart';

/// 喂食器设备事件数据仓库（封装列表分页查询与单条签名 URL 刷新）
class FeederEventRepository {
  final Dio _dio = locator<ApiClient>().dio;
  final DeviceRepository _deviceRepo = locator<DeviceRepository>();
  final HomeRepository _homeRepo = locator<HomeRepository>();

  /// 优先从设备底表读取 homeId（兼容多家庭），缺失时统一回退至全局 HomeRepository
  Future<String> _resolveHomeId(String deviceId) async {
    String homeId = _deviceRepo.getDeviceBasic(deviceId)?.homeId ?? '';
    if (homeId.isEmpty) {
      homeId = await _homeRepo.getDefaultHomeId();
    }
    if (homeId.isEmpty) {
      throw ApiException(message: locator<LocaleProvider>().l10n.homeInfoFailed);
    }
    return homeId;
  }

  Map<String, dynamic> _unwrapMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      if (raw['data'] is Map) {
        return Map<String, dynamic>.from(raw['data'] as Map);
      }
      return raw;
    }
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      if (map['data'] is Map) {
        return Map<String, dynamic>.from(map['data'] as Map);
      }
      return map;
    }
    throw ApiException(message: locator<LocaleProvider>().l10n.serverFormatError);
  }

  /// 分页查询指定时间范围内的设备事件列表
  Future<FeederEventPageDto> fetchEventClips({
    required String deviceId,
    required String fromIsoUtc,
    required String toIsoUtc,
    int page = 0,
    int pageSize = 20,
    String? type,
    String? petId,
  }) async {
    final homeId = await _resolveHomeId(deviceId);
    final query = <String, dynamic>{
      'from': fromIsoUtc,
      'to': toIsoUtc,
      'page': page,
      'pageSize': pageSize,
      if (type != null && type.trim().isNotEmpty) 'type': type.trim(),
      if (petId != null && petId.trim().isNotEmpty) 'petId': petId.trim(),
    };

    final res = await _dio.get(ApiEndpoints.homeEventClips(homeId), queryParameters: query);
    return FeederEventPageDto.fromJson(_unwrapMap(res.data));
  }

  /// 查询单条事件详情（主要用于 playUrl / thumbUrl 签名过期后的续期刷新）
  Future<FeederEventDto> fetchEventClipDetail(String clipId) async {
    final res = await _dio.get(ApiEndpoints.eventClipDetail(clipId));
    return FeederEventDto.fromJson(_unwrapMap(res.data));
  }
}
