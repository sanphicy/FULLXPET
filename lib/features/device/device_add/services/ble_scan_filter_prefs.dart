import 'package:shared_preferences/shared_preferences.dart';
import '../models/discovered_device.dart';

/// 蓝牙扫描与配网偏好设置管理（本地持久化 + 设备过滤匹配规则）
class BleScanFilterPrefs {
  static const String _kFilterUnknownKey = 'pref_filter_unknown';
  static const String _kFilterNameKey = 'pref_filter_name';
  static const String _kAutoFetchWifiKey = 'pref_auto_fetch_wifi';
  static const String _kDefaultFilterName = 'pet, junvine';

  bool _hasLoaded = false;
  bool _filterUnknown = true;
  String _filterName = _kDefaultFilterName;
  bool _autoFetchWifi = true;

  bool get filterUnknown => _filterUnknown;
  String get filterName => _filterName;
  bool get autoFetchWifi => _autoFetchWifi;

  /// 懒加载本地持久化设置（单会话内仅读取一次）
  Future<void> load() async {
    if (_hasLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    _filterUnknown = prefs.getBool(_kFilterUnknownKey) ?? true;
    _filterName = prefs.getString(_kFilterNameKey) ?? _kDefaultFilterName;
    _autoFetchWifi = prefs.getBool(_kAutoFetchWifiKey) ?? true;
    _hasLoaded = true;
  }

  /// 更新内存状态并落盘保存
  Future<void> save({required bool filterUnknown, required String filterName, required bool autoFetchWifi}) async {
    _filterUnknown = filterUnknown;
    _filterName = filterName;
    _autoFetchWifi = autoFetchWifi;
    _hasLoaded = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kFilterUnknownKey, filterUnknown);
    await prefs.setString(_kFilterNameKey, filterName);
    await prefs.setBool(_kAutoFetchWifiKey, autoFetchWifi);
  }

  /// 判断扫描到的蓝牙设备是否命中当前过滤条件
  bool matches(DiscoveredDevice device) {
    if (_filterUnknown && (device.name == 'Unknown Device' || device.name.isEmpty)) {
      return false;
    }
    if (_filterName.isNotEmpty) {
      final filterKeywords = _filterName
          .replaceAll('，', ',')
          .split(',')
          .map((e) => e.trim().toUpperCase())
          .where((e) => e.isNotEmpty)
          .toList();

      if (filterKeywords.isNotEmpty) {
        final deviceNameUpper = device.name.toUpperCase();
        final bool isMatchAny = filterKeywords.any((kw) => deviceNameUpper.contains(kw));
        if (!isMatchAny) return false;
      }
    }
    return true;
  }
}
