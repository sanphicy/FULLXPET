import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fullxpet/common/repositories/home_repository.dart';
import 'package:fullxpet/core/hardware/mqtt_manager.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/core/network/api_endpoints.dart';
import 'package:fullxpet/core/utils/uuids_tool.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/models/device_hardware_info.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/features/device/models/device_properties_dto.dart';
import 'package:fullxpet/features/device/models/mqtt_attr_report_dto.dart';
import 'package:fullxpet/features/device/models/product_dto.dart';
import 'package:fullxpet/features/device/models/feeder_live_info.dart';
import 'package:fullxpet/features/device/products/litter_box/models/device_thing_model.dart';
import 'package:fullxpet/locator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fullxpet/features/device/models/device_log.dart';

typedef JsonMap = Map<String, dynamic>;
typedef ProductCacheMap = Map<String, ProductDto>;
typedef DeviceBasicCacheMap = Map<String, DeviceItemDto>;
typedef DpidValueMap = Map<String, dynamic>;
typedef DeviceDpidCacheMap = Map<String, DpidValueMap>;
typedef DeviceHardwareCacheMap = Map<String, DeviceHardwareInfo>;

typedef ProductDtoList = List<ProductDto>;
typedef DeviceItemDtoList = List<DeviceItemDto>;
typedef CommandAttrList = List<JsonMap>;

/// 设备属性快照拉取入口策略
enum PropertySyncPolicy {
  /// 仅当底表 3 为空、设备离线或待重连补偿时拉取（首页首次预拉取）
  ifMissing,

  /// 底表 3 已有数据 + MQTT 在线 + 非待重连补偿 + 未超 TTL 时直接复用底表 3，不发 HTTP（默认，进设备页）
  whenStale,

  /// App 切后台返回前台时的静默补偿拉取（仍受单 DP 防倒流合并与 30 秒在线护盾保护）
  backgroundCompensate,

  /// MQTT 断线重连后的补偿拉取（合并断线期漏包）
  reconnectCompensate,

  /// 强制拉取（首页下拉刷新 / 指令失败回滚 / 6 秒超时兜底 / OTA 轮询），仍受单 DP 防倒流保护
  forceRefresh,
}

enum _DpidSource { snapshot, mqtt }

/// 底表 3 单字段新鲜度元数据（用于单 DP 防快照倒流裁决）
class _DpidEntry {
  final dynamic value;
  final _DpidSource source;
  final int localUpdatedAtMs;
  final int? serverTsMs;
  final int mqttSessionEpoch;

  const _DpidEntry({
    required this.value,
    required this.source,
    required this.localUpdatedAtMs,
    this.serverTsMs,
    required this.mqttSessionEpoch,
  });
}

/// 猫砂盆今日如厕日志自统计快照（首页徽章与控制页共用唯一真相源）
class TodayToiletStats {
  final String dateKey;
  final int count;
  final int lastSeconds;

  const TodayToiletStats({required this.dateKey, required this.count, required this.lastSeconds});
}

/// 单条有效如厕流水（用于 10 秒防重与在途/落库延迟 MQTT 合并）
class _ToiletVisitRecord {
  final int tsMs;
  final int seconds;
  final int localReceivedAtMs;
  final bool fromMqtt;

  const _ToiletVisitRecord({
    required this.tsMs,
    required this.seconds,
    required this.localReceivedAtMs,
    required this.fromMqtt,
  });
}

/// 单台猫砂盆的今日统计内部缓存态
class _TodayToiletStatsState {
  final String dateKey;
  final List<_ToiletVisitRecord> records;
  final bool isSyncedFromLogs;
  final int lastSyncedAtMs;

  const _TodayToiletStatsState({
    required this.dateKey,
    required this.records,
    required this.isSyncedFromLogs,
    required this.lastSyncedAtMs,
  });

  TodayToiletStats toPublic() => TodayToiletStats(
    dateKey: dateKey,
    count: records.length,
    lastSeconds: records.isNotEmpty ? records.first.seconds : 0,
  );
}

class DeviceRepository {
  /// 空闲态默认保底刷新周期（5 分钟）
  static const Duration defaultPropertyTtl = Duration(minutes: 5);

  /// 设备运转中（如猫砂盆清理/抚平/清砂）短保底刷新周期（15 秒），避免冷启动过期运转态卡死
  static const Duration operatingPropertyTtl = Duration(seconds: 15);

  /// 刚收到 MQTT 上报后的在线护盾时长（30 秒内拦截滞后快照/列表把设备拍回离线）
  static const int _onlineShieldWindowMs = 30 * 1000;

  /// 同 MQTT 会话内抗轻度服务端时钟偏差保护窗（15 秒内要求快照时间戳领先 3 秒才覆写）
  static const int _clockSkewGuardWindowMs = 15 * 1000;
  static const int _clockSkewToleranceMs = 3 * 1000;

  /// 缺少有效服务端时间戳时的有限保护窗（20 秒内拒收快照，超期允许补偿修复）
  static const int _noTsProtectionWindowMs = 20 * 1000;

  /// 今日如厕统计单页条数、最大翻页兜底、重复上报防抖窗口（10 秒）与日志落库滞后保护窗（15 秒）
  static const int _toiletStatsPageSize = 100;
  static const int _toiletStatsMaxPages = 5;
  static const int _toiletDedupWindowMs = 10 * 1000;
  static const int _toiletLogLagWindowMs = 15 * 1000;

  final Dio _dio = locator<ApiClient>().dio;
  final MqttManager _mqttManager = locator<MqttManager>();
  final HomeRepository _homeRepo = locator<HomeRepository>();

  /// 底表 1：产品列表缓存表 (key = productId)
  final ProductCacheMap _productCache = {};

  /// 底表 2：设备列表基础信息缓存表 (key = deviceId)
  final DeviceBasicCacheMap _deviceBasicCache = {};

  /// 底表 3：单台设备 DPID 属性状态底表投影 (key = deviceId, value = {dpid: 清洗后的真实值})
  final DeviceDpidCacheMap _deviceDpidCache = {};

  /// 底表 3 元数据表：记录每个 (deviceId, dpid) 的来源、本地写入时间、服务端时间戳与 MQTT 会话代数
  final Map<String, Map<String, _DpidEntry>> _deviceDpidEntries = {};

  /// 单台设备最近一次成功拉取 HTTP 快照的本地毫秒时间戳
  final Map<String, int> _lastSnapshotFetchedAtMs = {};

  /// 单台设备最近一次收到 MQTT attr_report 的本地毫秒时间戳（用于 30 秒在线护盾）
  final Map<String, int> _lastMqttActiveAtMs = {};

  /// MQTT 断线重连后标记需做一次补偿拉取的设备 ID 集合
  final Set<String> _needsReconnectCompensate = {};

  /// MQTT 断线重连后标记需补刷今日如厕日志统计的猫砂盆 ID 集合
  final Set<String> _needsToiletStatsCompensate = {};

  /// 猫砂盆今日如厕日志自统计缓存 (key = deviceId)
  final Map<String, _TodayToiletStatsState> _todayToiletStatsCache = {};

  /// 附加底表：单台设备硬件与网络信息表 (key = deviceId, 存 ssid/rssi/mcuVersion/imei 等)
  final DeviceHardwareCacheMap _deviceHardwareCache = {};

  /// 设备数据变更广播流（发送变更的 deviceId；若列表整体刷新则发送 'ALL'）
  final StreamController<String> _deviceUpdateController = StreamController<String>.broadcast();
  Stream<String> get onDeviceUpdated => _deviceUpdateController.stream;

  final StreamController<({String deviceId, Set<String> dpids})> _dpidUpdateController =
      StreamController<({String deviceId, Set<String> dpids})>.broadcast();
  Stream<({String deviceId, Set<String> dpids})> get onDpidUpdated => _dpidUpdateController.stream;

  final StreamController<MqttAttrReportDto> _mqttAttrReportController = StreamController<MqttAttrReportDto>.broadcast();
  Stream<MqttAttrReportDto> get onMqttAttrReport => _mqttAttrReportController.stream;

  /// 透出 MQTT 断线重连成功事件（供当前打开的设备页立即触发 reconnectCompensate）
  Stream<int> get onMqttReconnected => _mqttManager.onReconnected;

  StreamSubscription<Map<String, dynamic>>? _mqttSub;
  StreamSubscription<int>? _mqttReconnectSub;
  final Set<String> _syncedDeviceIds = {};
  final Map<String, Future<DevicePropertiesDto?>> _inFlightPropertyRequests = {};
  final Map<String, Future<TodayToiletStats?>> _inFlightToiletStatsRequests = {};
  int _poolEpoch = 0;
  int _mqttConnectedSyncSeq = 0;
  static const String _kClientInstanceIdKey = 'client_instance_id';
  Future<String>? _clientInstanceIdFuture;
  String? _cachedClientInstanceId;
  static final RegExp _clientInstanceIdRegex = RegExp(
    r'^([0-9a-fA-F]{32}|[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})$',
  );

  DeviceRepository() {
    _startListeningMqtt();
    _mqttReconnectSub = _mqttManager.onReconnected.listen(_handleMqttReconnected);
  }

  void _handleMqttReconnected(int connectedEpoch) {
    // 断线重连后，标记所有已知设备待补偿，避免断线期间漏掉的 MQTT 消息导致状态停滞
    _needsReconnectCompensate
      ..addAll(_deviceBasicCache.keys)
      ..addAll(_deviceDpidCache.keys);
    _needsToiletStatsCompensate
      ..addAll(_todayToiletStatsCache.keys)
      ..addAll(_deviceBasicCache.values.where((d) => ProductConstants.isLitterBox(d.productId)).map((d) => d.deviceId));
  }

  /// 当前本地自然日键（yyyy-MM-dd），用于零点跨天自动归零
  String _todayDateKey([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// 解析 ISO UTC 时间戳为毫秒（兼容超过 6 位小数的纳秒时间戳）
  int? _parseIsoUtcMs(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final direct = DateTime.tryParse(trimmed);
    if (direct != null) return direct.toUtc().millisecondsSinceEpoch;
    final clamped = trimmed.replaceFirstMapped(RegExp(r'(\.\d{6})\d+'), (m) => m.group(1) ?? '');
    return DateTime.tryParse(clamped)?.toUtc().millisecondsSinceEpoch;
  }

  /// 安全提取正整数秒数（过滤 0 / 负数 / 非法值，屏蔽重启或 OTA 归零噪点）
  int _parsePositiveSeconds(dynamic raw) {
    if (raw == null) return 0;
    if (raw is int) return raw > 0 ? raw : 0;
    if (raw is num) {
      final v = raw.round();
      return v > 0 ? v : 0;
    }
    final str = raw.toString().trim();
    final v = int.tryParse(str) ?? double.tryParse(str)?.round() ?? 0;
    return v > 0 ? v : 0;
  }

  /// 判断新记录是否与已有列表重复（同秒数且时间差 <= 10 秒视为重复上报/落库时间微差）
  bool _isDuplicateToiletRecord(List<_ToiletVisitRecord> list, {required int tsMs, required int seconds}) {
    for (final r in list) {
      if (r.seconds == seconds && (r.tsMs - tsMs).abs() <= _toiletDedupWindowMs) {
        return true;
      }
    }
    return false;
  }

  /// 识别猫砂盆上线/重连全量属性上报包（避免把残留旧 208 误计为一次新如厕）
  /// 命中任意 1 个信号即视为全量同步包：
  /// 1. changedAttributes 为空（仅 functionalAttributes 有值）
  /// 2. 设备刚从离线翻在线（上线首包）
  /// 3. 同包夹带 Wi-Fi / IP / MAC / 固件版本 / 时区等静态硬件网络 DP
  bool _isLikelyLitterBoxFullSyncReport(MqttAttrReportDto report, {required bool wasOffline}) {
    if (report.changedAttributes.isEmpty) return true;
    if (wasOffline) return true;
    final changes = report.changedAttributes;
    return changes.containsKey(DeviceThingModel.deviceSsid.dpid) ||
        changes.containsKey(DeviceThingModel.deviceIp.dpid) ||
        changes.containsKey(DeviceThingModel.deviceMac.dpid) ||
        changes.containsKey(DeviceThingModel.deviceVersion.dpid) ||
        changes.containsKey(DeviceThingModel.timeZone.dpid);
  }

  /// 统一归一化服务端时间戳至 13 位毫秒（兼容 10 位秒、13 位毫秒、16 位微秒；非法或 <=0 返回 null）
  int? _normalizeServerTsMs(int? raw) {
    if (raw == null || raw <= 0) return null;
    if (raw < 100000000000) return raw * 1000;
    if (raw > 100000000000000) return raw ~/ 1000;
    return raw;
  }

  /// 30 秒在线护盾：刚收到 MQTT 上报的设备在保护期内（或晚于请求发车时间）不被过期 HTTP 的 online=false 拍回离线
  bool _shouldPreserveOnline(String deviceId, {required int requestStartedAtMs, required int nowMs}) {
    final int? lastMqttAt = _lastMqttActiveAtMs[deviceId];
    if (lastMqttAt == null) return false;
    return lastMqttAt >= requestStartedAtMs || (nowMs - lastMqttAt) < _onlineShieldWindowMs;
  }

  // ------------------- 同步读取底表方法 -------------------

  /// 【底表 1】获取所有缓存的产品列表
  ProductDtoList get cachedProducts => _productCache.values.toList();

  /// 【底表 1】根据完整 productId 获取产品 DTO
  ProductDto? getProduct(String productId) {
    if (productId.isEmpty) return null;
    final cleanId = productId.trim().toLowerCase();
    for (final p in _productCache.values) {
      if (p.productId.trim().toLowerCase() == cleanId) return p;
    }
    return null;
  }

  /// 【底表 1】根据蓝牙广播 2 字节短码 (productShortId) 查找产品 DTO
  ProductDto? findProductByShortId(String shortId) {
    if (shortId.isEmpty) return null;
    final cleanShort = shortId.trim().toLowerCase().replaceAll('0x', '');
    final String reversedShort = (cleanShort.length == 4)
        ? '${cleanShort.substring(2, 4)}${cleanShort.substring(0, 2)}'
        : cleanShort;

    for (final p in _productCache.values) {
      final apiShort = p.productShortId.trim().toLowerCase().replaceAll('0x', '');
      final apiFull = p.productId.trim().toLowerCase();
      if (apiShort.isNotEmpty && (apiShort == cleanShort || apiShort == reversedShort)) {
        return p;
      }
      if (apiFull.isNotEmpty && (apiFull.startsWith(cleanShort) || apiFull.startsWith(reversedShort))) {
        return p;
      }
    }
    return null;
  }

  /// 【底表 2】获取缓存的设备列表（按 sortOrder 排序）
  DeviceItemDtoList get cachedDeviceList =>
      _deviceBasicCache.values.toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  /// 【底表 2】根据 deviceId 获取单台设备基础信息 DTO
  DeviceItemDto? getDeviceBasic(String deviceId) => _deviceBasicCache[deviceId];

  /// 【底表 3】根据 deviceId 获取单台设备的全部 DPID 键值字典
  DpidValueMap getDeviceDpidMap(String deviceId) => _deviceDpidCache[deviceId] ?? const {};

  /// 【底表 3 单项】根据 deviceId 和 dpid 直接读取某个属性的值
  dynamic getDpidValue(String deviceId, String dpid) => _deviceDpidCache[deviceId]?[dpid];

  /// 【硬件表】根据 deviceId 获取单台设备的硬件与网络信息 (ssid/rssi/mcuVersion)
  DeviceHardwareInfo getDeviceHardwareInfo(String deviceId) =>
      _deviceHardwareCache[deviceId] ?? const DeviceHardwareInfo();

  /// 【今日如厕统计表】同步读取猫砂盆今日如厕次数与上次时长；跨天后自动返回 null（避免残留昨日旧值）
  TodayToiletStats? getTodayToiletStats(String deviceId) {
    final state = _todayToiletStatsCache[deviceId];
    if (state == null || state.dateKey != _todayDateKey()) return null;
    return state.toPublic();
  }

  // ------------------- HTTP 请求并自动写表方法 -------------------

  /// 拉取产品列表 -> 自动存入 _productCache（校验 _poolEpoch 防止切账号后旧响应回写）
  Future<ProductDtoList> fetchProducts({bool forceRefresh = false}) async {
    if (_productCache.isNotEmpty && !forceRefresh) {
      return cachedProducts;
    }
    final int epoch = _poolEpoch;
    final res = await _dio.get(ApiEndpoints.products);
    if (epoch != _poolEpoch) return cachedProducts;

    final data = res.data;
    if (data is Map) {
      final items = data['items'];
      if (items is List) {
        _productCache.clear();
        for (final raw in items) {
          if (raw is Map) {
            final dto = ProductDto.fromJson(JsonMap.from(raw));
            if (dto.productId.isNotEmpty) {
              _productCache[dto.productId] = dto;
            }
          }
        }
      }
    }
    return cachedProducts;
  }

  /// 拉取设备列表 -> 自动存入 _deviceBasicCache（套用 30 秒在线护盾 + _poolEpoch 隔离）
  Future<DeviceItemDtoList> getDeviceList() async {
    final int epoch = _poolEpoch;
    if (_productCache.isEmpty) {
      try {
        await fetchProducts();
      } catch (e) {
        debugPrint('预拉取产品列表失败: $e');
      }
    }
    if (epoch != _poolEpoch) return cachedDeviceList;

    final int requestStartedAtMs = DateTime.now().millisecondsSinceEpoch;
    final res = await _dio.get(ApiEndpoints.devices);
    if (epoch != _poolEpoch) return cachedDeviceList;

    final int nowMs = DateTime.now().millisecondsSinceEpoch;
    final data = res.data;
    if (data is Map) {
      final items = data['items'];
      if (items is List) {
        _deviceBasicCache.clear();
        for (final raw in items) {
          if (raw is Map) {
            var dto = DeviceItemDto.fromJson(JsonMap.from(raw));
            if (dto.deviceId.isNotEmpty) {
              if (!dto.online &&
                  _shouldPreserveOnline(dto.deviceId, requestStartedAtMs: requestStartedAtMs, nowMs: nowMs)) {
                dto = dto.copyWith(online: true);
              }
              _deviceBasicCache[dto.deviceId] = dto;
            }
          }
        }
      }
    }
    _notify('ALL');
    return cachedDeviceList;
  }

  Future<DeviceItemDto?> ensureDeviceBasicLoaded(String deviceId) async {
    final cached = getDeviceBasic(deviceId);
    if (cached != null) return cached;
    await getDeviceList();
    return getDeviceBasic(deviceId);
  }

  /// 按入口策略拉取单台设备属性 -> 单 DP 防倒流合并写入 _deviceDpidCache 并更新 _deviceHardwareCache
  Future<DevicePropertiesDto?> fetchDeviceProperties(
    String deviceId, {
    PropertySyncPolicy policy = PropertySyncPolicy.whenStale,
    Duration ttl = defaultPropertyTtl,
  }) {
    final existing = _inFlightPropertyRequests[deviceId];
    if (existing != null) return existing;

    final bool hasCache = _deviceDpidCache[deviceId]?.isNotEmpty ?? false;
    final bool isOnline = _deviceBasicCache[deviceId]?.online ?? true;
    final bool mqttConnected = _mqttManager.isConnected;
    final bool needsCompensate = _needsReconnectCompensate.contains(deviceId);
    final int nowMs = DateTime.now().millisecondsSinceEpoch;
    final int lastSnapAt = _lastSnapshotFetchedAtMs[deviceId] ?? 0;
    final int lastMqttAt = _lastMqttActiveAtMs[deviceId] ?? 0;
    final int lastFreshAt = math.max(lastSnapAt, lastMqttAt);
    final bool isExpired = lastFreshAt == 0 || (nowMs - lastFreshAt) >= ttl.inMilliseconds;

    if (policy == PropertySyncPolicy.ifMissing && hasCache && isOnline && !needsCompensate) {
      return Future.value(null);
    }

    if (policy == PropertySyncPolicy.whenStale &&
        hasCache &&
        isOnline &&
        mqttConnected &&
        !needsCompensate &&
        !isExpired) {
      return Future.value(null);
    }

    final int epoch = _poolEpoch;
    final int requestStartedAtMs = nowMs;
    late final Future<DevicePropertiesDto?> future;
    future =
        _fetchDevicePropertiesInternal(
          deviceId,
          epoch: epoch,
          policy: policy,
          requestStartedAtMs: requestStartedAtMs,
        ).whenComplete(() {
          if (identical(_inFlightPropertyRequests[deviceId], future)) {
            _inFlightPropertyRequests.remove(deviceId);
          }
        });
    _inFlightPropertyRequests[deviceId] = future;
    return future;
  }

  /// 单 DP 防倒流 4 条铁律：判断 HTTP 快照中的单条属性是否允许覆写底表 3
  bool _shouldAcceptSnapshotAttr({
    required _DpidEntry? existing,
    required int? snapTsMs,
    required int requestStartedAtMs,
    required int nowMs,
    required int currentMqttEpoch,
  }) {
    // 铁律 1：在途发车水位线拦截（HTTP 请求发车后到达的 MQTT 绝对优先，彻底免疫晚到响应反杀）
    if (existing != null && existing.source == _DpidSource.mqtt && existing.localUpdatedAtMs >= requestStartedAtMs) {
      return false;
    }

    // 铁律 2：本地无记录或原记录也来自快照 -> 按时间戳防旧覆盖新
    if (existing == null || existing.source == _DpidSource.snapshot) {
      if (snapTsMs != null && existing?.serverTsMs != null && snapTsMs < existing!.serverTsMs!) {
        return false;
      }
      return true;
    }

    // 此时 existing.source == _DpidSource.mqtt
    final bool sameMqttSession = currentMqttEpoch > 0 && existing.mqttSessionEpoch == currentMqttEpoch;

    // 铁律 3：双方均有有效服务端时间戳（已归一化至 13 位毫秒）
    if (snapTsMs != null && existing.serverTsMs != null) {
      if (snapTsMs < existing.serverTsMs!) {
        return false;
      }
      // 同 MQTT 会话且 MQTT 刚写入 15 秒内：抗服务端轻度时钟偏差，要求快照严格领先 3 秒
      if (sameMqttSession && (nowMs - existing.localUpdatedAtMs) < _clockSkewGuardWindowMs) {
        return snapTsMs > existing.serverTsMs! + _clockSkewToleranceMs;
      }
      return true;
    }

    // 铁律 4：任一方缺少有效服务端时间戳 -> 同 MQTT 会话 20 秒有限保护窗，超期或换代后允许合并修复
    if (sameMqttSession && (nowMs - existing.localUpdatedAtMs) < _noTsProtectionWindowMs) {
      return false;
    }
    return true;
  }

  Future<DevicePropertiesDto?> _fetchDevicePropertiesInternal(
    String deviceId, {
    required int epoch,
    required PropertySyncPolicy policy,
    required int requestStartedAtMs,
  }) async {
    try {
      final res = await _dio.get(ApiEndpoints.deviceProperties(deviceId));
      if (epoch != _poolEpoch) return null;
      final data = res.data;
      if (data is Map) {
        final dto = DevicePropertiesDto.fromJson(data);
        final int nowMs = DateTime.now().millisecondsSinceEpoch;
        final int currentMqttEpoch = _mqttManager.connectedSessionEpoch;

        // 1. 同步底表 2 在线态（套用 30 秒在线护盾，防止刚上线被过期快照拍回离线）
        final existingBasic = _deviceBasicCache[deviceId];
        if (existingBasic != null && existingBasic.online != dto.online) {
          final bool blockOfflineFlip =
              !dto.online && _shouldPreserveOnline(deviceId, requestStartedAtMs: requestStartedAtMs, nowMs: nowMs);
          if (!blockOfflineFlip) {
            _deviceBasicCache[deviceId] = existingBasic.copyWith(online: dto.online);
          }
        }

        // 2. 无条件刷新硬件与网络信息表（保证 OTA 版本号 / RSSI / SSID 最新）
        _deviceHardwareCache[deviceId] = dto.deviceInfo;
        _lastSnapshotFetchedAtMs[deviceId] = nowMs;
        _needsReconnectCompensate.remove(deviceId);

        // 3. 单 DP 防倒流 Merge（绝不整表清空，快照缺失的 key 保留本地已有值）
        final entryMap = _deviceDpidEntries.putIfAbsent(deviceId, () => {});
        final dpidMap = _deviceDpidCache.putIfAbsent(deviceId, () => {});
        final int? fallbackSnapTsMs = _normalizeServerTsMs(dto.lastAttrReportAt);
        final Set<String> acceptedDpids = {};
        int rejectedCount = 0;

        for (final attr in dto.attributes) {
          if (attr.dpid.isEmpty) continue;
          final int? snapTsMs = _normalizeServerTsMs(attr.updatedAt) ?? fallbackSnapTsMs;
          final existingEntry = entryMap[attr.dpid];

          final bool accept = _shouldAcceptSnapshotAttr(
            existing: existingEntry,
            snapTsMs: snapTsMs,
            requestStartedAtMs: requestStartedAtMs,
            nowMs: nowMs,
            currentMqttEpoch: currentMqttEpoch,
          );

          if (!accept) {
            rejectedCount++;
            continue;
          }

          final normalized = attr.normalizedValue;
          entryMap[attr.dpid] = _DpidEntry(
            value: normalized,
            source: _DpidSource.snapshot,
            localUpdatedAtMs: nowMs,
            serverTsMs: snapTsMs,
            mqttSessionEpoch: currentMqttEpoch,
          );
          dpidMap[attr.dpid] = normalized;
          acceptedDpids.add(attr.dpid);
        }

        if (kDebugMode && rejectedCount > 0) {
          debugPrint(
            '🛡️ [快照防倒流] device=$deviceId | policy=${policy.name} | 写入=${acceptedDpids.length} | 拦截陈旧DP=$rejectedCount',
          );
        }

        // 仅广播本次真正被接受的 DPID，避免被拦截的过期快照误清乐观覆盖层
        if (acceptedDpids.isNotEmpty) {
          _dpidUpdateController.add((deviceId: deviceId, dpids: acceptedDpids));
        }
        _notify(deviceId);
        return dto;
      }
    } catch (e) {
      debugPrint('拉取设备属性失败 [$deviceId] (${policy.name}):$e');
    }
    return null;
  }

  /// 下发 DPID 控制指令
  Future<bool> sendDeviceCommand(String deviceId, CommandAttrList attributes) async {
    try {
      await _dio.post(ApiEndpoints.deviceInvoke(deviceId), data: {'attributes': attributes});
      return true;
    } catch (e) {
      debugPrint('发送指令失败 [$deviceId]:$e');
      return false;
    }
  }

  /// 修改设备名称 -> 成功后直接更新底表 2 并广播
  Future<bool> renameDevice(String deviceId, String newName) async {
    final int epoch = _poolEpoch;
    try {
      await _dio.patch(ApiEndpoints.deviceName(deviceId), data: {'nickname': newName});
      if (epoch != _poolEpoch) return false;
      final existing = _deviceBasicCache[deviceId];
      if (existing != null) {
        _deviceBasicCache[deviceId] = existing.copyWith(nickname: newName);
      }
      _notify(deviceId);
      return true;
    } catch (e) {
      debugPrint('重命名失败 [$deviceId]:$e');
      return false;
    }
  }

  /// 解绑并删除设备 -> 优先从底表 2 拿 homeId，缺失时统一回退 HomeRepository，成功后清理所有底表
  Future<bool> deleteDevice(String deviceId) async {
    final int epoch = _poolEpoch;
    try {
      String homeId = _deviceBasicCache[deviceId]?.homeId ?? '';
      if (homeId.isEmpty) {
        homeId = await _homeRepo.getDefaultHomeId();
      }
      if (epoch != _poolEpoch || homeId.isEmpty) return false;

      await _dio.delete(ApiEndpoints.deviceUnBind(homeId, deviceId));
      if (epoch != _poolEpoch) return false;
      _deviceBasicCache.remove(deviceId);
      _deviceDpidCache.remove(deviceId);
      _deviceDpidEntries.remove(deviceId);
      _lastSnapshotFetchedAtMs.remove(deviceId);
      _lastMqttActiveAtMs.remove(deviceId);
      _needsReconnectCompensate.remove(deviceId);
      _needsToiletStatsCompensate.remove(deviceId);
      _todayToiletStatsCache.remove(deviceId);
      _deviceHardwareCache.remove(deviceId);
      _syncedDeviceIds.remove(deviceId);
      _notify('ALL');
      return true;
    } catch (e) {
      debugPrint('删除设备失败 [$deviceId]:$e');
    }
    return false;
  }

  /// 通用日志拉取
  Future<JsonMap> fetchDeviceLogsRaw(
    String deviceId, {
    required String dpidFilter,
    required String fromIsoUtc,
    required String toIsoUtc,
    int pageSize = 20,
    String sort = 'desc',
    String? pageToken,
  }) async {
    final JsonMap query = {
      'from': fromIsoUtc,
      'to': toIsoUtc,
      'dpid': dpidFilter,
      'pageSize': pageSize.toString(),
      'sort': sort,
    };
    if (pageToken != null && pageToken.isNotEmpty) {
      query['pageToken'] = pageToken;
    }
    final res = await _dio.get(ApiEndpoints.deviceLogs(deviceId), queryParameters: query);
    if (res.data is Map) {
      return JsonMap.from(res.data as Map);
    }
    return {};
  }

  /// 分页拉取设备属性日志（强类型返回 items / nextPageToken / hasMore）
  Future<DeviceLogPageDto> fetchDeviceLogsPage(
    String deviceId, {
    required String dpidFilter,
    required String fromIsoUtc,
    required String toIsoUtc,
    int pageSize = 20,
    String sort = 'desc',
    String? pageToken,
  }) async {
    final raw = await fetchDeviceLogsRaw(
      deviceId,
      dpidFilter: dpidFilter,
      fromIsoUtc: fromIsoUtc,
      toIsoUtc: toIsoUtc,
      pageSize: pageSize,
      sort: sort,
      pageToken: pageToken,
    );
    return DeviceLogPageDto.fromJson(raw);
  }

  /// 拉取猫砂盆今日有效如厕统计（专查 dpid=208，pageSize=100 自动拉全，合并在途及 15 秒落库延迟窗 MQTT）
  Future<TodayToiletStats?> fetchTodayToiletStats(
    String deviceId, {
    bool forceRefresh = false,
    Duration ttl = defaultPropertyTtl,
  }) {
    if (deviceId.isEmpty) return Future.value(null);

    final existingInFlight = _inFlightToiletStatsRequests[deviceId];
    if (existingInFlight != null) return existingInFlight;

    final now = DateTime.now();
    final todayKey = _todayDateKey(now);
    final int nowMs = now.millisecondsSinceEpoch;
    final cached = _todayToiletStatsCache[deviceId];
    final bool needsCompensate = _needsToiletStatsCompensate.contains(deviceId);

    if (!forceRefresh &&
        cached != null &&
        cached.isSyncedFromLogs &&
        cached.dateKey == todayKey &&
        _mqttManager.isConnected &&
        !needsCompensate &&
        (nowMs - cached.lastSyncedAtMs) < ttl.inMilliseconds) {
      return Future.value(cached.toPublic());
    }

    final int epoch = _poolEpoch;
    late final Future<TodayToiletStats?> future;
    future = _fetchTodayToiletStatsInternal(deviceId, epoch: epoch, requestStartedAtMs: nowMs, todayKey: todayKey)
        .whenComplete(() {
          if (identical(_inFlightToiletStatsRequests[deviceId], future)) {
            _inFlightToiletStatsRequests.remove(deviceId);
          }
        });
    _inFlightToiletStatsRequests[deviceId] = future;
    return future;
  }

  Future<TodayToiletStats?> _fetchTodayToiletStatsInternal(
    String deviceId, {
    required int epoch,
    required int requestStartedAtMs,
    required String todayKey,
  }) async {
    try {
      final now = DateTime.now();
      final todayStartLocal = DateTime(now.year, now.month, now.day);
      // 终点取次日零点，覆盖 23:59:59.000~999 无盲区；下方按本地 todayKey 严格过滤防串日
      final nextDayStartLocal = DateTime(now.year, now.month, now.day + 1);
      final String fromIso = '${todayStartLocal.toUtc().toIso8601String().split('.').first}Z';
      final String toIso = '${nextDayStartLocal.toUtc().toIso8601String().split('.').first}Z';
      final String dpid208 = DeviceThingModel.excretionTimeDay.dpid;

      final List<_ToiletVisitRecord> merged = [];
      final Set<String> seenTokens = {};
      String? currentToken;

      for (int pageIdx = 0; pageIdx < _toiletStatsMaxPages; pageIdx++) {
        final page = await fetchDeviceLogsPage(
          deviceId,
          dpidFilter: dpid208,
          fromIsoUtc: fromIso,
          toIsoUtc: toIso,
          pageSize: _toiletStatsPageSize,
          sort: 'desc',
          pageToken: currentToken,
        );
        if (epoch != _poolEpoch) return null;

        if (currentToken != null) {
          seenTokens.add(currentToken);
        }

        for (final item in page.items) {
          final int? tsMs = _parseIsoUtcMs(item.ts);
          if (tsMs == null || item.values.isEmpty) continue;
          // 防时区及次日 00:00:00 边界：仅纳入本地日期严格等于 todayKey 的记录
          final localDt = DateTime.fromMillisecondsSinceEpoch(tsMs, isUtc: true).toLocal();
          if (_todayDateKey(localDt) != todayKey) continue;

          for (final valObj in item.values) {
            if (valObj.dpid != dpid208) continue;
            final int sec = _parsePositiveSeconds(valObj.value);
            if (sec <= 0) continue;
            if (_isDuplicateToiletRecord(merged, tsMs: tsMs, seconds: sec)) {
              continue;
            }
            merged.add(
              _ToiletVisitRecord(tsMs: tsMs, seconds: sec, localReceivedAtMs: requestStartedAtMs, fromMqtt: false),
            );
          }
        }

        final String? nextToken = page.nextPageToken;
        final bool hasMore =
            page.hasMore && nextToken != null && nextToken.isNotEmpty && !seenTokens.contains(nextToken);
        if (!hasMore) break;
        currentToken = nextToken;
      }

      // 合并在途期间以及发车前 15 秒内刚收到的实时 MQTT 208 事件，彻底防止日志库落库滞后把次数冲回旧值
      final existing = _todayToiletStatsCache[deviceId];
      if (existing != null && existing.dateKey == todayKey) {
        final int protectSinceMs = requestStartedAtMs - _toiletLogLagWindowMs;
        for (final r in existing.records) {
          if (r.fromMqtt &&
              r.localReceivedAtMs >= protectSinceMs &&
              !_isDuplicateToiletRecord(merged, tsMs: r.tsMs, seconds: r.seconds)) {
            merged.add(r);
          }
        }
      }

      merged.sort((a, b) => b.tsMs.compareTo(a.tsMs));
      final int doneAtMs = DateTime.now().millisecondsSinceEpoch;
      final nextState = _TodayToiletStatsState(
        dateKey: todayKey,
        records: List.unmodifiable(merged),
        isSyncedFromLogs: true,
        lastSyncedAtMs: doneAtMs,
      );
      _todayToiletStatsCache[deviceId] = nextState;
      _needsToiletStatsCompensate.remove(deviceId);
      _notify(deviceId);
      return nextState.toPublic();
    } catch (e) {
      debugPrint('拉取猫砂盆今日如厕统计失败 [$deviceId]: $e');
      return getTodayToiletStats(deviceId);
    }
  }

  /// 收到猫砂盆 MQTT 增量 DP 208 > 0 时实时更新今日统计（含跨天清零与 10 秒防重）
  void _recordMqttToiletVisit({
    required String deviceId,
    required dynamic rawSeconds,
    required int? reportTsMs,
    required int nowMs,
  }) {
    final int sec = _parsePositiveSeconds(rawSeconds);
    if (sec <= 0) return;

    final int eventTsMs = reportTsMs ?? nowMs;
    final DateTime localEventDt = DateTime.fromMillisecondsSinceEpoch(eventTsMs, isUtc: true).toLocal();
    final String todayKey = _todayDateKey();
    if (_todayDateKey(localEventDt) != todayKey) return;

    final existing = _todayToiletStatsCache[deviceId];
    final List<_ToiletVisitRecord> list = (existing != null && existing.dateKey == todayKey)
        ? List<_ToiletVisitRecord>.from(existing.records)
        : <_ToiletVisitRecord>[];

    if (_isDuplicateToiletRecord(list, tsMs: eventTsMs, seconds: sec)) {
      return;
    }

    list.add(_ToiletVisitRecord(tsMs: eventTsMs, seconds: sec, localReceivedAtMs: nowMs, fromMqtt: true));
    list.sort((a, b) => b.tsMs.compareTo(a.tsMs));

    _todayToiletStatsCache[deviceId] = _TodayToiletStatsState(
      dateKey: todayKey,
      records: List.unmodifiable(list),
      isSyncedFromLogs: existing != null && existing.dateKey == todayKey ? existing.isSyncedFromLogs : false,
      lastSyncedAtMs: existing != null && existing.dateKey == todayKey ? existing.lastSyncedAtMs : 0,
    );
  }

  /// 检查设备是否有待升级固件（兼容 { code, data: [...] } 与直接返回 List/Map）
  Future<JsonMap?> checkPendingFirmware(String deviceId) async {
    try {
      final res = await _dio.get(ApiEndpoints.checkFirmware(deviceId));
      final raw = res.data;
      dynamic payload = raw;
      if (raw is Map) {
        if (raw['code'] != null && raw['code'] != 0 && raw['code'].toString() != '0') {
          return null;
        }
        payload = raw['data'] ?? raw;
      }

      if (payload is List && payload.isNotEmpty) {
        final maps = payload.whereType<Map>().map((e) => JsonMap.from(e)).toList();
        if (maps.isEmpty) return null;
        final pending = maps.firstWhere(
          (m) => m['status']?.toString().toLowerCase() == 'pending',
          orElse: () => maps.first,
        );
        return pending;
      }

      if (payload is Map && payload.isNotEmpty) {
        return JsonMap.from(payload);
      }
    } catch (e) {
      debugPrint('检查固件更新失败 [$deviceId]: $e');
    }
    return null;
  }

  /// 下发固件升级指令
  Future<bool> dispatchFirmwareUpgrade(String deviceId, String recordId) async {
    try {
      await _dio.post(ApiEndpoints.upgradeFirmware(deviceId, recordId));
      return true;
    } catch (e) {
      debugPrint('下发固件升级指令失败 [$deviceId]: $e');
      return false;
    }
  }

  /// 获取设备视频直播参数
  Future<FeederLiveInfo> fetchLiveInfo(String deviceId, {int camera = 0, int resolution = 0}) async {
    final String platform = Platform.isIOS ? 'ios' : 'android';
    final String clientInstanceId = await getClientInstanceId();
    final JsonMap payload = {
      'clientInstanceId': clientInstanceId,
      'platform': platform,
      'camera': camera,
      'resolution': resolution,
    };
    final res = await _dio.post(ApiEndpoints.deviceLiveVideo(deviceId), data: payload);
    return FeederLiveInfo.fromJson(JsonMap.from(res.data as Map));
  }

  /// 获取 MQTT 凭证
  Future<JsonMap> fetchMqttCredentials() async {
    final res = await _dio.post(ApiEndpoints.mqttCredentials);
    if (res.data is Map) {
      return JsonMap.from(res.data as Map);
    }
    return {};
  }

  /// 一键同步 MQTT 订阅
  Future<bool> syncMqttSubscriptions() async {
    try {
      await _dio.post(ApiEndpoints.mqttSubscribeSync);
      return true;
    } catch (e) {
      debugPrint('一键同步订阅失败: $e');
      return false;
    }
  }

  /// 确保 MQTT 已按当前设备列表建立连接并完成订阅同步（含单机唯一 clientId 后缀与凭证自动刷新）
  Future<bool> ensureMqttReadyForCurrentDevices() async {
    final int epoch = _poolEpoch;
    final currentIds = _deviceBasicCache.keys.toSet();
    if (currentIds.isEmpty) return false;

    final int beforeSyncSeq = _mqttConnectedSyncSeq;
    final bool connected = await _mqttManager.ensureConnected(
      credentialFetcher: _fetchMqttCredentialsModel,
      onConnected: _handleMqttConnected,
    );
    if (!connected || epoch != _poolEpoch) return false;

    // 本次建连或凭证刷新重连已触发 _handleMqttConnected，不再重复同步
    if (_mqttConnectedSyncSeq != beforeSyncSeq) return true;

    if (_isSameDeviceSet(_syncedDeviceIds, currentIds)) return true;

    final bool synced = await syncMqttSubscriptions();
    if (epoch != _poolEpoch) return false;
    if (synced) {
      _syncedDeviceIds
        ..clear()
        ..addAll(currentIds);
    }
    return synced;
  }

  Future<void> _handleMqttConnected() async {
    final int epoch = _poolEpoch;
    _mqttConnectedSyncSeq++;
    final currentIds = _deviceBasicCache.keys.toSet();
    if (currentIds.isEmpty) return;

    final bool synced = await syncMqttSubscriptions();
    if (epoch != _poolEpoch) return;
    if (synced) {
      _syncedDeviceIds
        ..clear()
        ..addAll(currentIds);
    }
  }

  Future<MqttCredentials?> _fetchMqttCredentialsModel() async {
    final credMap = await fetchMqttCredentials();
    final mqttRaw = credMap['mqtt'];
    if (mqttRaw is! Map) return null;

    final mqttData = JsonMap.from(mqttRaw);
    final rawHint = mqttData['clientIdHint']?.toString().trim() ?? '';
    final instanceId = await getClientInstanceId();
    final cleanHex = instanceId.replaceAll(RegExp(r'[^0-9a-fA-F]'), '').toLowerCase();
    final suffix = cleanHex.length >= 8 ? cleanHex.substring(0, 8) : cleanHex;
    final effectiveClientId = (rawHint.isNotEmpty && suffix.isNotEmpty) ? '$rawHint-$suffix' : rawHint;

    // 优先使用相对秒数 expiresInSeconds，避免本机时钟偏差；缺失时回退解析 expiresAt
    final rawExpiresIn = mqttData['expiresInSeconds'] ?? credMap['expiresInSeconds'];
    final int? expiresInSeconds = rawExpiresIn != null ? int.tryParse(rawExpiresIn.toString()) : null;
    final rawExpiresAt = mqttData['expiresAt'] ?? credMap['expiresAt'];

    Duration? expiresIn;
    DateTime? expiresAt;
    if (expiresInSeconds != null && expiresInSeconds > 0) {
      expiresIn = Duration(seconds: expiresInSeconds);
      expiresAt = DateTime.now().add(expiresIn);
    } else if (rawExpiresAt != null && rawExpiresAt.toString().trim().isNotEmpty) {
      final parsed = DateTime.tryParse(rawExpiresAt.toString().trim());
      if (parsed != null) {
        expiresAt = parsed.toLocal();
        final diff = expiresAt.difference(DateTime.now());
        if (diff > Duration.zero) {
          expiresIn = diff;
        }
      }
    }

    debugPrint('🔑 [MQTT 凭证] clientId=$effectiveClientId | expiresIn=${expiresIn?.inSeconds}s | expiresAt=$expiresAt');

    return MqttCredentials(
      endpoint: mqttData['endpoint']?.toString().trim() ?? '',
      port: int.tryParse(mqttData['port']?.toString() ?? '') ?? 8883,
      username: mqttData['username']?.toString() ?? '',
      password: mqttData['password']?.toString() ?? '',
      clientId: effectiveClientId,
      subscribeTopic: mqttData['subscribeTopic']?.toString().trim() ?? '',
      useTls: mqttData['tls'] == true || mqttData['tls']?.toString().toLowerCase() == 'true',
      expiresAt: expiresAt,
      expiresIn: expiresIn,
    );
  }

  bool _isSameDeviceSet(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

  /// 清空四张底表与防倒流元数据（退出登录时调用）
  void clearPool() {
    _poolEpoch++;
    _inFlightPropertyRequests.clear();
    _inFlightToiletStatsRequests.clear();
    _productCache.clear();
    _deviceBasicCache.clear();
    _deviceDpidCache.clear();
    _deviceDpidEntries.clear();
    _lastSnapshotFetchedAtMs.clear();
    _lastMqttActiveAtMs.clear();
    _needsReconnectCompensate.clear();
    _needsToiletStatsCompensate.clear();
    _todayToiletStatsCache.clear();
    _deviceHardwareCache.clear();
    _syncedDeviceIds.clear();
    _mqttManager.disconnect();
  }

  void _notify(String deviceId) {
    _deviceUpdateController.add(deviceId);
  }

  /// 获取或首次生成单机持久化客户端实例 ID（符合标准 UUID / 32 位 hex 正则）
  Future<String> getClientInstanceId() {
    if (_cachedClientInstanceId != null && _clientInstanceIdRegex.hasMatch(_cachedClientInstanceId!)) {
      return Future.value(_cachedClientInstanceId!);
    }
    return _clientInstanceIdFuture ??= _loadOrCreateClientInstanceId().whenComplete(() {
      _clientInstanceIdFuture = null;
    });
  }

  Future<String> _loadOrCreateClientInstanceId() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kClientInstanceIdKey)?.trim();
    if (saved != null && _clientInstanceIdRegex.hasMatch(saved)) {
      _cachedClientInstanceId = saved;
      return saved;
    }

    String generatedId = UuidsTool.generateStandardUUID();
    if (!_clientInstanceIdRegex.hasMatch(generatedId)) {
      final cleanHex = generatedId.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
      if (cleanHex.length == 32) {
        generatedId = cleanHex;
      }
    }

    if (_clientInstanceIdRegex.hasMatch(generatedId)) {
      await prefs.setString(_kClientInstanceIdKey, generatedId);
      _cachedClientInstanceId = generatedId;
    }
    return generatedId;
  }

  /// 标准化 MQTT 上报的 DPID 值，与 HTTP 属性解析口径保持一致：
  /// 1. 若底表已有对应 DPID 的强类型基准（bool / int），按已有类型做无损转换；
  /// 2. 无基准时仅转换显式布尔字符串 'true' / 'false'，避免误伤含前导零或纯数字的字符串（如 SSID）。
  dynamic _normalizeMqttValue(dynamic value, {dynamic existingValue}) {
    if (value == null) return null;

    if (existingValue is bool) {
      if (value is bool) return value;
      if (value is num) return value != 0;
      final lower = value.toString().trim().toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
      return value;
    }

    if (existingValue is int) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString().trim()) ?? value;
    }

    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true') return true;
      if (lower == 'false') return false;
    }

    return value;
  }

  void _startListeningMqtt() {
    _mqttSub = _mqttManager.messageStream.listen((data) {
      debugPrint('[MQTT 原始消息]: $data');
      final type = data['type']?.toString();
      if (type != 'attr_report') return;

      final report = MqttAttrReportDto.fromJson(data);
      if (report.deviceId.isNotEmpty && report.effectiveChanges.isNotEmpty) {
        final int nowMs = DateTime.now().millisecondsSinceEpoch;
        final int? reportTsMs = _normalizeServerTsMs(report.at);
        final int mqttEpoch = _mqttManager.connectedSessionEpoch;

        // 记录 MQTT 活跃时间（开启 30 秒在线护盾）并修正离线缓存
        _lastMqttActiveAtMs[report.deviceId] = nowMs;
        final existingBasic = _deviceBasicCache[report.deviceId];
        final bool wasOffline = existingBasic != null && !existingBasic.online;
        if (wasOffline) {
          _deviceBasicCache[report.deviceId] = existingBasic.copyWith(online: true);
        }

        final entryMap = _deviceDpidEntries.putIfAbsent(report.deviceId, () => {});
        final dpidMap = _deviceDpidCache.putIfAbsent(report.deviceId, () => {});
        final Set<String> updatedKeys = {};

        report.effectiveChanges.forEach((dpid, value) {
          final existingEntry = entryMap[dpid];
          // 防极罕见的 MQTT 乱序旧包覆盖新包
          if (existingEntry != null &&
              existingEntry.source == _DpidSource.mqtt &&
              reportTsMs != null &&
              existingEntry.serverTsMs != null &&
              reportTsMs < existingEntry.serverTsMs!) {
            return;
          }

          final normalized = _normalizeMqttValue(value, existingValue: dpidMap[dpid]);
          entryMap[dpid] = _DpidEntry(
            value: normalized,
            source: _DpidSource.mqtt,
            localUpdatedAtMs: nowMs,
            serverTsMs: reportTsMs,
            mqttSessionEpoch: mqttEpoch,
          );
          dpidMap[dpid] = normalized;
          updatedKeys.add(dpid);
        });

        if (updatedKeys.isNotEmpty) {
          _dpidUpdateController.add((deviceId: report.deviceId, dpids: updatedKeys));
        }

        // 猫砂盆今日如厕统计更新（区分于喂食器同号 DP 208）：
        // - 命中「上线全量上报」特征时不做本地 +1，改为静默查今日 attr-logs 精准对账；
        // - 正常增量上报且 208 > 0 时实时增量更新（过滤重启归零 0）
        final String dpid208 = DeviceThingModel.excretionTimeDay.dpid;
        final String resolvedPid = report.productId.isNotEmpty
            ? report.productId
            : (_deviceBasicCache[report.deviceId]?.productId ?? '');
        if (ProductConstants.isLitterBox(resolvedPid)) {
          final bool isFullSync = _isLikelyLitterBoxFullSyncReport(report, wasOffline: wasOffline);
          final bool has208 = report.effectiveChanges.containsKey(dpid208);

          if (isFullSync) {
            if (wasOffline || (has208 && _parsePositiveSeconds(report.effectiveChanges[dpid208]) > 0)) {
              unawaited(fetchTodayToiletStats(report.deviceId, forceRefresh: true));
            }
          } else if (has208) {
            _recordMqttToiletVisit(
              deviceId: report.deviceId,
              rawSeconds: report.effectiveChanges[dpid208],
              reportTsMs: reportTsMs,
              nowMs: nowMs,
            );
          }
        }

        _mqttAttrReportController.add(report);
        _notify(report.deviceId);
      }
    });
  }

  void dispose() {
    _mqttSub?.cancel();
    _mqttReconnectSub?.cancel();
    _mqttAttrReportController.close();
    _dpidUpdateController.close();
    _deviceUpdateController.close();
  }
}
