import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/core/utils/device_batch_helper.dart';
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

  const DeviceFilterTab({
    required this.key,
    required this.label,
    required this.count,
  });
}

/// 卡片底部动态数据微摘要徽章
class DeviceCardBadge {
  final IconData icon;
  final String text;
  final bool isHighlight;

  const DeviceCardBadge({
    required this.icon,
    required this.text,
    this.isHighlight = false,
  });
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
      final String prodName = (prod != null && prod.name.trim().isNotEmpty)
          ? prod.name.trim()
          : dev.nickname.trim();

      final StringList list = namesInGroup.putIfAbsent(
        catCode,
        () => <String>[],
      );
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

    final FilterTabList tabs = [
      DeviceFilterTab(key: 'ALL', label: _s.categoryAll, count: all.length),
    ];

    countMap.forEach((catCode, count) {
      final StringList candidateNames = namesInGroup[catCode] ?? const [];
      final String label = _computeCategoryLabel(candidateNames, catCode);
      tabs.add(DeviceFilterTab(key: catCode, label: label, count: count));
    });

    return tabs;
  }

  FilterTabList get subProductTabs {
    if (_selectedCategoryKey == 'ALL') return const [];

    final categoryDevices = devices
        .where((d) => resolveCategoryCode(d) == _selectedCategoryKey)
        .toList();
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
            : (prod != null && prod.modelCode.isNotEmpty
                  ? prod.modelCode
                  : dev.nickname),
      );
    }

    if (countByPid.length < 2) return const [];

    final FilterTabList subTabs = [
      DeviceFilterTab(
        key: 'ALL',
        label: _s.subProductAll,
        count: categoryDevices.length,
      ),
    ];

    countByPid.forEach((pid, count) {
      subTabs.add(
        DeviceFilterTab(key: pid, label: labelByPid[pid] ?? pid, count: count),
      );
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
    if (_selectedCategoryKey == categoryKey && _selectedProductId == 'ALL')
      return;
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
    final List<List<int>> dp = List.generate(
      s1.length + 1,
      (_) => List<int>.filled(s2.length + 1, 0),
    );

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

  CardBadgeList resolveDeviceBadges(DeviceItemDto item) {
    if (!item.online) return const [];
    final DpidValueMap dpidMap = _deviceRepo.getDeviceDpidMap(item.deviceId);
    if (dpidMap.isEmpty) return const [];

    final CardBadgeList badges = [];
    final bool isFeeder = ProductConstants.isFeeder(item.productId);
    final bool isLitterBox = ProductConstants.isLitterBox(item.productId);
    if (isFeeder) {
      final rawTimes = dpidMap[FeederThingModel.excretionTimesDay.dpid];
      if (rawTimes != null) {
        final int times = int.tryParse(rawTimes.toString()) ?? 0;
        badges.add(
          DeviceCardBadge(
            icon: Icons.restaurant_rounded,
            text: _s.todayFeedTimes(times),
            isHighlight: true,
          ),
        );
      }

      String modeText = '';
      if (dpidMap[FeederThingModel.autoMode.dpid] == true) {
        modeText = _s.feederModeFaceAi;
      } else if (dpidMap[FeederThingModel.semiautomode.dpid] == true) {
        modeText = _s.feederModeInfrared;
      } else if (dpidMap[FeederThingModel.gapingMode.dpid] == true) {
        final isTimer = dpidMap[FeederThingModel.delayMode.dpid] == true;
        modeText = isTimer ? _s.feederModeTimerOpen : _s.feederModeOpen;
      }
      if (modeText.isNotEmpty) {
        badges.add(DeviceCardBadge(icon: Icons.tune_rounded, text: modeText));
      }
      return badges;
    }

    if (isLitterBox) {
      final rawTimes = dpidMap[DeviceThingModel.excretionTimesDay.dpid];
      if (rawTimes != null) {
        final int times = int.tryParse(rawTimes.toString()) ?? 0;
        badges.add(
          DeviceCardBadge(
            icon: Icons.pets_rounded,
            text: _s.todayTimesCount(times),
            isHighlight: true,
          ),
        );
      }

      // 严格通过 productId 判断是否为 V4
      final bool isV4Model = item.productId == ProductConstants.pidLitterBoxV4;

      if (!isV4Model) {
        final rawLitterWeight = dpidMap[DeviceThingModel.litterWeight.dpid];
        if (rawLitterWeight != null) {
          final int grams = int.tryParse(rawLitterWeight.toString()) ?? -1;
          if (grams >= 0) {
            final String weightStr = grams >= 1000
                ? '${(grams / 1000.0).toStringAsFixed(1)}kg'
                : '${grams}g';
            badges.add(
              DeviceCardBadge(
                icon: Icons.scale_rounded,
                text: _s.remainingLitter(weightStr),
              ),
            );
          }
        }

        final rawShitWeight = dpidMap[DeviceThingModel.shitWeight.dpid];
        if (rawShitWeight != null) {
          final int shitGrams = int.tryParse(rawShitWeight.toString()) ?? -1;
          if (shitGrams >= 0) {
            badges.add(
              DeviceCardBadge(
                icon: Icons.delete_outline_rounded,
                text: _s.wasteBinGrams(shitGrams),
              ),
            );
          }
        }
      }

      if (badges.length < 3 &&
          dpidMap.containsKey(DeviceThingModel.deviceMode.dpid)) {
        final int modeVal =
            int.tryParse(
              dpidMap[DeviceThingModel.deviceMode.dpid].toString(),
            ) ??
            0;
        final String modeLabel = switch (modeVal) {
          1 => _s.modeTimerLabel,
          2 => _s.modeManualLabel,
          _ => _s.modeAutoLabel,
        };
        badges.add(
          DeviceCardBadge(icon: Icons.autorenew_rounded, text: modeLabel),
        );
      }

      return badges;
    }

    return badges;
  }

  Future<void> fetchDevices() async {
    _prefetchEpoch++;
    setLoading(true);
    clearError();
    try {
      await _deviceRepo.getDeviceList();
      if (isDisposed) return;
      _ensureSelectionValid();
      unawaited(_prefetchDeviceProperties());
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

  Future<void> _prefetchDeviceProperties() async {
    final int epoch = ++_prefetchEpoch;
    if (isDisposed) return;

    final all = devices;
    if (all.isEmpty) return;

    final List<String> queue = [
      for (final d in all)
        if (d.online) d.deviceId,
    ];
    if (queue.isEmpty) return;

    final int workerCount = math.min(_maxPrefetchConcurrency, queue.length);
    debugPrint(
      '📦 [首页预拉取] epoch=$epoch | 待拉取=${queue.length}/${all.length} | 并发上限=$workerCount',
    );

    int nextIndex = 0;
    Future<void> runWorker() async {
      while (!isDisposed && epoch == _prefetchEpoch) {
        if (nextIndex >= queue.length) break;
        final String deviceId = queue[nextIndex++];
        await _deviceRepo.fetchDeviceProperties(deviceId);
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

  String resolveDisplayId(DeviceItemDto item) =>
      DeviceBatchHelper().getDisplayBatchNo(item.deviceId);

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
