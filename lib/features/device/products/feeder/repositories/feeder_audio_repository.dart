import 'package:dio/dio.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/common/repositories/home_repository.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/core/network/api_endpoints.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';
import '../models/feeder_audio_dto.dart';

class FeederAudioRepository {
  final Dio _dio = locator<ApiClient>().dio;
  final DeviceRepository _deviceRepo = locator<DeviceRepository>();
  final HomeRepository _homeRepo = locator<HomeRepository>();

  /// 优先从底表 2 拿 homeId，缺失时统一回退至全局 HomeRepository
  Future<String> _resolveHomeId(String deviceId) async {
    String homeId = _deviceRepo.getDeviceBasic(deviceId)?.homeId ?? '';
    if (homeId.isEmpty) {
      homeId = await _homeRepo.getDefaultHomeId();
    }
    if (homeId.isEmpty) {
      throw ApiException(
        message: locator<LocaleProvider>().l10n.homeInfoFailed,
      );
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
    throw ApiException(
      message: locator<LocaleProvider>().l10n.serverFormatError,
    );
  }

  /// 1. 上传音频文件 (POST .../audios/files)
  Future<FeederAudioUploadDto> uploadAudioFile({
    required String deviceId,
    required String filePath,
    required int durationMs,
  }) async {
    final homeId = await _resolveHomeId(deviceId);
    final fileName = filePath.split(RegExp(r'[/\\]')).last;

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
      'durationMs': durationMs.toString(),
    });

    final res = await _dio.post(
      ApiEndpoints.deviceAudioFiles(homeId, deviceId),
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    final dto = FeederAudioUploadDto.fromJson(_unwrapMap(res.data));
    if (dto.mediaAssetId.isEmpty) {
      throw ApiException(
        message: locator<LocaleProvider>().l10n.audioUploadFailed,
      );
    }
    return dto;
  }

  /// 2. 新增设备音频并下发同步 (POST .../audios)
  Future<FeederAudioItemDto> createDeviceAudio({
    required String deviceId,
    required String mediaAssetId,
    required String name,
  }) async {
    final homeId = await _resolveHomeId(deviceId);
    final res = await _dio.post(
      ApiEndpoints.deviceAudios(homeId, deviceId),
      data: {'mediaAssetId': mediaAssetId, 'name': name},
    );
    return FeederAudioItemDto.fromJson(_unwrapMap(res.data));
  }

  /// 3. 查询设备音频列表 (GET .../audios)
  Future<List<FeederAudioItemDto>> fetchAudioList(String deviceId) async {
    final homeId = await _resolveHomeId(deviceId);
    final res = await _dio.get(ApiEndpoints.deviceAudios(homeId, deviceId));
    final data = _unwrapMap(res.data);
    final items = data['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map>()
        .map((e) => FeederAudioItemDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// 4. 查询单条音频同步状态 (GET .../audios/{audioId}/sync-status)
  Future<FeederAudioSyncStatusDto> fetchSyncStatus({
    required String deviceId,
    required String audioId,
  }) async {
    final homeId = await _resolveHomeId(deviceId);
    final res = await _dio.get(
      ApiEndpoints.deviceAudioSyncStatus(homeId, deviceId, audioId),
    );
    return FeederAudioSyncStatusDto.fromJson(_unwrapMap(res.data));
  }

  /// 5. 修改设备音频名称 (PATCH .../audios/{audioId})
  Future<String> renameAudio({
    required String deviceId,
    required String audioId,
    required String newName,
  }) async {
    final homeId = await _resolveHomeId(deviceId);
    final res = await _dio.patch(
      ApiEndpoints.deviceAudioItem(homeId, deviceId, audioId),
      data: {'name': newName},
    );
    final data = _unwrapMap(res.data);
    return data['name']?.toString() ?? newName;
  }

  /// 6. 删除设备音频 (DELETE .../audios/{audioId})
  Future<void> deleteAudio({
    required String deviceId,
    required String audioId,
  }) async {
    final homeId = await _resolveHomeId(deviceId);
    await _dio.delete(ApiEndpoints.deviceAudioItem(homeId, deviceId, audioId));
  }
}
