import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/core/utils/time_utils.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/models/feeder_live_info.dart';
import 'package:fullxpet/features/device/products/feeder/models/feeder_event_dto.dart';
import 'package:fullxpet/features/device/products/feeder/models/feeder_thing_model.dart';
import 'package:fullxpet/features/device/products/feeder/viewmodels/feeder_event_controller.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/features/device/shared/base_device_viewmodel.dart';

/// 定时区间实体
class FeederTimeRange {
  final String start;
  final String end;

  FeederTimeRange({required this.start, required this.end});

  int get startSeconds => TimeUtils.timeToSeconds(start);
  int get endSeconds => TimeUtils.timeToSeconds(end);
}

class FeederViewModel extends BaseDeviceViewModel {
  FeederLiveInfo? _liveInfo;
  FeederLiveInfo? get liveInfo => _liveInfo;

  bool _isLiveLoading = false;
  bool get isLiveLoading => _isLiveLoading;

  String _liveErrorMsg = '';
  String get liveErrorMsg => _liveErrorMsg;

  int _liveRequestSeq = 0;

  // --- 设备事件独立控制器 ---
  late final FeederEventController _eventController;

  List<FeederEventDto> get events => _eventController.allItems;
  List<FeederEventDto> get filteredEvents => _eventController.filteredItems;
  int get recognizedEventCount => _eventController.recognizedCount;
  FeederEventFilter get eventFilter => _eventController.filter;
  DateTime get eventSelectedDate => _eventController.selectedDate;
  bool get isEventDateToday => _eventController.isSelectedDateToday;
  bool get canGoNextEventDate => _eventController.canGoNextDate;
  bool get isLoadingEvents => _eventController.isLoading;
  bool get isLoadingMoreEvents => _eventController.isLoadingMore;
  bool get hasMoreEvents => _eventController.hasMore;
  String get eventErrorMsg => _eventController.errorMsg;

  FeederViewModel() {
    _eventController = FeederEventController(
      deviceRepo: deviceRepo,
      getDeviceId: () => deviceId,
      getCurrentMode: () => currentMode,
      onStateChanged: notifyListeners,
    );
  }

  @override
  ProductCapability get defaultCapability => ProductConstants.resolveCapability(ProductConstants.pidFeeder);

  @override
  String get deviceVersionDpid => FeederThingModel.deviceVersion.dpid;

  @override
  String get deviceSsidDpid => FeederThingModel.deviceSsid.dpid;

  @override
  String get renameErrorMessage => s.renameFailed;

  @override
  void onDeviceDataUpdated(String updatedId) {
    if (!isOnline) {
      if (_liveInfo != null || _isLiveLoading || _liveErrorMsg.isNotEmpty) {
        _clearLiveState();
      }
    } else if (_liveInfo == null && !_isLiveLoading && _liveErrorMsg.isEmpty) {
      unawaited(fetchLiveStreamInfo());
    }
  }

  @override
  void dispose() {
    _liveRequestSeq++;
    _eventController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && deviceId.isNotEmpty) {
      unawaited(_eventController.refreshIfStale());
    }
  }

  // ================= 1. 喂食器特有物模型属性与硬件信息读取 =================

  dynamic _getDpid(FeederThingModel model) => getDpidValue(model.dpid);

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

  /// 移动侦测开关 (DP 111)
  bool get isMotionDetectionEnabled {
    final val = _getDpid(FeederThingModel.motionSwitch);
    return val == true || val?.toString() == 'true';
  }

  /// 设备音量 (DP 102, 0-100 数值型)；设备尚未上报时返回 null
  int? get deviceVolume {
    final val = _getDpid(FeederThingModel.volumeSet);
    if (val == null) return null;
    final parsed = val is num ? val.toInt() : int.tryParse(val.toString().trim());
    if (parsed == null) return null;
    return parsed.clamp(0, 100);
  }

  int get deviceStatus {
    final val = _getDpid(FeederThingModel.deviceStatus);
    return int.tryParse(val?.toString() ?? '') ?? 0;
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
      final decoded = jsonDecode(val.toString());
      if (decoded is Map && decoded.containsKey('TimerStart') && decoded.containsKey('TimerEnd')) {
        final startSec = int.tryParse(decoded['TimerStart'].toString()) ?? 0;
        final endSec = int.tryParse(decoded['TimerEnd'].toString()) ?? 0;
        return FeederTimeRange(start: TimeUtils.secondsToTime(startSec), end: TimeUtils.secondsToTime(endSec));
      }
    } catch (_) {}
    return null;
  }

  // ================= 2. 初始化与控制指令下发 =================

  void _clearLiveState() {
    _liveRequestSeq++;
    _liveInfo = null;
    _isLiveLoading = false;
    _liveErrorMsg = '';
  }

  Future<void> initDevice(String id) async {
    final bool isSwitchingDevice = beginDeviceSession(id);
    if (isSwitchingDevice) {
      _eventController.reset();
    }
    _clearLiveState();
    notifyListeners();

    // 仅当已知在线时提前并行拉流；离线禁止发无效拉流请求
    if (isOnline) {
      unawaited(fetchLiveStreamInfo());
    }

    // 设备事件独立并行拉取，不阻塞控制面板与视频首帧展示
    unawaited(_eventController.fetchEvents());

    final bool hasCache = deviceRepo.getDeviceDpidMap(id).isNotEmpty;
    if (!hasCache) setLoading(true);

    try {
      await deviceRepo.ensureDeviceBasicLoaded(id);
      if (isDisposed || deviceId != id) return;
      await Future.wait([
        deviceRepo.fetchDeviceProperties(id, policy: PropertySyncPolicy.whenStale, ttl: effectivePropertyTtl),
        checkFirmwareUpdate(),
      ]);
    } catch (e) {
      if (!isDisposed && deviceId == id) {
        setError(ApiException.from(e).message);
      }
    } finally {
      if (!isDisposed && deviceId == id) {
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

  Future<bool> _sendFeederOptimistic({
    required DpidValueMap optimisticChanges,
    required CommandAttrList commandPayload,
    required String errorMsg,
  }) {
    return executeOptimistic(
      optimisticChanges: optimisticChanges,
      commandPayload: commandPayload,
      errorMsg: errorMsg,
      refreshPropertiesOnFailure: true,
    );
  }

  /// 切换模式（敞开 / 红外(半自动) / 识别(自动)），同时将其他模式（含定时）置为 false
  Future<bool> switchMode(FeederMode mode) async {
    if (deviceId.isEmpty) return false;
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

    return _sendFeederOptimistic(
      optimisticChanges: {
        FeederThingModel.autoMode.dpid: isAuto,
        FeederThingModel.delayMode.dpid: false,
        FeederThingModel.gapingMode.dpid: isOpen,
        FeederThingModel.semiautomode.dpid: isSemiAuto,
        FeederThingModel.deviceMode.dpid: mode.value,
      },
      commandPayload: commandPayload,
      errorMsg: s.switchModeFailed,
    );
  }

  /// 开启定时模式：同时将定时(delayMode)与敞开(gapingMode)设为 true，自动与半自动设为 false
  Future<bool> enableTimerWithOpenMode() async {
    if (deviceId.isEmpty) return false;

    final CommandAttrList commandPayload = [
      {'dpid': FeederThingModel.autoMode.dpid, 'type': 1, 'value': false},
      {'dpid': FeederThingModel.delayMode.dpid, 'type': 1, 'value': true},
      {'dpid': FeederThingModel.gapingMode.dpid, 'type': 1, 'value': true},
      {'dpid': FeederThingModel.semiautomode.dpid, 'type': 1, 'value': false},
    ];

    return _sendFeederOptimistic(
      optimisticChanges: {
        FeederThingModel.autoMode.dpid: false,
        FeederThingModel.delayMode.dpid: true,
        FeederThingModel.gapingMode.dpid: true,
        FeederThingModel.semiautomode.dpid: false,
        FeederThingModel.deviceMode.dpid: FeederMode.open.value,
      },
      commandPayload: commandPayload,
      errorMsg: s.enableTimerFailed,
    );
  }

  /// 关闭定时模式
  Future<bool> disableTimerMode() async {
    if (deviceId.isEmpty) return false;

    return _sendFeederOptimistic(
      optimisticChanges: {FeederThingModel.delayMode.dpid: false},
      commandPayload: [
        {'dpid': FeederThingModel.delayMode.dpid, 'type': 1, 'value': false},
      ],
      errorMsg: s.disableTimerFailed,
    );
  }

  /// 敞开模式下手动控制出粮推杆开关 (DP 9)
  Future<bool> toggleFeedSwitch() async {
    if (deviceId.isEmpty || currentMode != FeederMode.open) return false;
    final targetState = !isDoorDispensed;

    return _sendFeederOptimistic(
      optimisticChanges: {FeederThingModel.gapingState.dpid: targetState},
      commandPayload: [
        {'dpid': FeederThingModel.gapingState.dpid, 'value': targetState},
      ],
      errorMsg: s.controlRodFailed,
    );
  }

  /// 切换童锁 (DP 6)
  Future<bool> toggleChildLock() async {
    if (deviceId.isEmpty) return false;
    final targetState = !isChildLock;

    return _sendFeederOptimistic(
      optimisticChanges: {FeederThingModel.childLockSwitch.dpid: targetState},
      commandPayload: [
        {'dpid': FeederThingModel.childLockSwitch.dpid, 'type': 1, 'value': targetState},
      ],
      errorMsg: s.setChildLockFailed,
    );
  }

  /// 切换时间水印 (DP 103)
  Future<bool> toggleTimeWatermark() async {
    if (deviceId.isEmpty) return false;
    final targetState = !isTimeWatermarkEnabled;

    return _sendFeederOptimistic(
      optimisticChanges: {FeederThingModel.basicOsd.dpid: targetState},
      commandPayload: [
        {'dpid': FeederThingModel.basicOsd.dpid, 'type': 1, 'value': targetState},
      ],
      errorMsg: s.setWatermarkFailed,
    );
  }

  /// 切换画面翻转 (DP 106)
  Future<bool> toggleVideoFlip() async {
    if (deviceId.isEmpty) return false;
    final targetState = !isVideoFlipped;

    return _sendFeederOptimistic(
      optimisticChanges: {FeederThingModel.basicFlip.dpid: targetState},
      commandPayload: [
        {'dpid': FeederThingModel.basicFlip.dpid, 'type': 1, 'value': targetState},
      ],
      errorMsg: s.setFlipFailed,
    );
  }

  /// 切换移动侦测开关 (DP 111)
  Future<bool> toggleMotionDetection() async {
    if (deviceId.isEmpty) return false;
    final targetState = !isMotionDetectionEnabled;

    return _sendFeederOptimistic(
      optimisticChanges: {FeederThingModel.motionSwitch.dpid: targetState},
      commandPayload: [
        {'dpid': FeederThingModel.motionSwitch.dpid, 'type': 1, 'value': targetState},
      ],
      errorMsg: s.setMotionDetectionFailed,
    );
  }

  /// 设置设备音量 (DP 102, type: 2 数值型, 范围 0-100)
  Future<bool> setDeviceVolume(int volume) async {
    if (deviceId.isEmpty) return false;
    final int clamped = volume.clamp(0, 100);

    return _sendFeederOptimistic(
      optimisticChanges: {FeederThingModel.volumeSet.dpid: clamped},
      commandPayload: [
        {'dpid': FeederThingModel.volumeSet.dpid, 'type': 2, 'value': clamped},
      ],
      errorMsg: s.setVolumeFailed,
    );
  }

  /// 单次定时范围设置 (DP 15)
  Future<bool> setSingleTimerRange(String start, String end) async {
    if (deviceId.isEmpty) return false;

    final startSec = TimeUtils.timeToSeconds(start);
    final endSec = TimeUtils.timeToSeconds(end);
    final jsonStr = jsonEncode({'TimerStart': startSec.toString(), 'TimerEnd': endSec.toString()});

    return _sendFeederOptimistic(
      optimisticChanges: {FeederThingModel.timerModeSchedule.dpid: jsonStr},
      commandPayload: [
        {'dpid': FeederThingModel.timerModeSchedule.dpid, 'type': 3, 'value': jsonStr},
      ],
      errorMsg: s.setTimerRangeFailed,
    );
  }

  /// 清空定时范围 (DP 15)
  Future<bool> removeTimerRange() async {
    if (deviceId.isEmpty) return false;
    const jsonStr = '';

    return _sendFeederOptimistic(
      optimisticChanges: {FeederThingModel.timerModeSchedule.dpid: jsonStr},
      commandPayload: [
        {'dpid': FeederThingModel.timerModeSchedule.dpid, 'type': 3, 'value': jsonStr},
      ],
      errorMsg: s.clearTimerFailed,
    );
  }

  /// 重置设备网络 (DP 1)
  Future<bool> resetWifi() async {
    clearError();
    if (!checkOnline() || deviceId.isEmpty) return false;
    final String targetDeviceId = deviceId;
    final ok = await deviceRepo.sendDeviceCommand(targetDeviceId, [
      {'dpid': FeederThingModel.resetWlan.dpid, 'value': true},
    ]);
    if (isDisposed || deviceId != targetDeviceId) return false;
    if (!ok) setError(s.resetWifiFailed);
    return ok;
  }

  // ================= 3. 直播流拉取 =================

  Future<void> fetchLiveStreamInfo({int camera = 0, int resolution = 0, int retryCount = 1}) async {
    if (isDisposed || deviceId.isEmpty) return;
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
    if (isDisposed || seq != _liveRequestSeq || !isOnline) return;

    try {
      final info = await deviceRepo.fetchLiveInfo(deviceId, camera: camera, resolution: resolution);
      if (isDisposed || seq != _liveRequestSeq || !isOnline) return;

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
        _liveErrorMsg = s.liveParamFailed;
        notifyListeners();
      }
    } catch (e) {
      if (isDisposed || seq != _liveRequestSeq || !isOnline) return;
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

  // ================= 4. 设备事件桥接方法 =================

  Future<bool> fetchEvents({bool silent = false}) => _eventController.fetchEvents(silent: silent);

  Future<void> loadMoreEvents() => _eventController.loadMoreEvents();

  Future<void> selectEventDate(DateTime date) => _eventController.selectDate(date);

  Future<void> shiftEventDate(int deltaDays) => _eventController.shiftDate(deltaDays);

  void setEventFilter(FeederEventFilter filter) => _eventController.setFilter(filter);

  Future<void> resetEventToTodayView() => _eventController.resetToTodayView();

  Future<void> refreshEventsIfStale() => _eventController.refreshIfStale();

  Future<FeederEventDto> resolveFreshEvent(FeederEventDto event, {bool forceRefresh = false}) =>
      _eventController.resolveFreshEvent(event, forceRefresh: forceRefresh);
}
