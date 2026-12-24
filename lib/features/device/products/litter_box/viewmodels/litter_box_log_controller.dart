import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fullxpet/features/device/models/device_log.dart';
import 'package:fullxpet/features/device/models/mqtt_attr_report_dto.dart';
import 'package:fullxpet/features/device/products/litter_box/models/device_thing_model.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';

/// 猫砂盆今日日志控制器（参考 DeviceOtaController 模式）
/// 独立管理今日日志时间窗口分页、空页自动续拉、翻页 Token / 事件键去重、跨天清零与 MQTT 实时入列
class LitterBoxLogController {
  static const int _logPageSize = 20;
  static const int _maxEmptyPageAutoAdvance = 5;
  static const int _toiletDedupWindowMs = 10 * 1000;

  final DeviceRepository _deviceRepo;
  final String Function() _getDeviceId;
  final VoidCallback _onStateChanged;

  final List<DeviceLog> _logs = [];
  List<DeviceLog> get logs => List.unmodifiable(_logs);

  bool _isLoadingLogs = false;
  bool _isLoadingMoreLogs = false;
  bool _hasMoreLogs = false;
  String? _nextLogPageToken;
  String? _logsWindowFromIso;
  String? _logsWindowToIso;
  String _logsDateKey = '';
  int _logsRequestSeq = 0;
  bool _isDisposed = false;

  final Set<String> _seenPageTokens = {};
  final Set<String> _seenLogKeys = {};
  StreamSubscription<MqttAttrReportDto>? _mqttReportSub;

  bool get isLoadingLogs => _isLoadingLogs;
  bool get isLoadingMoreLogs => _isLoadingMoreLogs;
  bool get hasMoreLogs => _hasMoreLogs;

  LitterBoxLogController({
    required DeviceRepository deviceRepo,
    required String Function() getDeviceId,
    required VoidCallback onStateChanged,
  }) : _deviceRepo = deviceRepo,
       _getDeviceId = getDeviceId,
       _onStateChanged = onStateChanged {
    _mqttReportSub = _deviceRepo.onMqttAttrReport.listen(_handleMqttLogReport);
  }

  /// 需纳入今日运行动态的物模型 DPID 过滤列表
  String get _logDpidFilter => [
    DeviceThingModel.resetWlan.dpid,
    DeviceThingModel.deviceExecute.dpid,
    DeviceThingModel.catEntry.dpid,
    DeviceThingModel.calibration.dpid,
    DeviceThingModel.excretionTimeDay.dpid,
  ].join(',');

  String _formatIsoUtc(DateTime dt) => '${dt.toUtc().toIso8601String().split('.').first}Z';

  String _todayDateKey([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int? _normalizeServerTsMs(int? raw) {
    if (raw == null || raw <= 0) return null;
    if (raw < 100000000000) return raw * 1000;
    if (raw > 100000000000000) return raw ~/ 1000;
    return raw;
  }

  DateTime? _parseIsoUtc(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final direct = DateTime.tryParse(trimmed);
    if (direct != null) return direct.toUtc();
    final clamped = trimmed.replaceFirstMapped(RegExp(r'(\.\d{6})\d+'), (m) => m.group(1) ?? '');
    return DateTime.tryParse(clamped)?.toUtc();
  }

  bool _isTruthy(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final str = value?.toString().trim().toLowerCase() ?? '';
    return str == 'true' || str == '1';
  }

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

  /// 10 秒同秒数如厕日志防重（与 DeviceRepository 今日统计口径保持 100% 一致）
  bool _hasNearToiletLog(Iterable<DeviceLog> list, {required DateTime localTime, required String secStr}) {
    final int targetMs = localTime.millisecondsSinceEpoch;
    for (final item in list) {
      if (item.type == DeviceLogType.catToilet &&
          item.content == secStr &&
          (item.time.millisecondsSinceEpoch - targetMs).abs() <= _toiletDedupWindowMs) {
        return true;
      }
    }
    return false;
  }

  /// 识别上线/重连全量属性上报包，避免将残留旧属性误插入底部运行动态
  bool _isFullSyncReport(MqttAttrReportDto report) {
    if (report.changedAttributes.isEmpty) return true;
    final changes = report.changedAttributes;
    return changes.containsKey(DeviceThingModel.deviceSsid.dpid) ||
        changes.containsKey(DeviceThingModel.deviceIp.dpid) ||
        changes.containsKey(DeviceThingModel.deviceMac.dpid) ||
        changes.containsKey(DeviceThingModel.deviceVersion.dpid) ||
        changes.containsKey(DeviceThingModel.timeZone.dpid);
  }

  /// 重置全部日志分页、去重集合与请求序号（切换设备或初始化无缓存时调用）
  void reset() {
    _logsRequestSeq++;
    _logs.clear();
    _seenLogKeys.clear();
    _seenPageTokens.clear();
    _nextLogPageToken = null;
    _logsWindowFromIso = null;
    _logsWindowToIso = null;
    _logsDateKey = '';
    _hasMoreLogs = false;
    _isLoadingLogs = false;
    _isLoadingMoreLogs = false;
  }

  /// 销毁控制器并取消 MQTT 属性上报监听
  void dispose() {
    _isDisposed = true;
    _logsRequestSeq++;
    _mqttReportSub?.cancel();
    _mqttReportSub = null;
  }

  /// 将单条物模型 DP 变更映射为业务日志项与去重值键；无需展示的噪声事件返回 null
  ({DeviceLog log, String valKey})? _buildLogEntry(String dpid, dynamic rawVal, DateTime localTime) {
    if (dpid == DeviceThingModel.deviceExecute.dpid) {
      final act = ExecuteAction.fromValue(int.tryParse(rawVal?.toString() ?? '') ?? 0);
      if (act == ExecuteAction.idle || act == ExecuteAction.resetting) {
        return null;
      }
      return (
        log: DeviceLog(time: localTime, type: DeviceLogType.executeAction, content: act.name),
        valKey: '${act.value}',
      );
    }
    if (dpid == DeviceThingModel.excretionTimeDay.dpid) {
      final sec = _parsePositiveSeconds(rawVal);
      if (sec <= 0) return null;
      return (log: DeviceLog(time: localTime, type: DeviceLogType.catToilet, content: sec.toString()), valKey: '$sec');
    }
    if (dpid == DeviceThingModel.catEntry.dpid) {
      if (!_isTruthy(rawVal)) return null;
      return (log: DeviceLog(time: localTime, type: DeviceLogType.catEntry), valKey: 'true');
    }
    if (dpid == DeviceThingModel.calibration.dpid) {
      if (!_isTruthy(rawVal)) return null;
      return (log: DeviceLog(time: localTime, type: DeviceLogType.calibration), valKey: 'true');
    }
    if (dpid == DeviceThingModel.resetWlan.dpid) {
      if (!_isTruthy(rawVal)) return null;
      return (log: DeviceLog(time: localTime, type: DeviceLogType.resetWifi), valKey: 'true');
    }
    return null;
  }

  /// 监听当前设备 MQTT 增量属性上报，按事件时间戳 + DPID + 值键去重后插入日志头部（拦截全量包、跨天自动清空）
  void _handleMqttLogReport(MqttAttrReportDto report) {
    final deviceId = _getDeviceId();
    if (_isDisposed || deviceId.isEmpty || report.deviceId != deviceId) return;
    if (_isFullSyncReport(report)) return;

    final changes = report.changedAttributes;
    if (changes.isEmpty) return;

    final int? normalizedTsMs = _normalizeServerTsMs(report.at);
    final eventTimeUtc = normalizedTsMs != null
        ? DateTime.fromMillisecondsSinceEpoch(normalizedTsMs, isUtc: true)
        : DateTime.now().toUtc();
    final localTime = eventTimeUtc.toLocal();
    final String todayKey = _todayDateKey();
    if (_todayDateKey(localTime) != todayKey) return;

    if (_logsDateKey.isNotEmpty && _logsDateKey != todayKey) {
      _logs.clear();
      _seenLogKeys.clear();
      _seenPageTokens.clear();
      _nextLogPageToken = null;
      _hasMoreLogs = false;
    }
    _logsDateKey = todayKey;

    final tsMs = eventTimeUtc.millisecondsSinceEpoch;
    final List<DeviceLog> incoming = [];
    changes.forEach((dpid, rawVal) {
      final built = _buildLogEntry(dpid, rawVal, localTime);
      if (built == null) return;
      final key = '$tsMs|$dpid|${built.valKey}';
      if (_seenLogKeys.contains(key)) return;
      if (built.log.type == DeviceLogType.catToilet &&
          (_hasNearToiletLog(_logs, localTime: localTime, secStr: built.log.content) ||
              _hasNearToiletLog(incoming, localTime: localTime, secStr: built.log.content))) {
        return;
      }
      _seenLogKeys.add(key);
      incoming.add(built.log);
    });

    if (incoming.isNotEmpty) {
      _logs.insertAll(0, incoming);
      _onStateChanged();
    }
  }

  /// 解析接口返回的原始日志记录并执行批内与历史去重
  List<DeviceLog> _parseLogItems(
    List<DeviceLogRawItem> items, {
    required String todayKey,
    required Set<String> batchKeys,
    Set<String>? existingKeys,
    List<DeviceLog>? existingLogs,
  }) {
    final List<DeviceLog> parsed = [];
    for (final item in items) {
      final parsedUtc = _parseIsoUtc(item.ts);
      if (parsedUtc == null || item.values.isEmpty) continue;
      final localTime = parsedUtc.toLocal();
      if (_todayDateKey(localTime) != todayKey) continue;
      final tsMs = parsedUtc.millisecondsSinceEpoch;

      for (final valObj in item.values) {
        final built = _buildLogEntry(valObj.dpid, valObj.value, localTime);
        if (built == null) continue;
        final key = '$tsMs|${valObj.dpid}|${built.valKey}';
        if (batchKeys.contains(key) || (existingKeys?.contains(key) ?? false)) {
          continue;
        }
        if (built.log.type == DeviceLogType.catToilet &&
            (_hasNearToiletLog(parsed, localTime: localTime, secStr: built.log.content) ||
                (existingLogs != null &&
                    _hasNearToiletLog(existingLogs, localTime: localTime, secStr: built.log.content)))) {
          continue;
        }

        batchKeys.add(key);
        parsed.add(built.log);
      }
    }
    return parsed;
  }

  /// 拉取今日日志第 1 页（锁定本次自然日时间窗口；若整页均为过滤噪声则自动续拉，最多 5 页）
  Future<void> fetchTodayLogs() async {
    final deviceId = _getDeviceId();
    if (_isDisposed || deviceId.isEmpty) return;

    final int seq = ++_logsRequestSeq;
    _isLoadingLogs = true;
    _isLoadingMoreLogs = false;
    _onStateChanged();

    try {
      final now = DateTime.now();
      final todayKey = _todayDateKey(now);
      final todayStart = DateTime(now.year, now.month, now.day);
      // 终点取次日零点覆盖 23:59:59.999 无盲区，解析层按本地 todayKey 严格过滤防串日
      final nextDayStart = DateTime(now.year, now.month, now.day + 1);
      final fromIso = _formatIsoUtc(todayStart);
      final toIso = _formatIsoUtc(nextDayStart);

      final List<DeviceLog> loaded = [];
      final Set<String> seenKeys = {};
      final Set<String> seenTokens = {};
      String? currentToken;
      String? nextToken;
      bool hasMore = false;

      for (int attempt = 0; attempt < _maxEmptyPageAutoAdvance; attempt++) {
        final page = await _deviceRepo.fetchDeviceLogsPage(
          deviceId,
          dpidFilter: _logDpidFilter,
          fromIsoUtc: fromIso,
          toIsoUtc: toIso,
          pageSize: _logPageSize,
          sort: 'desc',
          pageToken: currentToken,
        );
        if (_isDisposed || seq != _logsRequestSeq || _getDeviceId() != deviceId) {
          return;
        }

        if (currentToken != null) {
          seenTokens.add(currentToken);
        }

        loaded.addAll(_parseLogItems(page.items, todayKey: todayKey, batchKeys: seenKeys, existingLogs: loaded));

        nextToken = page.nextPageToken;
        hasMore = page.hasMore && nextToken != null && nextToken.isNotEmpty && !seenTokens.contains(nextToken);

        if (!hasMore || loaded.isNotEmpty) break;
        currentToken = nextToken;
      }

      _logsDateKey = todayKey;
      _logsWindowFromIso = fromIso;
      _logsWindowToIso = toIso;
      _nextLogPageToken = hasMore ? nextToken : null;
      _hasMoreLogs = hasMore;
      _seenPageTokens
        ..clear()
        ..addAll(seenTokens);
      _seenLogKeys
        ..clear()
        ..addAll(seenKeys);
      _logs
        ..clear()
        ..addAll(loaded);
    } catch (e) {
      debugPrint('获取猫砂盆今日日志异常: $e');
    } finally {
      if (!_isDisposed && seq == _logsRequestSeq) {
        _isLoadingLogs = false;
        _onStateChanged();
      }
    }
  }

  /// 上拉触底无感加载今日下一页日志
  Future<void> loadMoreTodayLogs() async {
    final deviceId = _getDeviceId();
    if (_isDisposed || deviceId.isEmpty || _isLoadingLogs || _isLoadingMoreLogs || !_hasMoreLogs) {
      return;
    }

    final fromIso = _logsWindowFromIso;
    final toIso = _logsWindowToIso;
    final todayKey = _logsDateKey.isNotEmpty ? _logsDateKey : _todayDateKey();
    String? currentToken = _nextLogPageToken;
    if (fromIso == null || toIso == null || currentToken == null || currentToken.isEmpty) {
      _hasMoreLogs = false;
      _onStateChanged();
      return;
    }

    final int seq = _logsRequestSeq;
    _isLoadingMoreLogs = true;
    _onStateChanged();

    try {
      final List<DeviceLog> added = [];
      final Set<String> batchKeys = {};
      final Set<String> batchTokens = {};
      String? nextToken = currentToken;
      bool hasMore = true;

      for (int attempt = 0; attempt < _maxEmptyPageAutoAdvance; attempt++) {
        if (currentToken == null ||
            currentToken.isEmpty ||
            _seenPageTokens.contains(currentToken) ||
            batchTokens.contains(currentToken)) {
          hasMore = false;
          nextToken = null;
          break;
        }

        final page = await _deviceRepo.fetchDeviceLogsPage(
          deviceId,
          dpidFilter: _logDpidFilter,
          fromIsoUtc: fromIso,
          toIsoUtc: toIso,
          pageSize: _logPageSize,
          sort: 'desc',
          pageToken: currentToken,
        );
        if (_isDisposed || seq != _logsRequestSeq || _getDeviceId() != deviceId) {
          return;
        }

        batchTokens.add(currentToken);
        added.addAll(
          _parseLogItems(
            page.items,
            todayKey: todayKey,
            batchKeys: batchKeys,
            existingKeys: _seenLogKeys,
            existingLogs: [..._logs, ...added],
          ),
        );

        nextToken = page.nextPageToken;
        hasMore =
            page.hasMore &&
            nextToken != null &&
            nextToken.isNotEmpty &&
            !_seenPageTokens.contains(nextToken) &&
            !batchTokens.contains(nextToken);

        if (!hasMore || added.isNotEmpty) break;
        currentToken = nextToken;
      }

      _seenPageTokens.addAll(batchTokens);
      _seenLogKeys.addAll(batchKeys);
      _logs.addAll(added);
      _nextLogPageToken = hasMore ? nextToken : null;
      _hasMoreLogs = hasMore;
    } catch (e) {
      debugPrint('加载更多猫砂盆今日日志异常: $e');
    } finally {
      if (!_isDisposed && seq == _logsRequestSeq) {
        _isLoadingMoreLogs = false;
        _onStateChanged();
      }
    }
  }
}
