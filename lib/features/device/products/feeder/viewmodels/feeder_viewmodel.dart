import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/core/utils/device_batch_helper.dart';
import 'package:fullxpet/core/utils/time_utils.dart';
import 'package:fullxpet/features/device/device_ota_controller.dart';
import 'package:fullxpet/features/device/models/device_hardware_info.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/features/device/models/product_dto.dart';
import 'package:fullxpet/features/device/models/feeder_live_info.dart';
import 'package:fullxpet/features/device/products/feeder/models/feeder_thing_model.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';

/// 定时区间实体
class FeederTimeRange {
  final String start;
  final String end;

  FeederTimeRange({required this.start, required this.end});

  int get startSeconds => TimeUtils.timeToSeconds(start);
  int get endSeconds => TimeUtils.timeToSeconds(end);
}

class FeederViewModel extends BaseProvider with WidgetsBindingObserver {
  final DeviceRepository _deviceRepo = locator.get();

  S get _s => locator<LocaleProvider>().l10n;

  String _deviceId = '';
  String get deviceId => _deviceId;

  bool _isDisposed = false;

  /// 乐观更新覆盖层
  final DpidValueMap _optimisticOverrides = {};

  FeederLiveInfo? _liveInfo;
  FeederLiveInfo? get liveInfo => _liveInfo;

  bool _isLiveLoading = false;
  bool get isLiveLoading => _isLiveLoading;

  String _liveErrorMsg = '';
  String get liveErrorMsg => _liveErrorMsg;

  int _liveRequestSeq = 0;

  // --- OTA 升级控制器 ---
  late final DeviceOtaController _otaController;

  bool get hasNewFirmware => _otaController.hasNewFirmware;
  String get newFirmwareVersion => _otaController.newFirmwareVersion;
  bool get isOtaUpdating => _otaController.isOtaUpdating;
  String get firmwareType => _otaController.firmwareType;
  String get releaseNote => _otaController.releaseNote;
  StreamSubscription? _repoSub;
  StreamSubscription? _dpidSub;
  Timer? _optimisticResetTimer;
  final Set<String> _pendingOptimisticDpids = {};

  FeederViewModel() {
    _otaController = DeviceOtaController(
      deviceRepo: _deviceRepo,
      getDeviceId: () => _deviceId,
      getCurrentFirmwareVersion: () => firmwareVersion,
      onStateChanged: notifyListeners,
      onError: setError,
      setLoading: setLoading,
    );
    _dpidSub = _deviceRepo.onDpidUpdated.listen((event) {
      if (_isDisposed) return;
      if (_deviceId.isNotEmpty && event.deviceId == _deviceId && _optimisticOverrides.isNotEmpty) {
        for (final dpid in event.dpids) {
          _optimisticOverrides.remove(dpid);
          _pendingOptimisticDpids.remove(dpid);
        }
      }
    });
    _repoSub = _deviceRepo.onDeviceUpdated.listen((updatedId) {
      if (_isDisposed) return;
      if (_deviceId.isNotEmpty && (updatedId == _deviceId || updatedId == 'ALL')) {
        if (!isOnline) {
          if (_liveInfo != null || _isLiveLoading || _liveErrorMsg.isNotEmpty) {
            _clearLiveState();
          }
        } else if (_liveInfo == null && !_isLiveLoading && _liveErrorMsg.isEmpty) {
          unawaited(fetchLiveStreamInfo());
        }
        notifyListeners();
      }
    });
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _liveRequestSeq++;
    _optimisticResetTimer?.cancel();
    _otaController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _dpidSub?.cancel();
    _repoSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && _deviceId.isNotEmpty) {
      _deviceRepo.fetchDeviceProperties(_deviceId);
    }
  }

  // ================= 1. 从底表 1、底表 2、硬件表读取基础信息 =================

  DeviceItemDto? get basicInfo => _deviceRepo.getDeviceBasic(_deviceId);

  ProductDto? get productInfo {
    final pid = basicInfo?.productId ?? '';
    return _deviceRepo.getProduct(pid);
  }

  DeviceHardwareInfo get hardwareInfo => _deviceRepo.getDeviceHardwareInfo(_deviceId);

  String get deviceName => basicInfo?.nickname.isNotEmpty == true ? basicInfo!.nickname : 'PETLUX AI Feeder';

  String get productName => productInfo?.name ?? '';

  String get displayId => DeviceBatchHelper().getDisplayBatchNo(_deviceId);

  bool get isOnline => basicInfo?.online ?? false;

  /// 设备网络图片（优先取设备 iconUrl，其次取产品表 thumbnailUrl）
  String get imageUrl {
    final icon = basicInfo?.iconUrl ?? '';
    if (icon.isNotEmpty) return icon;
    return productInfo?.thumbnailUrl ?? '';
  }

  // ================= 2. 从底表 3 (_deviceDpidCache) 读取实时物模型属性 =================

  dynamic _getDpid(FeederThingModel model) {
    if (_optimisticOverrides.containsKey(model.dpid)) {
      return _optimisticOverrides[model.dpid];
    }
    return _deviceRepo.getDpidValue(_deviceId, model.dpid);
  }

  /// 当前工作模式（优先根据各模式布尔 DP 判断，兜底使用 deviceMode）
  FeederMode get currentMode {
    final autoVal = _getDpid(FeederThingModel.autoMode);
    if (autoVal == true || autoVal?.toString() == 'true') {
      return FeederMode.faceAi;
    }
    final semiVal = _getDpid(FeederThingModel.semiautomode);
    if (semiVal == true || semiVal?.toString() == 'true') {
      return FeederMode.infrared;
    }
    final openVal = _getDpid(FeederThingModel.gapingMode);
    if (openVal == true || openVal?.toString() == 'true') {
      return FeederMode.open;
    }
    final modeRaw = _getDpid(FeederThingModel.deviceMode);
    if (modeRaw != null) {
      final int modeVal = int.tryParse(modeRaw.toString()) ?? 2;
      return FeederMode.fromValue(modeVal);
    }
    return FeederMode.open;
  }

  /// 定时模式是否已开启 (DP 3)
  bool get isTimerEnabled {
    final val = _getDpid(FeederThingModel.delayMode);
    return val == true || val?.toString() == 'true';
  }

  /// 推杆限位状态 (DP 9)
  bool get isDoorDispensed {
    final val = _getDpid(FeederThingModel.gapingState);
    return val == true || val?.toString() == 'true';
  }

  /// 童锁开关 (DP 6)
  bool get isChildLock {
    final val = _getDpid(FeederThingModel.childLockSwitch);
    return val == true || val?.toString() == 'true';
  }

  /// 时间水印开关 (DP 103)
  bool get isTimeWatermarkEnabled {
    final val = _getDpid(FeederThingModel.basicOsd);
    return val == true || val?.toString() == 'true';
  }

  /// 画面翻转开关 (DP 106)
  bool get isVideoFlipped {
    final val = _getDpid(FeederThingModel.basicFlip);
    return val == true || val?.toString() == 'true';
  }

  int get deviceStatus {
    final val = _getDpid(FeederThingModel.deviceStatus);
    return int.tryParse(val?.toString() ?? '') ?? 0;
  }

  // --- 优先从硬件表读取固件版本与 Wi-Fi 信息，回退读取 DP 属性 ---
  String get firmwareVersion {
    if (hardwareInfo.mcuVersion.isNotEmpty) return hardwareInfo.mcuVersion;
    if (hardwareInfo.wifiVersion.isNotEmpty) return hardwareInfo.wifiVersion;
    return _getDpid(FeederThingModel.deviceVersion)?.toString() ?? '';
  }

  String get wifiSsid {
    if (hardwareInfo.ssid.isNotEmpty) return hardwareInfo.ssid;
    return _getDpid(FeederThingModel.deviceSsid)?.toString() ?? '';
  }

  String get wifiRssi {
    final dpVal = _getDpid(FeederThingModel.deviceRssi)?.toString() ?? '';
    if (dpVal.isNotEmpty && dpVal != '0') {
      return dpVal.endsWith('dBm') ? dpVal : '${dpVal}dBm';
    }
    final hwRssi = hardwareInfo.rssi.trim();
    if (hwRssi.isNotEmpty && hwRssi != '0') {
      return hwRssi.endsWith('dBm') ? hwRssi : '${hwRssi}dBm';
    }
    return '-';
  }

  String get wifiChannel => hardwareInfo.channel.isNotEmpty ? hardwareInfo.channel : '-';

  String get hardwareAddress {
    if (basicInfo != null && basicInfo!.hardwareId.isNotEmpty) {
      return basicInfo!.hardwareId;
    }
    if (hardwareInfo.imei.isNotEmpty) return hardwareInfo.imei;
    return '-';
  }

  /// 单一时间段解析：{"TimerStart":"...","TimerEnd":"..."} (DP 15)
  FeederTimeRange? get singleTimerRange {
    final val = _getDpid(FeederThingModel.timerModeSchedule);
    if (val == null || val.toString().isEmpty) return null;
    try {
      final Map rawMap = jsonDecode(val.toString()) as Map;
      if (rawMap.containsKey('TimerStart') && rawMap.containsKey('TimerEnd')) {
        final startSec = int.tryParse(rawMap['TimerStart'].toString()) ?? 0;
        final endSec = int.tryParse(rawMap['TimerEnd'].toString()) ?? 0;
        return FeederTimeRange(start: TimeUtils.secondsToTime(startSec), end: TimeUtils.secondsToTime(endSec));
      }
    } catch (_) {}
    return null;
  }

  // ================= 3. 初始化与控制指令下发 =================

  void _clearLiveState() {
    _liveRequestSeq++;
    _liveInfo = null;
    _isLiveLoading = false;
    _liveErrorMsg = '';
  }

  Future<void> initDevice(String id) async {
    final bool isSwitchingDevice = _deviceId.isNotEmpty && _deviceId != id;
    _deviceId = id;
    _optimisticResetTimer?.cancel();
    _optimisticOverrides.clear();
    _pendingOptimisticDpids.clear();
    if (isSwitchingDevice) {
      _otaController.reset();
    }
    _clearLiveState();
    clearError();
    notifyListeners();

    // 仅当已知在线时提前并行拉流；离线禁止发无效拉流请求
    if (isOnline) {
      unawaited(fetchLiveStreamInfo());
    }

    final bool hasCache = _deviceRepo.getDeviceDpidMap(id).isNotEmpty;
    if (!hasCache) setLoading(true);

    try {
      await _deviceRepo.ensureDeviceBasicLoaded(id);
      await Future.wait([_deviceRepo.fetchDeviceProperties(id), checkFirmwareUpdate()]);
    } catch (e) {
      setError(e.toString());
    } finally {
      if (!_isDisposed) {
        if (isLoading) setLoading(false);
        if (isOnline && _liveInfo == null && !_isLiveLoading) {
          unawaited(fetchLiveStreamInfo());
        } else if (!isOnline) {
          _clearLiveState();
        }
        notifyListeners();
      }
    }
  }

  bool _checkOnline() {
    if (!isOnline) {
      setError(_s.deviceOfflineError);
      return false;
    }
    return true;
  }

  Future<bool> _executeOptimistic({
    required DpidValueMap optimisticChanges,
    required CommandAttrList commandPayload,
    required String errorMsg,
  }) async {
    clearError();
    if (!_checkOnline()) return false;

    final Map prev = Map.from(_optimisticOverrides);
    optimisticChanges.forEach((k, v) => _optimisticOverrides[k] = v);
    notifyListeners();

    bool success = false;
    try {
      success = await _deviceRepo.sendDeviceCommand(_deviceId, commandPayload).timeout(const Duration(seconds: 3));
    } catch (_) {
      success = false;
    }
    if (_isDisposed) return false;

    if (!success) {
      _optimisticOverrides
        ..clear()
        ..addAll(prev.cast());
      await _deviceRepo.fetchDeviceProperties(_deviceId);
      setError(errorMsg);
      notifyListeners();
      return false;
    }

    _pendingOptimisticDpids.addAll(optimisticChanges.keys);
    _optimisticResetTimer?.cancel();
    _optimisticResetTimer = Timer(const Duration(seconds: 6), () {
      if (_isDisposed || _deviceId.isEmpty) return;
      bool removed = false;
      for (final key in _pendingOptimisticDpids) {
        if (_optimisticOverrides.remove(key) != null) removed = true;
      }
      _pendingOptimisticDpids.clear();
      if (removed) {
        _deviceRepo.fetchDeviceProperties(_deviceId);
        notifyListeners();
      }
    });
    return true;
  }

  /// 切换模式（敞开 / 红外(半自动) / 猫脸识别(自动)），同时将其他模式（含定时）置为 false
  Future<bool> switchMode(FeederMode mode) async {
    if (_deviceId.isEmpty) return false;
    if (currentMode == mode && !isTimerEnabled) return true;

    final bool isAuto = mode == FeederMode.faceAi;
    final bool isOpen = mode == FeederMode.open;
    final bool isSemiAuto = mode == FeederMode.infrared;

    final CommandAttrList commandPayload = [
      {'dpid': FeederThingModel.autoMode.dpid, 'type': 1, 'value': isAuto},
      {'dpid': FeederThingModel.delayMode.dpid, 'type': 1, 'value': false},
      {'dpid': FeederThingModel.gapingMode.dpid, 'type': 1, 'value': isOpen},
      {'dpid': FeederThingModel.semiautomode.dpid, 'type': 1, 'value': isSemiAuto},
    ];

    return await _executeOptimistic(
      optimisticChanges: {
        FeederThingModel.autoMode.dpid: isAuto,
        FeederThingModel.delayMode.dpid: false,
        FeederThingModel.gapingMode.dpid: isOpen,
        FeederThingModel.semiautomode.dpid: isSemiAuto,
        FeederThingModel.deviceMode.dpid: mode.value,
      },
      commandPayload: commandPayload,
      errorMsg: _s.switchModeFailed,
    );
  }

  /// 开启定时模式：同时将定时(delayMode)与敞开(gapingMode)设为 true，自动与半自动设为 false
  Future<bool> enableTimerWithOpenMode() async {
    if (_deviceId.isEmpty) return false;

    final CommandAttrList commandPayload = [
      {'dpid': FeederThingModel.autoMode.dpid, 'type': 1, 'value': false},
      {'dpid': FeederThingModel.delayMode.dpid, 'type': 1, 'value': true},
      {'dpid': FeederThingModel.gapingMode.dpid, 'type': 1, 'value': true},
      {'dpid': FeederThingModel.semiautomode.dpid, 'type': 1, 'value': false},
    ];

    return await _executeOptimistic(
      optimisticChanges: {
        FeederThingModel.autoMode.dpid: false,
        FeederThingModel.delayMode.dpid: true,
        FeederThingModel.gapingMode.dpid: true,
        FeederThingModel.semiautomode.dpid: false,
        FeederThingModel.deviceMode.dpid: FeederMode.open.value,
      },
      commandPayload: commandPayload,
      errorMsg: _s.enableTimerFailed,
    );
  }

  /// 关闭定时模式
  Future<bool> disableTimerMode() async {
    if (_deviceId.isEmpty) return false;

    return await _executeOptimistic(
      optimisticChanges: {FeederThingModel.delayMode.dpid: false},
      commandPayload: [
        {'dpid': FeederThingModel.delayMode.dpid, 'type': 1, 'value': false},
      ],
      errorMsg: _s.disableTimerFailed,
    );
  }

  /// 敞开模式下手动控制出粮推杆开关 (DP 9)
  Future<bool> toggleFeedSwitch() async {
    if (_deviceId.isEmpty || currentMode != FeederMode.open) return false;
    final targetState = !isDoorDispensed;

    return await _executeOptimistic(
      optimisticChanges: {FeederThingModel.gapingState.dpid: targetState},
      commandPayload: [
        {'dpid': FeederThingModel.gapingState.dpid, 'value': targetState},
      ],
      errorMsg: _s.controlRodFailed,
    );
  }

  /// 切换童锁 (DP 6)
  Future<bool> toggleChildLock() async {
    if (_deviceId.isEmpty) return false;
    final targetState = !isChildLock;

    return await _executeOptimistic(
      optimisticChanges: {FeederThingModel.childLockSwitch.dpid: targetState},
      commandPayload: [
        {'dpid': FeederThingModel.childLockSwitch.dpid, 'type': 1, 'value': targetState},
      ],
      errorMsg: _s.setChildLockFailed,
    );
  }

  /// 切换时间水印 (DP 103)
  Future<bool> toggleTimeWatermark() async {
    if (_deviceId.isEmpty) return false;
    final targetState = !isTimeWatermarkEnabled;

    return await _executeOptimistic(
      optimisticChanges: {FeederThingModel.basicOsd.dpid: targetState},
      commandPayload: [
        {'dpid': FeederThingModel.basicOsd.dpid, 'type': 1, 'value': targetState},
      ],
      errorMsg: _s.setWatermarkFailed,
    );
  }

  /// 切换画面翻转 (DP 106)
  Future<bool> toggleVideoFlip() async {
    if (_deviceId.isEmpty) return false;
    final targetState = !isVideoFlipped;

    return await _executeOptimistic(
      optimisticChanges: {FeederThingModel.basicFlip.dpid: targetState},
      commandPayload: [
        {'dpid': FeederThingModel.basicFlip.dpid, 'type': 1, 'value': targetState},
      ],
      errorMsg: _s.setFlipFailed,
    );
  }

  /// 单次定时范围设置 (DP 15)
  Future<bool> setSingleTimerRange(String start, String end) async {
    if (_deviceId.isEmpty) return false;

    final startSec = TimeUtils.timeToSeconds(start);
    final endSec = TimeUtils.timeToSeconds(end);
    final jsonStr = jsonEncode({'TimerStart': startSec.toString(), 'TimerEnd': endSec.toString()});

    return await _executeOptimistic(
      optimisticChanges: {FeederThingModel.timerModeSchedule.dpid: jsonStr},
      commandPayload: [
        {'dpid': FeederThingModel.timerModeSchedule.dpid, 'type': 3, 'value': jsonStr},
      ],
      errorMsg: _s.setTimerRangeFailed,
    );
  }

  /// 清空定时范围 (DP 15)
  Future<bool> removeTimerRange() async {
    if (_deviceId.isEmpty) return false;
    const jsonStr = '';

    return await _executeOptimistic(
      optimisticChanges: {FeederThingModel.timerModeSchedule.dpid: jsonStr},
      commandPayload: [
        {'dpid': FeederThingModel.timerModeSchedule.dpid, 'type': 3, 'value': jsonStr},
      ],
      errorMsg: _s.clearTimerFailed,
    );
  }

  /// 重置设备网络 (DP 1)
  Future<bool> resetWifi() async {
    clearError();
    if (!_checkOnline() || _deviceId.isEmpty) return false;
    final ok = await _deviceRepo.sendDeviceCommand(_deviceId, [
      {'dpid': FeederThingModel.resetWlan.dpid, 'value': true},
    ]);
    if (!ok) setError(_s.resetWifiFailed);
    return ok;
  }

  // ================= 4. 直播流、OTA、改名、解绑删除 =================

  Future<void> fetchLiveStreamInfo({int camera = 0, int resolution = 0, int retryCount = 1}) async {
    if (_isDisposed || _deviceId.isEmpty) return;
    if (!isOnline) {
      _clearLiveState();
      notifyListeners();
      return;
    }

    final int seq = ++_liveRequestSeq;
    _isLiveLoading = true;
    _liveErrorMsg = '';
    notifyListeners();

    await _fetchLiveInternal(seq: seq, camera: camera, resolution: resolution, retryCount: retryCount);
  }

  Future<void> _fetchLiveInternal({
    required int seq,
    required int camera,
    required int resolution,
    required int retryCount,
  }) async {
    if (_isDisposed || seq != _liveRequestSeq || !isOnline) return;

    try {
      final info = await _deviceRepo.fetchLiveInfo(_deviceId, camera: camera, resolution: resolution);
      if (_isDisposed || seq != _liveRequestSeq || !isOnline) return;

      if (info.isValid) {
        _liveInfo = info;
        _isLiveLoading = false;
        notifyListeners();
        return;
      }

      if (retryCount > 0) {
        await Future.delayed(const Duration(milliseconds: 800));
        await _fetchLiveInternal(seq: seq, camera: camera, resolution: resolution, retryCount: retryCount - 1);
      } else {
        _isLiveLoading = false;
        _liveErrorMsg = _s.liveParamFailed;
        notifyListeners();
      }
    } catch (e) {
      if (_isDisposed || seq != _liveRequestSeq || !isOnline) return;
      if (retryCount > 0) {
        await Future.delayed(const Duration(milliseconds: 800));
        await _fetchLiveInternal(seq: seq, camera: camera, resolution: resolution, retryCount: retryCount - 1);
      } else {
        _isLiveLoading = false;
        _liveErrorMsg = ApiException.from(e).message;
        notifyListeners();
      }
    }
  }

  Future<void> checkFirmwareUpdate() => _otaController.checkFirmwareUpdate();

  Future<bool> startFirmwareUpgrade({int timeoutSeconds = 120}) async {
    clearError();
    if (!_checkOnline()) return false;
    return _otaController.startFirmwareUpgrade(
      timeoutSeconds: timeoutSeconds,
      emptyRecordError: _s.noFirmwareToUpgrade,
      dispatchFailedError: _s.firmwareDispatchFailed,
      timeoutError: _s.upgradeTimeout,
    );
  }

  void stopOtaPolling() => _otaController.stopPolling();

  /// 重命名设备（直接更新底表 2）
  Future<bool> updateDeviceName(String newName) async {
    if (_deviceId.isEmpty) return false;
    setLoading(true);
    final success = await _deviceRepo.renameDevice(_deviceId, newName);
    setLoading(false);
    if (!success) setError(_s.renameFailed);
    return success;
  }

  /// 解绑并删除设备（直接清理底表 2 & 底表 3）
  Future<bool> deleteCurrentDevice() async {
    if (_deviceId.isEmpty) return false;
    setLoading(true);
    final ok = await _deviceRepo.deleteDevice(_deviceId);
    setLoading(false);
    return ok;
  }
}
