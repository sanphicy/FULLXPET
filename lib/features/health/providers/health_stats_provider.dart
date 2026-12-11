import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/features/health/models/health_stats_dto.dart';
import 'package:fullxpet/features/health/repositories/health_repository.dart';
import 'package:fullxpet/locator.dart';

enum FeederChartMetric { amount, count }

class HealthStatsProvider extends BaseProvider {
  final HealthRepository _repo = locator<HealthRepository>();
  final DeviceProvider _deviceProvider;

  S get _s => locator<LocaleProvider>().l10n;

  String _selectedDeviceId = '';
  String _selectedProductId = '';
  HealthPeriod _period = HealthPeriod.day;
  DateTime _anchorDate = _today();
  FeederChartMetric _feederMetric = FeederChartMetric.amount;

  HealthStatsDto? _stats;
  String _loadError = '';
  int _requestSeq = 0;

  HealthStatsProvider({DeviceProvider? deviceProvider})
    : _deviceProvider = deviceProvider ?? locator<DeviceProvider>() {
    _deviceProvider.addListener(_onDeviceProviderChanged);
    _syncFromDeviceProvider(initial: true);
  }

  @override
  void dispose() {
    _deviceProvider.removeListener(_onDeviceProviderChanged);
    super.dispose();
  }

  void _onDeviceProviderChanged() {
    if (isDisposed) return;
    _syncFromDeviceProvider(initial: false);
  }

  void _syncFromDeviceProvider({required bool initial}) {
    final supported = _deviceProvider.devices
        .where((d) => ProductConstants.isLitterBox(d.productId) || ProductConstants.isFeeder(d.productId))
        .toList();
    syncDevices(supported, notify: !initial);
  }

  String get selectedDeviceId => _selectedDeviceId;
  String get selectedProductId => _selectedProductId;
  HealthPeriod get period => _period;
  DateTime get anchorDate => _anchorDate;
  FeederChartMetric get feederMetric => _feederMetric;
  HealthStatsDto? get stats => _stats;
  String get loadError => _loadError;

  bool get isFeeder => ProductConstants.isFeeder(_selectedProductId);
  bool get isLitterBox => ProductConstants.isLitterBox(_selectedProductId);

  bool get isAnchorToday {
    final now = _today();
    return _anchorDate.year == now.year && _anchorDate.month == now.month && _anchorDate.day == now.day;
  }

  /// 设备最早有统计数据的日期（来自后端 dataCoverage.dailyAvailableFrom）
  DateTime get minAvailableDate {
    final raw = _stats?.dataCoverage?.dailyAvailableFrom;
    if (raw != null && raw.isNotEmpty) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        final normalized = DateTime(parsed.year, parsed.month, parsed.day);
        final now = _today();
        return normalized.isAfter(now) ? now : normalized;
      }
    }
    return _today();
  }

  bool get canGoPrev {
    final min = minAvailableDate;
    switch (_period) {
      case HealthPeriod.day:
        return _anchorDate.isAfter(min);
      case HealthPeriod.week:
        return _weekStart(_anchorDate).isAfter(_weekStart(min));
      case HealthPeriod.month:
        return _anchorDate.year > min.year || (_anchorDate.year == min.year && _anchorDate.month > min.month);
      case HealthPeriod.year:
        return _anchorDate.year > min.year;
    }
  }

  bool get canGoNext {
    final now = _today();
    switch (_period) {
      case HealthPeriod.day:
        return _anchorDate.isBefore(now);
      case HealthPeriod.week:
        return _weekStart(_anchorDate).isBefore(_weekStart(now));
      case HealthPeriod.month:
        return _anchorDate.year < now.year || (_anchorDate.year == now.year && _anchorDate.month < now.month);
      case HealthPeriod.year:
        return _anchorDate.year < now.year;
    }
  }

  String get anchorDateStr => _formatDate(_anchorDate);

  String get dateRangeTitle {
    if (_stats != null && _stats!.periodStart.isNotEmpty) {
      if (_period == HealthPeriod.day) return _stats!.anchorDate;
      if (_period == HealthPeriod.year) return _s.yearFormat(_anchorDate.year);
      if (_period == HealthPeriod.month) return _s.yearMonthFormat(_anchorDate.month, _anchorDate.year);
      return '${_stats!.periodStart} ~ ${_stats!.periodEnd}';
    }
    switch (_period) {
      case HealthPeriod.day:
        return anchorDateStr;
      case HealthPeriod.week:
        final start = _weekStart(_anchorDate);
        final end = start.add(const Duration(days: 6));
        return '${_formatDate(start)} ~ ${_formatDate(end)}';
      case HealthPeriod.month:
        return _s.yearMonthFormat(_anchorDate.month, _anchorDate.year);
      case HealthPeriod.year:
        return _s.yearFormat(_anchorDate.year);
    }
  }

  void syncDevices(List<DeviceItemDto> devices, {bool notify = true}) {
    if (devices.isEmpty) {
      if (_selectedDeviceId.isNotEmpty || _stats != null || _loadError.isNotEmpty) {
        _requestSeq++;
        _selectedDeviceId = '';
        _selectedProductId = '';
        _stats = null;
        _loadError = '';
        if (notify) notifyListeners();
      }
      return;
    }

    final existing = devices.where((d) => d.deviceId == _selectedDeviceId).firstOrNull;
    if (existing != null) {
      if (_stats == null && !isLoading && _loadError.isEmpty) {
        fetchStats();
      } else if (notify) {
        notifyListeners();
      }
      return;
    }

    final first = devices.first;
    _selectedDeviceId = first.deviceId;
    _selectedProductId = first.productId;
    _stats = null;
    _loadError = '';
    fetchStats();
  }

  void selectDevice(DeviceItemDto device) {
    if (_selectedDeviceId == device.deviceId) return;
    _selectedDeviceId = device.deviceId;
    _selectedProductId = device.productId;
    _anchorDate = _today();
    _stats = null;
    fetchStats();
  }

  void selectPeriod(HealthPeriod newPeriod) {
    if (_period == newPeriod) return;
    _period = newPeriod;
    _anchorDate = _today();
    _stats = null;
    fetchStats();
  }

  void selectDate(DateTime date) {
    final now = _today();
    final min = minAvailableDate;
    final normalized = DateTime(date.year, date.month, date.day);

    DateTime target = normalized;
    if (target.isAfter(now)) target = now;
    if (target.isBefore(min)) target = min;

    final bool isSameBucket = switch (_period) {
      HealthPeriod.day =>
        target.year == _anchorDate.year && target.month == _anchorDate.month && target.day == _anchorDate.day,
      HealthPeriod.week => _weekStart(target) == _weekStart(_anchorDate),
      HealthPeriod.month => target.year == _anchorDate.year && target.month == _anchorDate.month,
      HealthPeriod.year => target.year == _anchorDate.year,
    };
    if (isSameBucket) return;

    _anchorDate = target;
    _stats = null;
    fetchStats();
  }

  void shiftDate(int delta) {
    if (delta > 0 && !canGoNext) return;
    if (delta < 0 && !canGoPrev) return;
    final now = _today();
    final min = minAvailableDate;
    DateTime next;
    switch (_period) {
      case HealthPeriod.day:
        next = _anchorDate.add(Duration(days: delta));
      case HealthPeriod.week:
        next = _anchorDate.add(Duration(days: delta * 7));
      case HealthPeriod.month:
        final targetMonth = _anchorDate.month + delta;
        final lastDayOfMonth = DateTime(_anchorDate.year, targetMonth + 1, 0).day;
        final safeDay = _anchorDate.day > lastDayOfMonth ? lastDayOfMonth : _anchorDate.day;
        next = DateTime(_anchorDate.year, targetMonth, safeDay);
      case HealthPeriod.year:
        final targetYear = _anchorDate.year + delta;
        final lastDay = DateTime(targetYear, _anchorDate.month + 1, 0).day;
        final safeDay = _anchorDate.day > lastDay ? lastDay : _anchorDate.day;
        next = DateTime(targetYear, _anchorDate.month, safeDay);
    }

    if (next.isAfter(now)) {
      _anchorDate = now;
    } else if (next.isBefore(min)) {
      _anchorDate = min;
    } else {
      _anchorDate = next;
    }
    fetchStats();
  }

  void setFeederMetric(FeederChartMetric metric) {
    if (_feederMetric == metric) return;
    _feederMetric = metric;
    notifyListeners();
  }

  Future<void> fetchStats() async {
    if (_selectedDeviceId.isEmpty) return;

    final seq = ++_requestSeq;
    _loadError = '';
    setLoading(true);
    clearError();

    try {
      final res = await _repo.getDeviceHealthStats(
        deviceId: _selectedDeviceId,
        period: _period,
        anchorDate: anchorDateStr,
        includeHourly: _period == HealthPeriod.day && isAnchorToday,
      );
      if (isDisposed || seq != _requestSeq) return;
      _stats = res;
    } catch (e) {
      if (isDisposed || seq != _requestSeq) return;
      _loadError = ApiException.from(e).message;
    } finally {
      if (!isDisposed && seq == _requestSeq) {
        setLoading(false);
        notifyListeners();
      }
    }
  }

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static DateTime _weekStart(DateTime dt) {
    final offset = dt.weekday % 7;
    return DateTime(dt.year, dt.month, dt.day - offset);
  }

  static String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
