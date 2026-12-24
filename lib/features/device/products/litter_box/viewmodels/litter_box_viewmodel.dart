import 'dart:async';
import 'dart:convert';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/core/utils/time_utils.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/models/device_log.dart';
import 'package:fullxpet/features/device/products/litter_box/models/device_thing_model.dart';
import 'package:fullxpet/features/device/products/litter_box/viewmodels/litter_box_log_controller.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/features/device/shared/base_device_viewmodel.dart';

typedef DeviceLogList = List<DeviceLog>;
typedef StringList = List<String>;
typedef IntMap = Map<String, int>;
typedef StringMap = Map<String, String>;

class LitterBoxViewModel extends BaseDeviceViewModel {
  /// Wi-Fi 信号良好阈值（与项目内 WifiPickerSheet 的 -75dBm 分档保持一致）
  static const int _goodWifiRssiThresholdDbm = -75;

  static const int litterRecommendedMinGrams = 2500;
  static const int litterRecommendedMaxGrams = 3500;

  final StringList autoModeOptions = const ['1', '2', '3', '4', '5'];

  // --- 今日日志独立控制器 ---
  late final LitterBoxLogController _logController;

  DeviceLogList get logs => _logController.logs;
  bool get isLoadingLogs => _logController.isLoadingLogs;
  bool get isLoadingMoreLogs => _logController.isLoadingMoreLogs;
  bool get hasMoreLogs => _logController.hasMoreLogs;

  int _savedCalibrationWeight = 5000;
  String _currentTimeZoneId = 'Asia/Shanghai';
  String _currentTimeZoneOffset = 'UTC+08:00';

  int get savedCalibrationWeight => _savedCalibrationWeight;
  String get currentTimeZoneId => _currentTimeZoneId;

  LitterBoxViewModel() {
    _logController = LitterBoxLogController(
      deviceRepo: deviceRepo,
      getDeviceId: () => deviceId,
      onStateChanged: notifyListeners,
    );
  }

  @override
  ProductCapability get defaultCapability => ProductConstants.resolveCapability(ProductConstants.pidLitterBoxV3);

  @override
  String get deviceVersionDpid => DeviceThingModel.deviceVersion.dpid;

  @override
  String get deviceSsidDpid => DeviceThingModel.deviceSsid.dpid;

  @override
  bool get isDeviceOperating => isOperating;

  @override
  void onBackgroundCompensate(String targetId) {
    unawaited(deviceRepo.fetchTodayToiletStats(targetId, forceRefresh: true));
    unawaited(fetchTodayLogs());
  }

  @override
  void onMqttReconnectedCompensate(String targetId) {
    unawaited(deviceRepo.fetchTodayToiletStats(targetId, forceRefresh: true));
    unawaited(fetchTodayLogs());
  }

  @override
  void onDpidsConfirmed(Set<String> dpids) {
    if (dpids.contains(DeviceThingModel.deviceStatus.dpid) || dpids.contains(DeviceThingModel.deviceExecute.dpid)) {
      removeOptimisticOverrides([DeviceThingModel.deviceExecute.dpid, DeviceThingModel.deviceStatus.dpid]);
    }
  }

  @override
  void dispose() {
    _logController.dispose();
    super.dispose();
  }

  // ================= 1. 型号能力与网络/时区状态读取 =================

  bool get isV4 => productId == ProductConstants.pidLitterBoxV4;
  bool get supportPlasma => capability.supportPlasma;
  bool get supportWeighing => capability.supportWeighing;
  bool get hasCameraStream => basicInfo?.advancedFeatures.ipcStream ?? false;

  String get currentTimeZoneOffset {
    final dpVal = _getDpid(DeviceThingModel.timeZone)?.toString().trim() ?? '';
    if (dpVal.isNotEmpty) {
      final hours = double.tryParse(dpVal);
      if (hours != null) {
        final totalMinutes = (hours * 60).round();
        final sign = totalMinutes >= 0 ? '+' : '-';
        final absH = (totalMinutes.abs() ~/ 60).toString().padLeft(2, '0');
        final absM = (totalMinutes.abs() % 60).toString().padLeft(2, '0');
        return 'UTC$sign$absH:$absM';
      }
      return dpVal;
    }
    return _currentTimeZoneOffset;
  }

  /// 解析当前有效的 Wi-Fi 信号强度（dBm）；未上报或为 0 时返回 null
  int? get wifiRssiDbm {
    final dpVal = _getDpid(DeviceThingModel.deviceRssi)?.toString().trim() ?? '';
    final hwVal = hardwareInfo.rssi.trim();
    final raw = (dpVal.isNotEmpty && dpVal != '0') ? dpVal : hwVal;
    if (raw.isEmpty || raw == '0') return null;
    final cleaned = raw.replaceFirst(RegExp(r'dBm$', caseSensitive: false), '').trim();
    final parsed = int.tryParse(cleaned);
    if (parsed == null || parsed == 0) return null;
    return parsed;
  }

  /// 设备网络状态：离线返回 false；在线且有有效信号值时按 >= -75dBm 判定；在线但尚未上报信号值时返回 true
  bool get isNetworkGood {
    if (!isOnline) return false;
    final rssi = wifiRssiDbm;
    if (rssi == null) return true;
    return rssi >= _goodWifiRssiThresholdDbm;
  }

  String get wifiRssi {
    final rssi = wifiRssiDbm;
    if (rssi != null) return '${rssi}dBm';
    final dpVal = _getDpid(DeviceThingModel.deviceRssi)?.toString().trim() ?? '';
    if (dpVal.isNotEmpty && dpVal != '0') {
      return dpVal.endsWith('dBm') ? dpVal : '${dpVal}dBm';
    }
    final hwRssi = hardwareInfo.rssi.trim();
    if (hwRssi.isNotEmpty && hwRssi != '0') {
      return hwRssi.endsWith('dBm') ? hwRssi : '${hwRssi}dBm';
    }
    return '';
  }

  String get wifiIp {
    final ip = _getDpid(DeviceThingModel.deviceIp)?.toString().trim() ?? '';
    return ip.isNotEmpty ? ip : '-';
  }

  String get wifiMac {
    final dpMac = _getDpid(DeviceThingModel.deviceMac)?.toString().trim() ?? '';
    return dpMac.isNotEmpty ? dpMac : '-';
  }

  // ================= 2. 实时物模型属性读取 =================

  dynamic _getDpid(DeviceThingModel model) => getDpidValue(model.dpid);

  /// 今日如厕次数：来自今日 attr-logs(dpid=208 > 0) + MQTT 实时增量，脱离快照 DP 207
  int get todayTimes => deviceRepo.getTodayToiletStats(deviceId)?.count ?? 0;

  /// 上次如厕时长（秒）：来自今日最新一条 208 > 0 记录，跨天自动归零，脱离快照 DP 208
  int get averageSeconds => deviceRepo.getTodayToiletStats(deviceId)?.lastSeconds ?? 0;

  int get litterWeightGrams => int.tryParse(_getDpid(DeviceThingModel.litterWeight)?.toString() ?? '0') ?? 0;
  double get litterPercent => (litterWeightGrams / litterRecommendedMaxGrams).clamp(0.0, 1.0);

  int get shitWeightGrams => int.tryParse(_getDpid(DeviceThingModel.shitWeight)?.toString() ?? '0') ?? 0;

  ExecuteAction get currentAction {
    if (!isOnline) return ExecuteAction.idle;
    final rawExec = int.tryParse(_getDpid(DeviceThingModel.deviceExecute)?.toString() ?? '') ?? 0;
    return ExecuteAction.fromValue(rawExec);
  }

  String get deviceStatusCode => _getDpid(DeviceThingModel.deviceStatus)?.toString().trim() ?? '0';

  bool get isPaused => isOnline && deviceStatusCode == '2';

  bool get isOperating {
    if (!isOnline) return false;
    final exec = _getDpid(DeviceThingModel.deviceExecute)?.toString().trim() ?? '0';
    return deviceStatusCode != '0' || exec != '0';
  }

  /// 顶部状态胶囊统一文案（与 isOperating 保持完全一致的判定口径）
  String resolveStatusLabel(S s) {
    if (!isOnline) return s.offline;
    if (isPaused) return s.paused;
    if (currentAction != ExecuteAction.idle) {
      return currentAction.getLocalizedLabel(s);
    }
    if (isOperating) return s.running;
    return s.actionIdle;
  }

  /// 卡扣状态 (DP 21)：true=已扣紧，false=未扣紧；离线或未上报返回 null
  bool? get isBuckleFastened {
    if (!isOnline) return null;
    final val = _getDpid(DeviceThingModel.installLoose);
    if (val == null) return null;
    if (val is bool) return val;
    final str = val.toString().trim().toLowerCase();
    if (str == 'true' || str == '1') return true;
    if (str == 'false' || str == '0') return false;
    return null;
  }

  WorkMode get workMode {
    final val = _getDpid(DeviceThingModel.deviceMode);
    return WorkMode.fromValue(int.tryParse(val?.toString() ?? '0') ?? 0);
  }

  bool get isDndEnabled {
    final val = _getDpid(DeviceThingModel.notdisturbModeStatus);
    return val == true || val?.toString() == 'true';
  }

  /// 勿扰模式生效态（强绑定自动模式，作为 UI 高亮与切换的单一真相源）
  bool get isDndActive => workMode == WorkMode.auto && isDndEnabled;

  bool get isChildLockEnabled {
    final val = _getDpid(DeviceThingModel.childLockSwitch);
    return val == true || val?.toString() == 'true';
  }

  bool get isPlasmaEnabled {
    final val = _getDpid(DeviceThingModel.palsmaState);
    return val == true || val?.toString() == 'true';
  }

  int get autoDelayMinutes {
    final sec = int.tryParse(_getDpid(DeviceThingModel.autoModeDelay)?.toString() ?? '60') ?? 60;
    return (sec ~/ 60).clamp(1, 30);
  }

  /// 匹配滚轮选择器最接近的合法档位（优先精确命中；超出档位上限时停靠最近边界而非跳回 1 分钟）
  int get autoModeIndex {
    final exactIdx = autoModeOptions.indexOf(autoDelayMinutes.toString());
    if (exactIdx != -1) return exactIdx;

    int bestIdx = 0;
    int bestDiff = 1 << 30;
    for (int i = 0; i < autoModeOptions.length; i++) {
      final optionMinutes = int.tryParse(autoModeOptions[i]);
      if (optionMinutes == null) continue;
      final diff = (optionMinutes - autoDelayMinutes).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestIdx = i;
      }
    }
    return bestIdx;
  }

  StringMap get dndTimeRange {
    final val = _getDpid(DeviceThingModel.notdisturbModeSchedule);
    String start = '22:00';
    String end = '06:00';
    if (val != null) {
      try {
        final decoded = jsonDecode(val.toString());
        if (decoded is Map) {
          if (decoded.containsKey('TimerStart')) {
            start = TimeUtils.secondsToTime(int.parse(decoded['TimerStart'].toString()));
          }
          if (decoded.containsKey('TimerEnd')) {
            end = TimeUtils.secondsToTime(int.parse(decoded['TimerEnd'].toString()));
          }
        }
      } catch (_) {}
    }
    return {'start': start, 'end': end};
  }

  String get dndRangeText => '${dndTimeRange['start']} - ${dndTimeRange['end']}';

  IntMap get plasmaSchedule {
    final val = _getDpid(DeviceThingModel.plasmaSchedule);
    if (val != null && val.toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(val.toString());
        if (decoded is Map) {
          return {
            'runTime': int.tryParse(decoded['runTime']?.toString() ?? '0') ?? 0,
            'outTime': int.tryParse(decoded['outTime']?.toString() ?? '0') ?? 0,
          };
        }
      } catch (_) {}
    }
    return {'runTime': 3600, 'outTime': 1800};
  }

  bool get isPlasmaAlwaysOn {
    final sched = plasmaSchedule;
    return sched['runTime'] == 0 && sched['outTime'] == 0;
  }

  StringList get timerList {
    final val = _getDpid(DeviceThingModel.timerModeSchedule);
    if (val == null) return [];
    try {
      final decoded = jsonDecode(val.toString());
      if (decoded is! List) return [];
      final StringList result = [];
      for (final t in decoded) {
        final int seconds = int.parse(t.toString());
        result.add(TimeUtils.secondsToTime(seconds));
      }
      result.sort();
      return result;
    } catch (_) {
      return [];
    }
  }

  String get modeSubParamText {
    if (isDndActive) {
      return s.dndPeriod(dndRangeText);
    }
    switch (workMode) {
      case WorkMode.auto:
        return s.autoDelayMinutesText(autoDelayMinutes);
      case WorkMode.timer:
        return s.timerCleanGroups(timerList.length);
      case WorkMode.manual:
        return s.manualOnlyClean;
    }
  }

  // ================= 3. 初始化加载与主控指令下发 =================

  Future<void> initDevice(String id) async {
    final bool isSwitchingDevice = beginDeviceSession(id);
    if (isSwitchingDevice) {
      _logController.reset();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      if (isDisposed || deviceId != id) return;
      _savedCalibrationWeight = prefs.getInt('calibration_weight_$id') ?? 5000;
      _currentTimeZoneId = await FlutterTimezone.getLocalTimezone();
      if (isDisposed || deviceId != id) return;
      _currentTimeZoneOffset = TimeUtils.calculateOffsetStr(_currentTimeZoneId);
    } catch (_) {}

    if (isDisposed || deviceId != id) return;

    if (deviceRepo.getDeviceDpidMap(id).isNotEmpty) {
      notifyListeners();
      await _refreshAll(id, showLoading: false);
      return;
    }

    _logController.reset();
    await _refreshAll(id, showLoading: true);
  }

  Future<void> _refreshAll(String id, {required bool showLoading}) async {
    if (showLoading) setLoading(true);
    try {
      await deviceRepo.ensureDeviceBasicLoaded(id);
      if (isDisposed || deviceId != id) return;
      await Future.wait([
        deviceRepo.fetchDeviceProperties(id, policy: PropertySyncPolicy.whenStale, ttl: effectivePropertyTtl),
        deviceRepo.fetchTodayToiletStats(id),
        fetchTodayLogs(),
        checkFirmwareUpdate(),
      ]);
    } catch (e) {
      if (!isDisposed && deviceId == id) {
        setError(ApiException.from(e).message);
      }
    } finally {
      if (!isDisposed && deviceId == id) {
        if (showLoading) setLoading(false);
        notifyListeners();
      }
    }
  }

  /// 切换主工作模式（自动 / 定时 / 手动）：
  /// - 已在自动模式时重复点击自动模式直接返回（不影响当前勿扰开关）；
  /// - 从定时/手动切回自动，或切到定时/手动时，若勿扰状态为 true 均同步置 false。
  Future<void> setWorkMode(WorkMode mode) async {
    if (!checkOnline()) return;
    if (workMode == mode && (mode == WorkMode.auto || !isDndEnabled)) return;

    final CommandAttrList payload = [
      {'dpid': DeviceThingModel.deviceMode.dpid, 'value': mode.value.toString()},
    ];
    final DpidValueMap optimistic = {DeviceThingModel.deviceMode.dpid: mode.value};

    if (isDndEnabled) {
      payload.add({'dpid': DeviceThingModel.notdisturbModeStatus.dpid, 'value': false});
      optimistic[DeviceThingModel.notdisturbModeStatus.dpid] = false;
    }

    await executeOptimistic(optimisticChanges: optimistic, commandPayload: payload, errorMsg: s.operationFailed);
  }

  /// 切换勿扰模式（强绑定自动模式）：
  /// - 开启勿扰时若当前不是自动模式，同步切为自动模式；
  /// - 关闭勿扰时仅关闭勿扰，保持当前自动模式不变。
  Future<void> toggleDnd() async {
    if (!checkOnline()) return;
    final target = !isDndActive;

    final CommandAttrList payload = [];
    final DpidValueMap optimistic = {};

    if (target && workMode != WorkMode.auto) {
      payload.add({'dpid': DeviceThingModel.deviceMode.dpid, 'value': WorkMode.auto.value.toString()});
      optimistic[DeviceThingModel.deviceMode.dpid] = WorkMode.auto.value;
    }

    payload.add({'dpid': DeviceThingModel.notdisturbModeStatus.dpid, 'value': target});
    optimistic[DeviceThingModel.notdisturbModeStatus.dpid] = target;

    await executeOptimistic(optimisticChanges: optimistic, commandPayload: payload, errorMsg: s.operationFailed);
  }

  Future<void> executeAction(ExecuteAction action) async {
    if (!checkOnline() || isOperating) return;

    String? targetDpid;
    if (action == ExecuteAction.cleaning) {
      targetDpid = DeviceThingModel.cleanCatLitter.dpid;
    } else if (action == ExecuteAction.smoothing) {
      targetDpid = DeviceThingModel.flatCatLitter.dpid;
    } else if (action == ExecuteAction.emptying) {
      targetDpid = DeviceThingModel.emptyCatLitter.dpid;
    }
    if (targetDpid == null) return;

    await executeOptimistic(
      optimisticChanges: {DeviceThingModel.deviceExecute.dpid: action.value},
      commandPayload: [
        {'dpid': targetDpid, 'value': true},
      ],
      errorMsg: s.operationFailed,
    );
  }

  Future<void> togglePlasma() async {
    if (!checkOnline()) return;
    final target = !isPlasmaEnabled;
    await executeOptimistic(
      optimisticChanges: {DeviceThingModel.palsmaState.dpid: target},
      commandPayload: [
        {'dpid': DeviceThingModel.palsmaState.dpid, 'value': target},
      ],
      errorMsg: s.operationFailed,
    );
  }

  Future<void> toggleChildLock() async {
    if (!checkOnline()) return;
    final target = !isChildLockEnabled;
    await executeOptimistic(
      optimisticChanges: {DeviceThingModel.childLockSwitch.dpid: target},
      commandPayload: [
        {'dpid': DeviceThingModel.childLockSwitch.dpid, 'value': target},
      ],
      errorMsg: s.operationFailed,
    );
  }

  // ================= 4. 设置页与二级子页面动作 =================

  Future<void> updateAutoModeDelay(int index) async {
    if (!checkOnline()) return;
    if (index < 0 || index >= autoModeOptions.length) return;
    final int minutes = int.parse(autoModeOptions[index]);
    final int seconds = minutes * 60;

    await executeOptimistic(
      optimisticChanges: {DeviceThingModel.autoModeDelay.dpid: seconds},
      commandPayload: [
        {'dpid': DeviceThingModel.autoModeDelay.dpid, 'value': seconds.toString()},
      ],
      errorMsg: s.operationFailed,
    );
  }

  Future<void> setDndTime(String start, String end) async {
    if (!checkOnline()) return;
    final int startSec = TimeUtils.timeToSeconds(start);
    final int endSec = TimeUtils.timeToSeconds(end);
    final newJsonStr = jsonEncode({'TimerStart': startSec.toString(), 'TimerEnd': endSec.toString()});

    await executeOptimistic(
      optimisticChanges: {DeviceThingModel.notdisturbModeSchedule.dpid: newJsonStr},
      commandPayload: [
        {'dpid': DeviceThingModel.notdisturbModeSchedule.dpid, 'value': newJsonStr},
      ],
      errorMsg: s.operationFailed,
    );
  }

  String _formatTimeZoneDpValue(Duration offset) {
    return (offset.inMinutes / 60.0).toString();
  }

  Future<bool> setTimeZone({required String tzId, required String offsetStr, required Duration offset}) async {
    if (!checkOnline()) return false;

    final dpValue = _formatTimeZoneDpValue(offset);

    final ok = await executeOptimistic(
      optimisticChanges: {DeviceThingModel.timeZone.dpid: dpValue},
      commandPayload: [
        {'dpid': DeviceThingModel.timeZone.dpid, 'value': dpValue},
      ],
      errorMsg: s.operationFailed,
    );
    if (isDisposed) return false;

    if (ok) {
      _currentTimeZoneId = tzId;
      _currentTimeZoneOffset = offsetStr;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> submitTimers(StringList timers) async {
    if (!checkOnline()) return false;
    final sorted = timers.toSet().toList()..sort();
    final timersJsonString = jsonEncode(sorted.map((time) => TimeUtils.timeToSeconds(time).toString()).toList());

    return executeOptimistic(
      optimisticChanges: {DeviceThingModel.timerModeSchedule.dpid: timersJsonString},
      commandPayload: [
        {'dpid': DeviceThingModel.timerModeSchedule.dpid, 'value': timersJsonString},
      ],
      errorMsg: s.operationFailed,
    );
  }

  Future<bool> startCalibrationStep1() async {
    if (!checkOnline()) return false;
    final String targetDeviceId = deviceId;
    setLoading(true);
    final success = await executeWithTimeout(
      () => deviceRepo.sendDeviceCommand(targetDeviceId, [
        {'dpid': DeviceThingModel.prepareCalibration.dpid, 'value': true},
      ]),
    );
    if (isDisposed || deviceId != targetDeviceId) return false;
    setLoading(false);
    if (!success) setError(s.operationFailed);
    return success;
  }

  Future<bool> submitCalibrationStep3(int weightGrams) async {
    if (!checkOnline()) return false;
    final String targetDeviceId = deviceId;
    setLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('calibration_weight_$targetDeviceId', weightGrams);
      if (isDisposed || deviceId != targetDeviceId) return false;
      _savedCalibrationWeight = weightGrams;
    } catch (_) {}

    final success = await executeWithTimeout(
      () => deviceRepo.sendDeviceCommand(targetDeviceId, [
        {'dpid': DeviceThingModel.calibrationWeight.dpid, 'value': weightGrams},
        {'dpid': DeviceThingModel.calibration.dpid, 'value': true},
      ]),
    );
    if (isDisposed || deviceId != targetDeviceId) return false;
    setLoading(false);
    if (!success) setError(s.operationFailed);
    return success;
  }

  Future<bool> resetWifi() async {
    if (!checkOnline()) return false;
    final String targetDeviceId = deviceId;
    setLoading(true);
    final success = await executeWithTimeout(
      () => deviceRepo.sendDeviceCommand(targetDeviceId, [
        {'dpid': DeviceThingModel.resetWlan.dpid, 'value': true},
      ]),
    );
    if (isDisposed || deviceId != targetDeviceId) return false;
    setLoading(false);
    if (!success) setError(s.operationFailed);
    return success;
  }

  Future<void> setPlasmaSchedule({required int runSeconds, required int outSeconds}) async {
    if (!checkOnline()) return;
    int safeRun = runSeconds.clamp(0, 7200);
    int safeOut = outSeconds.clamp(0, 21600);
    if (safeRun == 0 && safeOut != 0) safeRun = 60;
    if (safeOut == 0 && safeRun != 0) safeOut = 60;

    final newJsonStr = jsonEncode({'runTime': safeRun.toString(), 'outTime': safeOut.toString()});

    await executeOptimistic(
      optimisticChanges: {DeviceThingModel.plasmaSchedule.dpid: newJsonStr},
      commandPayload: [
        {'dpid': DeviceThingModel.plasmaSchedule.dpid, 'value': newJsonStr},
      ],
      errorMsg: s.operationFailed,
    );
  }

  // ================= 5. 今日日志桥接方法 =================

  Future<void> fetchTodayLogs() => _logController.fetchTodayLogs();

  Future<void> loadMoreTodayLogs() => _logController.loadMoreTodayLogs();
}
