import 'dart:convert';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fullxpet/common/config/app_config.dart';
import 'package:fullxpet/common/models/country_dto.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/core/network/api_endpoints.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/locator.dart';

// 区域/国家服务 - 多国家、多数据中心切换
class RegionService {
  static const String _keyCountryList = 'cache_country_list';
  static const String _keySelectedCountryCode = 'pref_selected_country_code';
  static const String _keyCurrentBaseUrl = 'pref_current_api_base_url';

  final ApiClient _apiClient = locator<ApiClient>();
  final Dio _dio = locator<ApiClient>().dio;
  final AppConfig _appConfig = locator<AppConfig>();

  List<CountryDto> _countries = [];
  String _loadedLocale = '';
  CountryDto? _currentCountry;
  String _currentApiBaseUrl = '';

  final Map<String, String> _dcUrlCache = {};

  String get _currentLocaleParam => locator<LocaleProvider>().apiLocale == 'zh' ? 'zh-CN' : 'en-US';

  /// 当前语种已加载则返回列表；切换语言后返回空以触发选择器自动刷新语种
  List<CountryDto> get countries => _loadedLocale == _currentLocaleParam ? _countries : const [];
  CountryDto? get currentCountry => _currentCountry;
  String get currentApiBaseUrl => _currentApiBaseUrl;

  // 默认兜底国家（防止极端断网情况列表完全为空）
  static List<CountryDto> _buildFallbackCountries({required bool isZh}) => [
    CountryDto(
      name: isZh ? '中国' : 'China',
      countryCode: 'CN',
      phoneCountryCode: '+86',
      defaultDataRegion: 'CN',
      defaultDataCenter: 'CN',
    ),
    CountryDto(
      name: isZh ? '美国' : 'United States',
      countryCode: 'US',
      phoneCountryCode: '+1',
      defaultDataRegion: 'US',
      defaultDataCenter: 'US',
    ),
    CountryDto(
      name: isZh ? '中国香港' : 'Hong Kong, China',
      countryCode: 'HK',
      phoneCountryCode: '+852',
      defaultDataRegion: 'CN',
      defaultDataCenter: 'CN',
    ),
  ];

  Future<void> initBootstrap({required bool isLoggedIn}) async {
    final prefs = await SharedPreferences.getInstance();

    if (isLoggedIn) {
      final savedBaseUrl = prefs.getString(_keyCurrentBaseUrl);
      if (savedBaseUrl != null && savedBaseUrl.isNotEmpty) {
        _currentApiBaseUrl = savedBaseUrl;
        _apiClient.updateBaseUrl(_currentApiBaseUrl);
        // 后台静默预热国家列表并恢复当前国家/区号，不阻塞进入主页
        _restoreCurrentCountry(prefs);
        return;
      }
    }

    await _restoreCurrentCountry(prefs);

    final countryCode = _currentCountry?.countryCode ?? 'CN';
    await switchCountryByCode(countryCode);
  }

  /// 恢复当前国家/区号（优先取本地缓存列表，命中 savedCode 则选中，否则按系统地区匹配）
  Future<void> _restoreCurrentCountry(SharedPreferences prefs) async {
    await loadCountryList();

    final savedCode = prefs.getString(_keySelectedCountryCode);
    if (savedCode != null && _countries.any((c) => c.countryCode == savedCode)) {
      _currentCountry = _countries.firstWhere((c) => c.countryCode == savedCode);
    } else {
      _currentCountry = _matchDefaultCountryBySystem();
    }
  }

  void _syncCurrentCountryLabel() {
    if (_currentCountry == null || _countries.isEmpty) return;
    final code = _currentCountry!.countryCode;
    final matched = _countries.where((c) => c.countryCode == code).firstOrNull;
    if (matched != null) {
      _currentCountry = matched;
    }
  }

  // 加载国家列表（按当前界面语言隔离内存与本地缓存）
  Future<List<CountryDto>> loadCountryList() async {
    final localeParam = _currentLocaleParam;
    final cacheKey = '${_keyCountryList}_$localeParam';

    // 如果当前语言的列表已在内存中，直接返回
    if (_loadedLocale == localeParam && _countries.isNotEmpty) {
      return _countries;
    }

    // 读当前语种的本地落盘缓存
    final prefs = await SharedPreferences.getInstance();
    final cachedStr = prefs.getString(cacheKey);

    if (cachedStr != null && cachedStr.isNotEmpty) {
      try {
        final decoded = jsonDecode(cachedStr);
        if (decoded is List) {
          final parsed = decoded
              .whereType<Map>()
              .map((e) => CountryDto.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          if (parsed.isNotEmpty) {
            _countries = parsed;
            _loadedLocale = localeParam;
            _syncCurrentCountryLabel();
            return _countries;
          }
        }
      } catch (_) {}
    }

    // 网络拉取
    List<CountryDto> fetched = [];
    try {
      final res = await _dio.get(
        '${_appConfig.baseUrl}${ApiEndpoints.countries}',
        queryParameters: {'locale': localeParam, 'clientAppId': 'fullxpet'},
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        final rawItems = data['items'];
        if (rawItems is List) {
          final validMaps = rawItems.whereType<Map>().toList();
          fetched = validMaps.map((e) => CountryDto.fromJson(Map<String, dynamic>.from(e))).toList();
          if (fetched.isNotEmpty) {
            await prefs.setString(cacheKey, jsonEncode(validMaps));
          }
        }
      }
    } catch (e) {
      debugPrint("Fetch Country List Error: $e");
    }

    if (fetched.isNotEmpty) {
      _countries = fetched;
      _loadedLocale = localeParam;
      _syncCurrentCountryLabel();
      return _countries;
    }

    // 网络失败时兜底，确保绝对不为空（不标记 _loadedLocale，方便网络恢复后重试）
    _countries = _buildFallbackCountries(isZh: localeParam == 'zh-CN');
    _syncCurrentCountryLabel();
    return _countries;
  }

  Future<bool> switchCountry(CountryDto country) async {
    final previousCountry = _currentCountry;
    _currentCountry = country;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySelectedCountryCode, country.countryCode);

    final success = await switchCountryByCode(country.countryCode);
    if (!success) {
      _currentCountry = previousCountry;
      return false;
    }
    return true;
  }

  // 根据国家代码切换对应的服务器机房地址并保存到本地
  Future<bool> switchCountryByCode(String countryCode) async {
    final prefs = await SharedPreferences.getInstance();

    if (_dcUrlCache.containsKey(countryCode)) {
      _currentApiBaseUrl = _dcUrlCache[countryCode]!;
      _apiClient.updateBaseUrl(_currentApiBaseUrl);
      await prefs.setString(_keyCurrentBaseUrl, _currentApiBaseUrl);
      return true;
    }

    try {
      final payload = {"countryCode": countryCode, "clientAppId": "fullxpet"};
      final res = await _dio.get('${_appConfig.baseUrl}${ApiEndpoints.mqttUri}', queryParameters: payload);

      final data = res.data;
      if (data is Map<String, dynamic> && data['apiBaseUrl'] != null) {
        String apiBaseUrl = data['apiBaseUrl'].toString();
        if (apiBaseUrl.endsWith('/app')) {
          apiBaseUrl = apiBaseUrl.substring(0, apiBaseUrl.length - 4);
        }
        _currentApiBaseUrl = apiBaseUrl;
        _dcUrlCache[countryCode] = _currentApiBaseUrl;
        _apiClient.updateBaseUrl(_currentApiBaseUrl);
        await prefs.setString(_keyCurrentBaseUrl, _currentApiBaseUrl);
        return true;
      }
    } catch (e) {
      debugPrint("Switch Country / DC Error: $e");
    }
    return false;
  }

  // 根据当前地区自动匹配国家
  CountryDto _matchDefaultCountryBySystem() {
    final systemLocale = ui.PlatformDispatcher.instance.locale;
    final sysCountryCode = systemLocale.countryCode?.toUpperCase() ?? 'CN';
    final fallback = _buildFallbackCountries(isZh: _currentLocaleParam == 'zh-CN');

    return _countries.firstWhere(
      (c) => c.countryCode.toUpperCase() == sysCountryCode,
      orElse: () => _countries.isNotEmpty
          ? _countries.firstWhere((c) => c.countryCode == 'CN', orElse: () => _countries.first)
          : fallback.first,
    );
  }
}
