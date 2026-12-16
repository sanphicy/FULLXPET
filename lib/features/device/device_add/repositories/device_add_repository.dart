import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:fullxpet/common/providers/user_provider.dart';
import 'package:fullxpet/common/repositories/home_repository.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/core/network/api_endpoints.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/models/product_dto.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';
import '../models/discovered_device.dart';

typedef ProductDtoList = List<ProductDto>;
typedef JsonMap = Map<String, dynamic>;

/// 云端绑定轮询控制器：支持前台唤醒立即探测、动态插入高优先级 MAC、取消中断
class BindPollingController {
  final bool Function()? _externalIsCancelled;
  bool _cancelled = false;
  final List<String> _priorityMacs = [];
  Completer<void>? _sleepCompleter;

  BindPollingController({bool Function()? externalIsCancelled}) : _externalIsCancelled = externalIsCancelled;

  bool get isCancelled => _cancelled || (_externalIsCancelled?.call() ?? false);

  /// 收到设备晚到的真实 Wi-Fi MAC 时，置顶到候选队首并立刻唤醒下一次探测
  void prioritizeMac(String mac) {
    final clean = mac.trim().toUpperCase();
    if (clean.isEmpty) return;
    final noColon = clean.replaceAll(':', '');
    _priorityMacs.remove(noColon);
    _priorityMacs.remove(clean);
    if (noColon != clean) {
      _priorityMacs.insert(0, noColon);
    }
    _priorityMacs.insert(0, clean);
    wakeUp();
  }

  /// 取出一个待优先探测的 MAC（无则返回 null）
  String? takePriorityMac() {
    if (_priorityMacs.isEmpty) return null;
    return _priorityMacs.removeAt(0);
  }

  /// 切回前台或收到新状态时立即中断当前等待间隔，马上发起下一轮探测
  void wakeUp() {
    final completer = _sleepCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  /// 主动取消当前轮询
  void cancel() {
    _cancelled = true;
    wakeUp();
  }

  /// 可被 wakeUp() / cancel() 立即打断的等待间隔
  Future<void> sleep(Duration duration) async {
    if (isCancelled) return;
    final completer = Completer<void>();
    _sleepCompleter = completer;
    final timer = Timer(duration, () {
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future;
    timer.cancel();
    if (identical(_sleepCompleter, completer)) {
      _sleepCompleter = null;
    }
  }
}

class DeviceAddRepository {
  static const Duration _kBindRequestTimeout = Duration(seconds: 8);

  final Dio _dio = locator<ApiClient>().dio;
  final DeviceRepository _deviceRepo = locator<DeviceRepository>();
  final HomeRepository _homeRepo = locator<HomeRepository>();

  /// 直接读取全局 DeviceRepository 的底表 1 (产品缓存表)
  ProductDtoList get cachedProducts => _deviceRepo.cachedProducts;

  /// 1. 复用全局 DeviceRepository 拉取并缓存产品列表
  Future<ProductDtoList> fetchProductList({bool forceRefresh = false}) async {
    try {
      return await _deviceRepo.fetchProducts(forceRefresh: forceRefresh);
    } catch (e) {
      debugPrint("拉取产品列表失败: $e");
      return _deviceRepo.cachedProducts;
    }
  }

  /// 2. 复用底表 1：拿骏云广播 2 字节短 ID (productShortId) 查找产品 DTO
  ProductDto? findProductByShortId(String shortId) => _deviceRepo.findProductByShortId(shortId);

  /// 3. 复用底表 1：拿完整 productId 查找产品 DTO
  ProductDto? findProductByFullId(String productId) => _deviceRepo.getProduct(productId);

  /// 4. 构建扫描列表设备：区分 junvine 与 hooget 配网方式
  DiscoveredDevice buildDiscoveredDevice({
    required String id,
    required String name,
    required int rssi,
    required BluetoothDevice device,
    required String parsedMac,
    required String parsedShortPid,
  }) {
    if (parsedShortPid.isNotEmpty) {
      final matchedProduct = findProductByShortId(parsedShortPid);
      final resolvedPid = matchedProduct?.productId ?? '';

      return DiscoveredDevice(
        id: id,
        name: name,
        rssi: rssi,
        device: device,
        mac: parsedMac,
        shortPid: parsedShortPid,
        pid: resolvedPid,
        iconUrl: matchedProduct?.thumbnailUrl,
        fallbackAsset: HoogetProductCatalog.resolveFallbackAsset(name, resolvedPid),
        provisionMode: ProvisionMode.junvine,
      );
    }

    final hardcodedPid = HoogetProductCatalog.matchProductIdByName(name);
    final matchedProduct = findProductByFullId(hardcodedPid);

    return DiscoveredDevice(
      id: id,
      name: name,
      rssi: rssi,
      device: device,
      mac: parsedMac,
      shortPid: '',
      pid: hardcodedPid,
      iconUrl: matchedProduct?.thumbnailUrl,
      fallbackAsset: HoogetProductCatalog.resolveFallbackAsset(name, hardcodedPid),
      provisionMode: ProvisionMode.hooget,
    );
  }

  /// 5. 获取设备 MQTT / 注册地址（hooget 拼接 mqtts://，junvine 不拼前缀）
  Future<String?> getDeviceMqttRui({required ProvisionMode mode}) async {
    final String countryCode = locator<UserProvider>().user.countryCode;
    try {
      final payload = {"countryCode": countryCode, "clientAppId": "fullxpet"};
      final response = await _dio.get(ApiEndpoints.mqttUri, queryParameters: payload);
      final data = response.data;
      if (data is Map) {
        if (data['deviceMqttEndpoint'] != null && data['deviceMqttPort'] != null) {
          final endpoint = data['deviceMqttEndpoint'];
          final port = data['deviceMqttPort'];
          if (mode == ProvisionMode.hooget) {
            return "mqtts://$endpoint:$port";
          }
          return "$endpoint:$port";
        }
      }
      return null;
    } catch (e) {
      debugPrint("获取设备MQTT配置异常: $e");
      return null;
    }
  }

  /// 生成候选 MAC 队列（兼容 BLE MAC 与 Wi-Fi MAC 末字节偏移 ±1 / ±2）
  List<String> _buildCandidateMacs(String baseMac) {
    final clean = baseMac.trim().toUpperCase();
    if (clean.isEmpty) return [];

    final Set<String> candidates = {clean, clean.replaceAll(':', '')};
    final parts = clean.split(':');
    if (parts.length == 6) {
      final int? lastByte = int.tryParse(parts[5], radix: 16);
      if (lastByte != null) {
        for (final int delta in [-2, -1, 1, 2]) {
          final int derived = (lastByte + delta) & 0xFF;
          final String derivedHex = derived.toRadixString(16).padLeft(2, '0').toUpperCase();
          final String withColons = [...parts.sublist(0, 5), derivedHex].join(':');
          candidates.add(withColons);
          candidates.add(withColons.replaceAll(':', ''));
        }
      }
    }
    return candidates.toList();
  }

  /// 从云端绑定接口响应中提取真实 deviceId
  String? _extractCloudDeviceId(dynamic data) {
    if (data is! Map) return null;
    final dynamic direct = data['deviceId'] ?? data['id'];
    if (direct != null && direct.toString().trim().isNotEmpty) {
      return direct.toString().trim();
    }
    final dynamic nested = data['data'];
    if (nested is Map) {
      final dynamic nestedId = nested['deviceId'] ?? nested['id'];
      if (nestedId != null && nestedId.toString().trim().isNotEmpty) {
        return nestedId.toString().trim();
      }
    }
    return null;
  }

  /// 判断绑定接口异常是否为不可重试的鉴权 / 权限错误（同时兼容 HTTP 状态码与业务层 ApiException.code）
  bool _isNonRetryableBindError(Object error) {
    if (error is DioException) {
      final httpStatus = error.response?.statusCode;
      if (httpStatus == 401 || httpStatus == 403) return true;
    }
    final apiErr = ApiException.from(error);
    final codeStr = apiErr.code?.toString() ?? '';
    return codeStr == '401' || codeStr.startsWith('401') || codeStr == '403';
  }

  /// 6. 向云端轮询绑定设备（支持动态置顶新 MAC、回前台立即唤醒、短单次超时与诊断日志输出）
  Future<({bool success, String? deviceId})> bindDeviceToCloud({
    required String mac,
    required String pid,
    required String nickname,
    required ProvisionMode mode,
    bool Function()? isCancelled,
    BindPollingController? controller,
    Duration? maxDuration,
    void Function(String log)? onLog,
  }) async {
    final BindPollingController pollCtrl = controller ?? BindPollingController(externalIsCancelled: isCancelled);
    bool cancelled() => pollCtrl.isCancelled;

    final String cleanMac = mac.trim();
    final String cleanPid = pid.trim();
    if (cleanMac.isEmpty || cleanPid.isEmpty || cancelled()) {
      onLog?.call("【绑定拦截】MAC($cleanMac) 或 PID($cleanPid) 为空或已取消");
      return (success: false, deviceId: null);
    }

    try {
      final homeAndRoom = await _homeRepo.getDefaultHomeAndRoom();
      if (cancelled()) return (success: false, deviceId: null);

      final String homeId = homeAndRoom.homeId;
      final String roomId = homeAndRoom.roomId;
      if (homeId.isEmpty || cancelled()) {
        onLog?.call("【绑定拦截】未获取到有效家庭 homeId");
        return (success: false, deviceId: null);
      }

      final String effectiveNickname = nickname.isNotEmpty ? nickname : DiscoveredDevice.kUnifiedBrandPrefix;
      final Options reqOptions = Options(sendTimeout: _kBindRequestTimeout, receiveTimeout: _kBindRequestTimeout);

      final bool isHooget = mode == ProvisionMode.hooget;
      final Duration totalWindow =
          maxDuration ?? (isHooget ? const Duration(seconds: 60) : const Duration(seconds: 55));
      final Duration pollInterval = isHooget ? const Duration(seconds: 3) : const Duration(seconds: 2);
      final List<String> macCandidates = isHooget ? [cleanMac] : _buildCandidateMacs(cleanMac);

      final DateTime endTime = DateTime.now().add(totalWindow);
      int attempt = 0;

      while (DateTime.now().isBefore(endTime)) {
        if (cancelled()) return (success: false, deviceId: null);

        final String? priorityMac = pollCtrl.takePriorityMac();
        final String currentMac =
            priorityMac ??
            ((attempt < 2 || macCandidates.isEmpty) ? cleanMac : macCandidates[attempt % macCandidates.length]);

        try {
          final JsonMap bindPayload = {
            "hardwareId": currentMac,
            "productId": cleanPid,
            "roomId": roomId,
            "nickname": effectiveNickname,
            "bindSource": Platform.isAndroid ? "android" : "ios",
            "locallyBound": false,
          };

          final res = await _dio.post(ApiEndpoints.deviceBind(homeId), data: bindPayload, options: reqOptions);
          final cloudId = _extractCloudDeviceId(res.data);
          debugPrint("【绑定成功】生效 hardwareId: $currentMac, productId: $cleanPid, cloudDeviceId: $cloudId");
          return (success: !cancelled(), deviceId: cloudId);
        } catch (e) {
          final apiErr = ApiException.from(e);
          if (_isNonRetryableBindError(e)) {
            onLog?.call("【绑定终止】鉴权或权限异常(${apiErr.code}): ${apiErr.message}");
            return (success: false, deviceId: null);
          }
          // 仅在第 1 次或每 3 次轮询记录一次诊断日志，避免刷屏同时保留完整排查线索
          if (attempt == 0 || attempt % 3 == 0 || priorityMac != null) {
            onLog?.call("绑定探测 #${attempt + 1} ($currentMac): ${apiErr.code ?? '-'} ${apiErr.message}");
          }
        }

        attempt++;
        if (cancelled() || !DateTime.now().isBefore(endTime)) break;
        await pollCtrl.sleep(pollInterval);
      }

      return (success: false, deviceId: null);
    } catch (e) {
      onLog?.call("绑定流程异常: ${ApiException.from(e).message}");
      return (success: false, deviceId: null);
    }
  }
}
