import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/models/mqtt_attr_report_dto.dart';
import 'package:fullxpet/features/device/products/feeder/models/feeder_event_dto.dart';
import 'package:fullxpet/features/device/products/feeder/models/feeder_thing_model.dart';
import 'package:fullxpet/features/device/products/feeder/repositories/feeder_event_repository.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';

/// 喂食器「设备事件」控制器
/// 职责：按日查询历史事件、page/hasMore 分页加载、clipId 去重、识别筛选、
///       识别模式下 MQTT DP 联动延迟静默刷新（5s + 未命中 10s 补刷），以及过期 URL 续期。
class FeederEventController {
  static const int _pageSize = 20;
  static const int _maxEmptyPageAutoAdvance = 3;
  static const Duration _firstAutoRefreshDelay = Duration(seconds: 5);
  static const Duration _fallbackAutoRefreshDelay = Duration(seconds: 10);

  final DeviceRepository _deviceRepo;
  final FeederEventRepository _eventRepo = locator<FeederEventRepository>();
  final String Function() _getDeviceId;
  final FeederMode Function() _getCurrentMode;
  final VoidCallback _onStateChanged;

  DateTime _selectedDate = _today();
  FeederEventFilter _filter = FeederEventFilter.all;

  final List<FeederEventDto> _items = [];
  final Set<String> _seenClipIds = {};

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _nextPage = 0;
  String _errorMsg = '';
  DateTime? _lastFetchedAt;

  int _requestSeq = 0;
  bool _isDisposed = false;

  Timer? _autoRefreshTimer;
  String? _baselineTopClipId;
  bool _hasScheduledFallback = false;
  StreamSubscription<MqttAttrReportDto>? _mqttReportSub;

  FeederEventController({
    required DeviceRepository deviceRepo,
    required String Function() getDeviceId,
    required FeederMode Function() getCurrentMode,
    required VoidCallback onStateChanged,
  }) : _deviceRepo = deviceRepo,
       _getDeviceId = getDeviceId,
       _getCurrentMode = getCurrentMode,
       _onStateChanged = onStateChanged {
    _mqttReportSub = _deviceRepo.onMqttAttrReport.listen(_handleMqttAttrReport);
  }

  // ================= 只读状态 =================

  DateTime get selectedDate => _selectedDate;
  FeederEventFilter get filter => _filter;
  List<FeederEventDto> get allItems => List.unmodifiable(_items);

  List<FeederEventDto> get filteredItems {
    if (_filter == FeederEventFilter.recognized) {
      return _items.where((e) => e.isRecognized).toList(growable: false);
    }
    return List.unmodifiable(_items);
  }

  int get recognizedCount => _items.where((e) => e.isRecognized).length;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String get errorMsg => _errorMsg;

  bool get isSelectedDateToday => _isSameDay(_selectedDate, _today());
  bool get canGoNextDate => _selectedDate.isBefore(_today());

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isTruthy(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final str = value?.toString().trim().toLowerCase() ?? '';
    return str == 'true' || str == '1';
  }

  /// 构造当日 UTC ISO 时间窗口（本地 00:00:00 ~ 23:59:59，整秒格式对齐接口规范）
  ({String fromIso, String toIso}) _buildDayRangeUtc(DateTime date) {
    final startLocal = DateTime(date.year, date.month, date.day);
    final endLocal = DateTime(date.year, date.month, date.day, 23, 59, 59);
    final fromIso = '${startLocal.toUtc().toIso8601String().split('.').first}Z';
    final toIso = '${endLocal.toUtc().toIso8601String().split('.').first}Z';
    return (fromIso: fromIso, toIso: toIso);
  }

  void _cancelAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
    _baselineTopClipId = null;
    _hasScheduledFallback = false;
  }

  /// 切换设备或重新初始化时重置全部事件状态
  void reset() {
    _requestSeq++;
    _cancelAutoRefresh();
    _selectedDate = _today();
    _filter = FeederEventFilter.all;
    _items.clear();
    _seenClipIds.clear();
    _isLoading = false;
    _isLoadingMore = false;
    _hasMore = false;
    _nextPage = 0;
    _errorMsg = '';
    _lastFetchedAt = null;
  }

  void dispose() {
    _isDisposed = true;
    _requestSeq++;
    _cancelAutoRefresh();
    _mqttReportSub?.cancel();
    _mqttReportSub = null;
  }

  // ================= 筛选与日期切换 =================

  void setFilter(FeederEventFilter next) {
    if (_filter == next) return;
    _filter = next;
    _onStateChanged();

    // 切到「已识别」时，若当前已加载页暂无已识别事件且后端还有更多页，自动续拉一次提升命中率
    if (next == FeederEventFilter.recognized && filteredItems.isEmpty && _hasMore && !_isLoading && !_isLoadingMore) {
      unawaited(loadMoreEvents());
    }
  }

  Future<void> selectDate(DateTime date) async {
    final today = _today();
    final normalized = DateTime(date.year, date.month, date.day);
    final target = normalized.isAfter(today) ? today : normalized;
    if (_isSameDay(target, _selectedDate)) return;

    _selectedDate = target;
    _cancelAutoRefresh();
    _items.clear();
    _seenClipIds.clear();
    _nextPage = 0;
    _hasMore = false;
    _errorMsg = '';
    await fetchEvents(silent: false);
  }

  Future<void> shiftDate(int deltaDays) async {
    if (deltaDays > 0 && !canGoNextDate) return;
    await selectDate(_selectedDate.add(Duration(days: deltaDays)));
  }

  /// 从全部事件页返回主控页时，自动恢复至「今天 + 全部」视图，避免主控页预览串日期
  Future<void> resetToTodayView() async {
    final bool filterChanged = _filter != FeederEventFilter.all;
    if (filterChanged) {
      _filter = FeederEventFilter.all;
    }
    if (!isSelectedDateToday) {
      await selectDate(_today());
      return;
    }
    if (filterChanged) {
      _onStateChanged();
    }
  }

  // ================= 列表拉取与分页 =================

  /// 拉取当前选中日期第 0 页；返回 silent 模式下头部是否出现新 clipId
  Future<bool> fetchEvents({bool silent = false}) async {
    final deviceId = _getDeviceId();
    if (_isDisposed || deviceId.isEmpty) return false;

    final int seq = ++_requestSeq;
    final String prevTopId = _items.isNotEmpty ? _items.first.clipId : '';

    if (!silent) {
      _isLoading = true;
      _errorMsg = '';
      _onStateChanged();
    }
    _isLoadingMore = false;

    try {
      final range = _buildDayRangeUtc(_selectedDate);
      final List<FeederEventDto> collected = [];
      final Set<String> seenIds = {};
      int pageIndex = 0;
      bool hasMore = false;

      for (int attempt = 0; attempt < _maxEmptyPageAutoAdvance; attempt++) {
        final page = await _eventRepo.fetchEventClips(
          deviceId: deviceId,
          fromIsoUtc: range.fromIso,
          toIsoUtc: range.toIso,
          page: pageIndex,
          pageSize: _pageSize,
        );
        if (_isDisposed || seq != _requestSeq || _getDeviceId() != deviceId) {
          return false;
        }

        for (final item in page.items) {
          // 列表接口按家庭维度返回，此处按当前喂食器 deviceId 精准过滤并去重
          if (item.deviceId.isNotEmpty && item.deviceId != deviceId) continue;
          if (item.clipId.isEmpty || !seenIds.add(item.clipId)) continue;
          collected.add(item);
        }

        pageIndex = (page.page >= pageIndex ? page.page : pageIndex) + 1;
        hasMore = page.hasMore;
        if (!hasMore || collected.isNotEmpty) break;
      }

      _items
        ..clear()
        ..addAll(collected);
      _seenClipIds
        ..clear()
        ..addAll(seenIds);
      _nextPage = pageIndex;
      _hasMore = hasMore;
      _errorMsg = '';
      _lastFetchedAt = DateTime.now();

      final String newTopId = _items.isNotEmpty ? _items.first.clipId : '';
      return newTopId.isNotEmpty && newTopId != prevTopId;
    } catch (e) {
      if (_isDisposed || seq != _requestSeq) return false;
      if (!silent) {
        _errorMsg = ApiException.from(e).message;
      }
      debugPrint('拉取喂食器设备事件失败: $e');
      return false;
    } finally {
      if (!_isDisposed && seq == _requestSeq) {
        _isLoading = false;
        _onStateChanged();
      }
    }
  }

  /// 触底加载下一页设备事件
  Future<void> loadMoreEvents() async {
    final deviceId = _getDeviceId();
    if (_isDisposed || deviceId.isEmpty || _isLoading || _isLoadingMore || !_hasMore) {
      return;
    }

    final int seq = _requestSeq;
    _isLoadingMore = true;
    _onStateChanged();

    try {
      final range = _buildDayRangeUtc(_selectedDate);
      final List<FeederEventDto> added = [];
      int pageIndex = _nextPage;
      bool hasMore = _hasMore;

      for (int attempt = 0; attempt < _maxEmptyPageAutoAdvance; attempt++) {
        final page = await _eventRepo.fetchEventClips(
          deviceId: deviceId,
          fromIsoUtc: range.fromIso,
          toIsoUtc: range.toIso,
          page: pageIndex,
          pageSize: _pageSize,
        );
        if (_isDisposed || seq != _requestSeq || _getDeviceId() != deviceId) return;

        for (final item in page.items) {
          if (item.deviceId.isNotEmpty && item.deviceId != deviceId) continue;
          if (item.clipId.isEmpty || !_seenClipIds.add(item.clipId)) continue;
          added.add(item);
        }

        pageIndex = (page.page >= pageIndex ? page.page : pageIndex) + 1;
        hasMore = page.hasMore;
        if (!hasMore || added.isNotEmpty) break;
      }

      _items.addAll(added);
      _nextPage = pageIndex;
      _hasMore = hasMore;
    } catch (e) {
      debugPrint('加载更多喂食器设备事件失败: $e');
    } finally {
      if (!_isDisposed && seq == _requestSeq) {
        _isLoadingMore = false;
        _onStateChanged();
      }
    }
  }

  /// 回前台 / 从子页返回时，仅在「今天」视图且距离上次拉取超过 [minInterval] 时静默刷新
  Future<void> refreshIfStale({Duration minInterval = const Duration(seconds: 15)}) async {
    if (_isDisposed || !isSelectedDateToday || _isLoading || _isLoadingMore) return;
    if (_lastFetchedAt != null && DateTime.now().difference(_lastFetchedAt!) < minInterval) {
      return;
    }
    await fetchEvents(silent: true);
  }

  /// 校验事件 URL 是否过期；视频走详情接口续期，多图事件若详情未返回 imageUrls 则回退刷新列表
  Future<FeederEventDto> resolveFreshEvent(FeederEventDto event, {bool forceRefresh = false}) async {
    final bool needsRefresh =
        forceRefresh ||
        event.isUrlExpired ||
        (event.isVideo && (event.playUrl == null || event.playUrl!.isEmpty)) ||
        (event.isImage && event.previewImageUrls.isEmpty);

    if (!needsRefresh || event.clipId.isEmpty) {
      return event;
    }

    FeederEventDto resolved = event;
    try {
      final detail = await _eventRepo.fetchEventClipDetail(event.clipId);
      if (_isDisposed) return event;
      resolved = event.mergeDetail(detail);

      // 若为多图抓拍且详情接口未携带 imageUrls，则尝试静默刷新当前日列表获取最新签名
      if (event.isImage && event.imageUrls.length > 1 && detail.imageUrls.isEmpty) {
        await fetchEvents(silent: true);
        if (!_isDisposed) {
          for (final item in _items) {
            if (item.clipId == event.clipId) {
              return item;
            }
          }
        }
      }

      final idx = _items.indexWhere((e) => e.clipId == event.clipId);
      if (idx != -1) {
        _items[idx] = resolved;
        _onStateChanged();
      }
      return resolved;
    } catch (e) {
      debugPrint('刷新设备事件详情 URL 失败 [${event.clipId}]: $e');
      return resolved;
    }
  }

  // ================= 识别模式下 MQTT 联动静默刷新 =================

  void _handleMqttAttrReport(MqttAttrReportDto report) {
    final deviceId = _getDeviceId();
    if (_isDisposed || deviceId.isEmpty || report.deviceId != deviceId) return;
    if (!isSelectedDateToday || _getCurrentMode() != FeederMode.faceAi) return;

    final changes = report.effectiveChanges;
    if (changes.isEmpty) return;

    final bool hasAiResult = changes.containsKey(FeederThingModel.aiResultInform.dpid);
    final bool hasFeedCount = changes.containsKey(FeederThingModel.excretionTimesDay.dpid);
    final bool hasDoorOpen =
        changes.containsKey(FeederThingModel.gapingState.dpid) && _isTruthy(changes[FeederThingModel.gapingState.dpid]);

    if (!hasAiResult && !hasFeedCount && !hasDoorOpen) return;

    // 防抖合并：5 秒后首刷（兼容图片抓拍落库），未见新 clipId 再 10 秒补刷一次
    _baselineTopClipId = _items.isNotEmpty ? _items.first.clipId : '';
    _hasScheduledFallback = false;
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer(_firstAutoRefreshDelay, _runAutoRefreshTick);
  }

  Future<void> _runAutoRefreshTick() async {
    if (_isDisposed || !isSelectedDateToday || _getCurrentMode() != FeederMode.faceAi) {
      _cancelAutoRefresh();
      return;
    }

    // 若用户正在手动加载或翻页，顺延至兜底窗口避免覆盖列表状态
    if (_isLoading || _isLoadingMore) {
      if (!_hasScheduledFallback) {
        _hasScheduledFallback = true;
        _autoRefreshTimer?.cancel();
        _autoRefreshTimer = Timer(_fallbackAutoRefreshDelay, _runAutoRefreshTick);
      } else {
        _cancelAutoRefresh();
      }
      return;
    }

    final bool gotNewClip = await fetchEvents(silent: true);
    if (_isDisposed || !isSelectedDateToday) return;

    final currentTop = _items.isNotEmpty ? _items.first.clipId : '';
    final bool isStillOld = !gotNewClip && currentTop == (_baselineTopClipId ?? '');

    if (isStillOld && !_hasScheduledFallback) {
      _hasScheduledFallback = true;
      _autoRefreshTimer?.cancel();
      _autoRefreshTimer = Timer(_fallbackAutoRefreshDelay, _runAutoRefreshTick);
    } else {
      _cancelAutoRefresh();
    }
  }
}
