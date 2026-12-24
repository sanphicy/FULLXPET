import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/utils/device_batch_helper.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/features/device/models/product_dto.dart';
import 'package:fullxpet/features/device/products/feeder/models/feeder_thing_model.dart';
import 'package:fullxpet/features/device/products/litter_box/models/device_thing_model.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';

/// 通用筛选胶囊模型（一级大类与二级子型号）
class DeviceFilterTab {
  final String key;
  final String label;
  final int count;

  const DeviceFilterTab({required this.key, required this.label, required this.count});
}

/// 卡片底部动态数据微摘要徽章
class DeviceCardBadge {
  final IconData icon;
  final String text;
  final bool isHighlight;

  const DeviceCardBadge({required this.icon, required this.text, this.isHighlight = false});
}

typedef FilterTabList = List<DeviceFilterTab>;
typedef CardBadgeList = List<DeviceCardBadge>;
typedef StringList = List<String>;
typedef StringSet = Set<String>;

class DeviceProvider extends BaseProvider {
  final DeviceRepository _deviceRepo = locator<DeviceRepository>();

  String _selectedCategoryKey = 'ALL';
  String _selectedProductId = 'ALL';
  bool _isGridView = false;
  StreamSubscription<String>? _repoSub;
  static const int _maxPrefetchConcurrency = 3;
  int _prefetchEpoch = 0;

  String get selectedCategoryKey => _selectedCategoryKey;
  String get selectedProductId => _selectedProductId;
  bool get isGridView => _isGridView;

  DeviceProvider() {
    _repoSub = _deviceRepo.onDeviceUpdated.listen((updatedId) {
      if (updatedId == 'ALL' || devices.any((d) => d.deviceId == updatedId)) {
        notifyListeners();
      }
    });
  }

  S get _s => locator<LocaleProvider>().l10n;

  @override
  void dispose() {
    _prefetchEpoch++;
    _repoSub?.cancel();
    super.dispose();
  }

  /// 获取当前全部设备列表（在线优先，其次按 sortOrder）
  DeviceItemDtoList get devices {
    final list = List.of(_deviceRepo.cachedDeviceList);
    list.sort((a, b) {
      final onlineCmp = (b.online ? 1 : 0).compareTo(a.online ? 1 : 0);
      if (onlineCmp != 0) return onlineCmp;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return list;
  }

  int get onlineCount => devices.where((d) => d.online).length;
  int get offlineCount => devices.length - onlineCount;

  String resolveCategoryCode(DeviceItemDto item) {
    final prod = _deviceRepo.getProduct(item.productId);
    if (prod != null && prod.categoryCode.trim().isNotEmpty) {
      return prod.categoryCode.trim().toLowerCase();
    }
    if (item.category.trim().isNotEmpty) {
      return item.category.trim().toLowerCase();
    }
    if (item.miniAppId.trim().isNotEmpty) {
      return item.miniAppId.trim().toLowerCase();
    }
    return 'other';
  }

  FilterTabList get categoryTabs {
    final all = devices;
    if (all.isEmpty) return const [];

    final Map<String, int> countMap = {};
    final Map<String, StringList> namesInGroup = {};

    for (final dev in all) {
      final String catCode = resolveCategoryCode(dev);
      countMap[catCode] = (countMap[catCode] ?? 0) + 1;

      final prod = _deviceRepo.getProduct(dev.productId);
      final String prodName = (prod != null && prod.name.trim().isNotEmpty) ? prod.name.trim() : dev.nickname.trim();

      final StringList list = namesInGroup.putIfAbsent(catCode, () => <String>[]);
      if (prodName.isNotEmpty && !list.contains(prodName)) {
        list.add(prodName);
      }
    }

    for (final prod in _deviceRepo.cachedProducts) {
      final code = prod.categoryCode.trim().toLowerCase();
      if (namesInGroup.containsKey(code) && prod.name.trim().isNotEmpty) {
        final StringList list = namesInGroup[code]!;
        if (!list.contains(prod.name.trim())) {
          list.add(prod.name.trim());
        }
      }
    }

    final FilterTabList tabs = [DeviceFilterTab(key: 'ALL', label: _s.categoryAll, count: all.length)];

    countMap.forEach((catCode, count) {
      final StringList candidateNames = namesInGroup[catCode] ?? const [];
      final String label = _computeCategoryLabel(candidateNames, catCode);
      tabs.add(DeviceFilterTab(key: catCode, label: label, count: count));
    });

    return tabs;
  }

  FilterTabList get subProductTabs {
    if (_selectedCategoryKey == 'ALL') return const [];

    final categoryDevices = devices.where((d) => resolveCategoryCode(d) == _selectedCategoryKey).toList();
    if (categoryDevices.length <= 1) return const [];

    final Map<String, int> countByPid = {};
    final Map<String, String> labelByPid = {};

    for (final dev in categoryDevices) {
      final pid = dev.productId.trim();
      if (pid.isEmpty) continue;
      countByPid[pid] = (countByPid[pid] ?? 0) + 1;

      final prod = _deviceRepo.getProduct(pid);
      labelByPid.putIfAbsent(
        pid,
        () => (prod != null && prod.name.trim().isNotEmpty)
            ? prod.name.trim()
            : (prod != null && prod.modelCode.isNotEmpty ? prod.modelCode : dev.nickname),
      );
    }

    if (countByPid.length < 2) return const [];

    final FilterTabList subTabs = [DeviceFilterTab(key: 'ALL', label: _s.subProductAll, count: categoryDevices.length)];

    countByPid.forEach((pid, count) {
      subTabs.add(DeviceFilterTab(key: pid, label: labelByPid[pid] ?? pid, count: count));
    });

    return subTabs;
  }

  DeviceItemDtoList get filteredDevices {
    final all = devices;
    if (_selectedCategoryKey == 'ALL') return all;

    return all.where((dev) {
      final matchCat = resolveCategoryCode(dev) == _selectedCategoryKey;
      if (!matchCat) return false;
      if (_selectedProductId == 'ALL') return true;
      return dev.productId.trim() == _selectedProductId;
    }).toList();
  }

  void selectCategory(String categoryKey) {
    if (_selectedCategoryKey == categoryKey && _selectedProductId == 'ALL') {
      return;
    }
    _selectedCategoryKey = categoryKey;
    _selectedProductId = 'ALL';
    notifyListeners();
  }

  void selectSubProduct(String productIdKey) {
    if (_selectedProductId == productIdKey) return;
    _selectedProductId = productIdKey;
    notifyListeners();
  }

  void toggleLayoutMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  String _computeCategoryLabel(StringList names, String fallbackCode) {
    if (names.isEmpty) return fallbackCode;
    if (names.length == 1) return names.first;

    String common = names.first;
    for (int i = 1; i < names.length; i++) {
      common = _longestCommonSubstring(common, names[i]).trim();
      if (common.isEmpty) break;
    }

    if (common.length >= 2) {
      return common;
    }
    return names.first;
  }

  String _longestCommonSubstring(String s1, String s2) {
    int maxLen = 0;
    int endIndex = 0;
    final List<List<int>> dp = List.generate(s1.length + 1, (_) => List<int>.filled(s2.length + 1, 0));

    for (int i = 1; i <= s1.length; i++) {
      for (int j = 1; j <= s2.length; j++) {
        if (s1[i - 1] == s2[j - 1]) {
          final int prev = dp[i - 1][j - 1];
          final int cur = prev + 1;
          dp[i][j] = cur;
          if (cur > maxLen) {
            maxLen = cur;
            endIndex = i;
          }
        }
      }
    }
    return s1.substring(endIndex - maxLen, endIndex);
  }

  bool _isTruthy(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final str = value?.toString().trim().toLowerCase() ?? '';
    return str == 'true' || str == '1';
  }

  CardBadgeList resolveDeviceBadges(DeviceItemDto item) {
    if (!item.online) return const [];
    final DpidValueMap dpidMap = _deviceRepo.getDeviceDpidMap(item.deviceId);
    final TodayToiletStats? toiletStats = ProductConstants.isLitterBox(item.productId)
        ? _deviceRepo.getTodayToiletStats(item.deviceId)
        : null;
    if (dpidMap.isEmpty && toiletStats == null) return const [];

    final CardBadgeList badges = [];
    final ProductCapability capability = ProductConstants.resolveCapability(item.productId);
    if (capability.category == DeviceCategory.feeder) {
      final rawTimes = dpidMap[FeederThingModel.excretionTimesDay.dpid];
      if (rawTimes != null) {
        final int times = int.tryParse(rawTimes.toString()) ?? 0;
        badges.add(DeviceCardBadge(icon: Icons.restaurant_rounded, text: _s.todayFeedTimes(times), isHighlight: true));
      }

      String modeText = '';
      if (_isTruthy(dpidMap[FeederThingModel.autoMode.dpid])) {
        modeText = _s.feederModeFaceAi;
      } else if (_isTruthy(dpidMap[FeederThingModel.semiautomode.dpid])) {
        modeText = _s.feederModeInfrared;
      } else if (_isTruthy(dpidMap[FeederThingModel.gapingMode.dpid])) {
        final isTimer = _isTruthy(dpidMap[FeederThingModel.delayMode.dpid]);
        modeText = isTimer ? _s.feederModeTimerOpen : _s.feederModeOpen;
      }
      if (modeText.isNotEmpty) {
        badges.add(DeviceCardBadge(icon: Icons.tune_rounded, text: modeText));
      }
      return badges;
    }

    if (capability.category == DeviceCategory.litterBox) {
      if (toiletStats != null) {
        badges.add(
          DeviceCardBadge(icon: Icons.pets_rounded, text: _s.todayTimesCount(toiletStats.count), isHighlight: true),
        );
      }

      // 依据产品能力注册表判断是否展示余砂与集便仓称重徽章
      if (capability.supportWeighing) {
        final rawLitterWeight = dpidMap[DeviceThingModel.litterWeight.dpid];
        if (rawLitterWeight != null) {
          final int grams = int.tryParse(rawLitterWeight.toString()) ?? -1;
          if (grams >= 0) {
            final String weightStr = grams >= 1000 ? '${(grams / 1000.0).toStringAsFixed(1)}kg' : '${grams}g';
            badges.add(DeviceCardBadge(icon: Icons.scale_rounded, text: _s.remainingLitter(weightStr)));
          }
        }

        final rawShitWeight = dpidMap[DeviceThingModel.shitWeight.dpid];
        if (rawShitWeight != null) {
          final int shitGrams = int.tryParse(rawShitWeight.toString()) ?? -1;
          if (shitGrams >= 0) {
            badges.add(DeviceCardBadge(icon: Icons.delete_outline_rounded, text: _s.wasteBinGrams(shitGrams)));
          }
        }
      }

      if (badges.length < 3 && dpidMap.containsKey(DeviceThingModel.deviceMode.dpid)) {
        final int modeVal = int.tryParse(dpidMap[DeviceThingModel.deviceMode.dpid].toString()) ?? 0;
        final String modeLabel = switch (modeVal) {
          1 => _s.modeTimerLabel,
          2 => _s.modeManualLabel,
          _ => _s.modeAutoLabel,
        };
        badges.add(DeviceCardBadge(icon: Icons.autorenew_rounded, text: modeLabel));
      }

      return badges;
    }

    return badges;
  }

  /// 拉取设备列表：
  /// - [isRefresh] 为 false（首次进页/自动刷新）：属性预拉走 ifMissing，避免重复打扰已有缓存
  /// - [isRefresh] 为 true（用户首页下拉刷新）：属性预拉走 forceRefresh（仍受单 DP 防倒流与 30 秒在线护盾保护）
  Future<void> fetchDevices({bool isRefresh = false}) async {
    _prefetchEpoch++;
    setLoading(true);
    clearError();
    try {
      await _deviceRepo.getDeviceList();
      if (isDisposed) return;
      _ensureSelectionValid();
      unawaited(_prefetchDeviceProperties(isRefresh: isRefresh));
      unawaited(_deviceRepo.ensureMqttReadyForCurrentDevices());
      notifyListeners();
    } catch (e) {
      if (!isDisposed) {
        setError(ApiException.from(e).message);
      }
    } finally {
      if (!isDisposed && isLoading) setLoading(false);
    }
  }

  Future<void> _prefetchDeviceProperties({required bool isRefresh}) async {
    final int epoch = ++_prefetchEpoch;
    if (isDisposed) return;

    final all = devices;
    if (all.isEmpty) return;

    final List<DeviceItemDto> queue = [
      for (final d in all)
        if (d.online) d,
    ];
    if (queue.isEmpty) return;

    final PropertySyncPolicy policy = isRefresh ? PropertySyncPolicy.forceRefresh : PropertySyncPolicy.ifMissing;
    final int workerCount = math.min(_maxPrefetchConcurrency, queue.length);
    debugPrint(
      '📦 [首页预拉取] epoch=$epoch | policy=${policy.name} | 待拉取=${queue.length}/${all.length} | 并发上限=$workerCount',
    );

    int nextIndex = 0;
    Future<void> runWorker() async {
      while (!isDisposed && epoch == _prefetchEpoch) {
        if (nextIndex >= queue.length) break;
        final DeviceItemDto dev = queue[nextIndex++];
        if (ProductConstants.isLitterBox(dev.productId)) {
          await Future.wait([
            _deviceRepo.fetchDeviceProperties(dev.deviceId, policy: policy),
            _deviceRepo.fetchTodayToiletStats(dev.deviceId, forceRefresh: isRefresh),
          ]);
        } else {
          await _deviceRepo.fetchDeviceProperties(dev.deviceId, policy: policy);
        }
      }
    }

    await Future.wait(List.generate(workerCount, (_) => runWorker()));
  }

  Future<bool> renameDevice(String deviceId, String newName) async {
    setLoading(true);
    final success = await _deviceRepo.renameDevice(deviceId, newName);
    setLoading(false);
    if (!success) {
      setError(_s.operationFailed);
    }
    return success;
  }

  Future<bool> deleteDevice(String deviceId) async {
    setLoading(true);
    clearError();
    try {
      final success = await _deviceRepo.deleteDevice(deviceId);
      if (success) {
        _ensureSelectionValid();
        notifyListeners();
        return true;
      } else {
        setError(_s.deleteFailed);
      }
    } catch (_) {
      setError(_s.deleteFailed);
    } finally {
      setLoading(false);
    }
    return false;
  }

  void _ensureSelectionValid() {
    if (_selectedCategoryKey != 'ALL') {
      final catExists = categoryTabs.any((t) => t.key == _selectedCategoryKey);
      if (!catExists) {
        _selectedCategoryKey = 'ALL';
        _selectedProductId = 'ALL';
        return;
      }
    }
    if (_selectedProductId != 'ALL') {
      final subExists = subProductTabs.any((t) => t.key == _selectedProductId);
      if (!subExists) {
        _selectedProductId = 'ALL';
      }
    }
  }

  String resolveImageUrl(DeviceItemDto item) {
    if (item.iconUrl.isNotEmpty) return item.iconUrl;
    final ProductDto? prod = _deviceRepo.getProduct(item.productId);
    return prod?.thumbnailUrl ?? '';
  }

  String resolveProductName(DeviceItemDto item) {
    final ProductDto? prod = _deviceRepo.getProduct(item.productId);
    if (prod != null && prod.name.isNotEmpty) return prod.name;
    return '';
  }

  String resolveModelCode(DeviceItemDto item) {
    final ProductDto? prod = _deviceRepo.getProduct(item.productId);
    if (prod != null && prod.modelCode.isNotEmpty) return prod.modelCode;
    return '';
  }

  String resolveDisplayId(DeviceItemDto item) => DeviceBatchHelper().getDisplayBatchNo(item.deviceId);

  /// 清空筛选状态并终止进行中的属性预拉取（退出登录 / 注销账号 / 401 强退时调用）
  void reset() {
    _prefetchEpoch++;
    _selectedCategoryKey = 'ALL';
    _selectedProductId = 'ALL';
    clearError();
    setLoading(false);
    notifyListeners();
  }
}
