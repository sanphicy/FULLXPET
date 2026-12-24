import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/models/device_hardware_info.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/features/device/models/product_dto.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/features/device/shared/device_ota_controller.dart';
import 'package:fullxpet/features/device/utils/device_batch_helper.dart';
import 'package:fullxpet/locator.dart';

/// 设备详情与控制页公共 ViewModel 基类
/// 统一封装基础信息读取、乐观更新与 6 秒兜底回滚、OTA 升级控制、仓储订阅、前后台补偿、MQTT 重连补偿及改名/解绑操作
abstract class BaseDeviceViewModel extends BaseProvider with WidgetsBindingObserver {
  /// 切后台超过该时长（或设备处于运转态/离线态）回前台时触发补偿校验
  static const Duration _backgroundCompensateThreshold = Duration(seconds: 5);

  /// 回前台延迟 500ms 再发起快照校验，先让系统 TCP 缓冲区吐出滞留的 MQTT 消息
  static const Duration _resumeSettleDelay = Duration(milliseconds: 500);

  @protected
  final DeviceRepository deviceRepo = locator<DeviceRepository>();

  @protected
  S get s => locator<LocaleProvider>().l10n;

  String _deviceId = '';
  String get deviceId => _deviceId;

  /// 乐观更新覆盖层（下发指令后立即回显，收到 MQTT/HTTP 确认或超时兜底后清除）
  final DpidValueMap _optimisticOverrides = {};
  final Set<String> _pendingOptimisticDpids = {};
  Timer? _optimisticResetTimer;

  // --- 切后台补偿追踪 ---
  DateTime? _pausedAt;
  Timer? _resumeCompensateTimer;

  // --- OTA 升级控制器 ---
  late final DeviceOtaController _otaController;

  bool get hasNewFirmware => _otaController.hasNewFirmware;
  String get newFirmwareVersion => _otaController.newFirmwareVersion;
  bool get isOtaUpdating => _otaController.isOtaUpdating;
  String get firmwareType => _otaController.firmwareType;
  String get releaseNote => _otaController.releaseNote;

  StreamSubscription<String>? _repoSub;
  StreamSubscription<({String deviceId, Set<String> dpids})>? _dpidSub;
  StreamSubscription<int>? _mqttReconnectSub;

  BaseDeviceViewModel() {
    _otaController = DeviceOtaController(
      deviceRepo: deviceRepo,
      getDeviceId: () => _deviceId,
      getCurrentFirmwareVersion: () => firmwareVersion,
      getVersionByType: versionForFirmwareType,
      onStateChanged: notifyListeners,
      onError: setError,
      onSuccess: (message) {
        if (!isDisposed && message.isNotEmpty) {
          showGlobalAppToast(message: message, type: AppToastType.success);
        }
      },
      setLoading: setLoading,
    );
    _dpidSub = deviceRepo.onDpidUpdated.listen(_handleDpidUpdated);
    _repoSub = deviceRepo.onDeviceUpdated.listen(_handleDeviceUpdated);
    _mqttReconnectSub = deviceRepo.onMqttReconnected.listen(_handleMqttReconnected);
    WidgetsBinding.instance.addObserver(this);
  }

  /// 子类声明：基础信息尚未就绪时的默认产品能力兜底（防止首帧 UI 闪跳）
  @protected
  ProductCapability get defaultCapability => ProductCapability.unknown;

  /// 子类声明：物模型中固件版本对应的 DPID（当硬件表版本为空时兜底读取）
  @protected
  String get deviceVersionDpid;

  /// 子类声明：物模型中 Wi-Fi SSID 对应的 DPID（当硬件表 SSID 为空时兜底读取）
  @protected
  String get deviceSsidDpid;

  /// 子类可覆写：重命名失败时的多语言提示文案
  @protected
  String get renameErrorMessage => s.operationFailed;

  /// 子类可覆写：设备是否正处于运转中（运转态下使用 15 秒短 TTL，空闲态使用 5 分钟长 TTL）
  @protected
  bool get isDeviceOperating => false;

  /// 当前生效的属性快照过期阈值（运转中 15 秒 / 空闲 5 分钟）
  @protected
  Duration get effectivePropertyTtl =>
      isDeviceOperating ? DeviceRepository.operatingPropertyTtl : DeviceRepository.defaultPropertyTtl;

  /// 子类钩子：收到当前设备 DPID 确认事件后执行品类特化清理（如猫砂盆联动清理执行态与状态码）
  @protected
  void onDpidsConfirmed(Set<String> dpids) {}

  /// 子类钩子：收到当前设备数据更新事件后、notifyListeners 前执行品类特化逻辑（如喂食器按在线状态启停拉流）
  @protected
  void onDeviceDataUpdated(String updatedId) {}

  /// 子类钩子：App 切后台满足补偿条件并等待 500ms 后触发（供品类补刷今日统计/日志）
  @protected
  void onBackgroundCompensate(String targetId) {}

  /// 子类钩子：MQTT 断线重连成功后触发（供品类补刷断线期可能漏掉的统计/日志）
  @protected
  void onMqttReconnectedCompensate(String targetId) {}

  void _handleDpidUpdated(({String deviceId, Set<String> dpids}) event) {
    if (isDisposed) return;
    if (_deviceId.isNotEmpty && event.deviceId == _deviceId && _optimisticOverrides.isNotEmpty) {
      for (final dpid in event.dpids) {
        _optimisticOverrides.remove(dpid);
        _pendingOptimisticDpids.remove(dpid);
      }
      onDpidsConfirmed(event.dpids);
    }
  }

  void _handleDeviceUpdated(String updatedId) {
    if (isDisposed) return;
    if (_deviceId.isNotEmpty && (updatedId == _deviceId || updatedId == 'ALL')) {
      onDeviceDataUpdated(updatedId);
      notifyListeners();
    }
  }

  void _handleMqttReconnected(int connectedEpoch) {
    if (isDisposed || _deviceId.isEmpty) return;
    final targetId = _deviceId;
    unawaited(deviceRepo.fetchDeviceProperties(targetId, policy: PropertySyncPolicy.reconnectCompensate));
    onMqttReconnectedCompensate(targetId);
  }

  @override
  void dispose() {
    _optimisticResetTimer?.cancel();
    _resumeCompensateTimer?.cancel();
    _otaController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _dpidSub?.cancel();
    _repoSub?.cancel();
    _mqttReconnectSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _pausedAt ??= DateTime.now();
      _resumeCompensateTimer?.cancel();
      return;
    }

    if (state == AppLifecycleState.resumed && _deviceId.isNotEmpty) {
      final DateTime? pausedAt = _pausedAt;
      _pausedAt = null;
      final Duration awayDuration = pausedAt != null ? DateTime.now().difference(pausedAt) : Duration.zero;

      // 离屏 >= 5 秒、或设备正处于运转态/离线态时：等待 500ms 让滞留 MQTT 先落地，再做一次防倒流补偿校验
      final bool shouldCompensate = awayDuration >= _backgroundCompensateThreshold || isDeviceOperating || !isOnline;
      if (!shouldCompensate) return;

      final String targetId = _deviceId;
      _resumeCompensateTimer?.cancel();
      _resumeCompensateTimer = Timer(_resumeSettleDelay, () {
        if (isDisposed || _deviceId != targetId) return;
        unawaited(deviceRepo.fetchDeviceProperties(targetId, policy: PropertySyncPolicy.backgroundCompensate));
        onBackgroundCompensate(targetId);
      });
    }
  }

  // ================= 1. 基础信息、产品能力与硬件信息统一读取 =================

  DeviceItemDto? get basicInfo => deviceRepo.getDeviceBasic(_deviceId);

  String get productId => basicInfo?.productId ?? '';

  ProductCapability get capability => ProductConstants.findCapability(productId) ?? defaultCapability;

  String get modelBadge => capability.modelBadge;

  ProductDto? get productInfo => deviceRepo.getProduct(productId);

  DeviceHardwareInfo get hardwareInfo => deviceRepo.getDeviceHardwareInfo(_deviceId);

  String get deviceName => basicInfo?.nickname.isNotEmpty == true ? basicInfo!.nickname : 'FULLXPET';

  String get productName => productInfo?.name ?? '';

  String get displayId => DeviceBatchHelper().getDisplayBatchNo(_deviceId);

  bool get isOnline => basicInfo?.online ?? false;

  /// 设备网络图片（优先取设备 iconUrl，其次取产品表 thumbnailUrl）
  String get imageUrl {
    final icon = basicInfo?.iconUrl ?? '';
    if (icon.isNotEmpty) return icon;
    return productInfo?.thumbnailUrl ?? '';
  }

  /// 固件版本（优先硬件表 MCU/Wi-Fi 版本，回退物模型 DP）
  String get firmwareVersion {
    if (hardwareInfo.mcuVersion.isNotEmpty) return hardwareInfo.mcuVersion;
    if (hardwareInfo.wifiVersion.isNotEmpty) return hardwareInfo.wifiVersion;
    return getDpidValue(deviceVersionDpid)?.toString() ?? '';
  }

  /// 按待升级固件类型读取对应当前版本号（供 OTA 轮询精准比对）
  String versionForFirmwareType(String type) {
    final t = type.trim().toLowerCase();
    if (t == 'module' || t == 'wifi') {
      if (hardwareInfo.wifiVersion.isNotEmpty) return hardwareInfo.wifiVersion;
      return getDpidValue(deviceVersionDpid)?.toString() ?? '';
    }
    if (t == 'mcu') {
      if (hardwareInfo.mcuVersion.isNotEmpty) return hardwareInfo.mcuVersion;
      return getDpidValue(deviceVersionDpid)?.toString() ?? '';
    }
    return firmwareVersion;
  }

  /// Wi-Fi 名称（优先硬件表 SSID，回退物模型 DP）
  String get wifiSsid {
    if (hardwareInfo.ssid.isNotEmpty) return hardwareInfo.ssid;
    return getDpidValue(deviceSsidDpid)?.toString() ?? '';
  }

  // ================= 2. 乐观覆盖层与 DPID 读取辅助 =================

  @protected
  dynamic getDpidValue(String dpid) {
    if (_optimisticOverrides.containsKey(dpid)) {
      return _optimisticOverrides[dpid];
    }
    return deviceRepo.getDpidValue(_deviceId, dpid);
  }

  @protected
  void removeOptimisticOverrides(Iterable<String> dpids) {
    for (final dpid in dpids) {
      _optimisticOverrides.remove(dpid);
      _pendingOptimisticDpids.remove(dpid);
    }
  }

  /// 切换或初始化设备会话前调用：更新 deviceId、清理残留乐观覆盖层与错误态，切设备时重置 OTA 状态
  /// 返回是否为切换至另一台设备
  @protected
  bool beginDeviceSession(String id) {
    final bool isSwitchingDevice = _deviceId.isNotEmpty && _deviceId != id;
    _deviceId = id;
    _pausedAt = null;
    _resumeCompensateTimer?.cancel();
    _optimisticResetTimer?.cancel();
    _optimisticOverrides.clear();
    _pendingOptimisticDpids.clear();
    clearError();
    if (isSwitchingDevice) {
      _otaController.reset();
    }
    return isSwitchingDevice;
  }

  // ================= 3. 在线校验、超时与乐观更新执行器 =================

  @protected
  bool checkOnline() {
    if (!isOnline) {
      setError(s.deviceOfflineError);
      return false;
    }
    return true;
  }

  @protected
  Future<bool> executeWithTimeout(
    Future<bool> Function() action, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    try {
      return await action().timeout(timeout);
    } catch (_) {
      return false;
    }
  }

  /// 通用乐观更新指令下发（3 秒超时 + 失败回滚 + 6 秒无 MQTT 确认自动兜底强刷）
  @protected
  Future<bool> executeOptimistic({
    required DpidValueMap optimisticChanges,
    required CommandAttrList commandPayload,
    String? errorMsg,
    bool refreshPropertiesOnFailure = false,
  }) async {
    clearError();
    if (!checkOnline()) return false;

    final String targetDeviceId = _deviceId;
    if (targetDeviceId.isEmpty) return false;

    final DpidValueMap previousOverrides = DpidValueMap.from(_optimisticOverrides);
    optimisticChanges.forEach((k, v) => _optimisticOverrides[k] = v);
    notifyListeners();

    final bool success = await executeWithTimeout(() => deviceRepo.sendDeviceCommand(targetDeviceId, commandPayload));
    if (isDisposed || _deviceId != targetDeviceId) return false;

    if (!success) {
      _optimisticOverrides
        ..clear()
        ..addAll(previousOverrides);
      if (refreshPropertiesOnFailure) {
        await deviceRepo.fetchDeviceProperties(targetDeviceId, policy: PropertySyncPolicy.forceRefresh);
        if (isDisposed || _deviceId != targetDeviceId) return false;
      }
      setError(errorMsg ?? s.operationFailed);
      notifyListeners();
      return false;
    }

    // 指令下发成功后，若 6 秒内未收到 MQTT 对应 DP 确认，统一移除累计的乐观项并强刷最新状态兜底
    _pendingOptimisticDpids.addAll(optimisticChanges.keys);
    _optimisticResetTimer?.cancel();
    _optimisticResetTimer = Timer(const Duration(seconds: 6), () {
      if (isDisposed || _deviceId.isEmpty) return;
      bool removed = false;
      for (final key in _pendingOptimisticDpids) {
        if (_optimisticOverrides.remove(key) != null) removed = true;
      }
      _pendingOptimisticDpids.clear();
      if (removed) {
        unawaited(deviceRepo.fetchDeviceProperties(_deviceId, policy: PropertySyncPolicy.forceRefresh));
        notifyListeners();
      }
    });
    return true;
  }

  // ================= 4. OTA 升级、改名与解绑删除 =================

  Future<void> checkFirmwareUpdate() => _otaController.checkFirmwareUpdate(fallbackVersion: s.latestVersion);

  Future<bool> startFirmwareUpgrade({int timeoutSeconds = 120}) async {
    clearError();
    if (!checkOnline()) return false;
    return _otaController.startFirmwareUpgrade(
      timeoutSeconds: timeoutSeconds,
      emptyRecordError: s.noFirmwareToUpgrade,
      dispatchFailedError: s.firmwareDispatchFailed,
      timeoutError: s.upgradeTimeout,
      successMessage: s.upgradeSuccess,
    );
  }

  void stopOtaPolling() => _otaController.stopPolling();

  /// 重命名设备（直接更新底表 2）
  Future<bool> updateDeviceName(String newName) async {
    if (_deviceId.isEmpty) return false;
    final String targetDeviceId = _deviceId;
    setLoading(true);
    final ok = await deviceRepo.renameDevice(targetDeviceId, newName);
    if (isDisposed || _deviceId != targetDeviceId) return false;
    setLoading(false);
    if (!ok) setError(renameErrorMessage);
    return ok;
  }

  /// 解绑并删除设备（直接清理底表 2 & 底表 3）
  Future<bool> deleteCurrentDevice() async {
    if (_deviceId.isEmpty) return false;
    final String targetDeviceId = _deviceId;
    setLoading(true);
    final ok = await deviceRepo.deleteDevice(targetDeviceId);
    if (isDisposed || _deviceId != targetDeviceId) return false;
    setLoading(false);
    return ok;
  }
}
