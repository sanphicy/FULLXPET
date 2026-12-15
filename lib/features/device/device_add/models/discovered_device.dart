import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:fullxpet/features/device/models/product_dto.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';

/// 由扫描列表决定的配网方式枚举
enum ProvisionMode {
  junvine, // 有短ID：骏云配网方式 ([总包,包序]分包 + stage 0 触发绑定)
  hooget, // 无短ID：原版配网方式 (0x86分包 + stage 2 回调提取 mac/pid 绑定)
}

/// Hooget 原版三款产品：固定蓝牙名称 -> 产品ID 与 本地保底图标映射
class HoogetProductCatalog {
  /// 写死的三款自研产品名称与产品ID映射表（无保底）
  static const Map<String, String> nameToProductId = {
    'FULLXPet-V3': ProductConstants.pidLitterBoxV3,
    'FULLXPet-V4': ProductConstants.pidLitterBoxV4,
    'FULLXPetFeed': ProductConstants.pidFeeder,
  };

  /// 无短ID时，根据广播设备名称从写死的字典拿 productId（未命中返回空字符串，不做保底）
  static String matchProductIdByName(String deviceName) {
    final upper = deviceName.trim().toUpperCase();
    for (final entry in nameToProductId.entries) {
      if (upper.contains(entry.key.toUpperCase())) {
        return entry.value;
      }
    }
    return '';
  }

  /// 本地内置保底图标（优先读取 ProductConstants 能力注册表，未匹配 PID 时再按广播名关键字回退）
  static String resolveFallbackAsset(String deviceName, String pid) {
    final registeredAsset = ProductConstants.resolveFallbackAsset(pid);
    if (registeredAsset.isNotEmpty) {
      return registeredAsset;
    }
    final upper = deviceName.trim().toUpperCase();
    if (upper.contains('FULLXPETFEED') || upper.contains('FEED')) {
      return ProductConstants.assetFeeder;
    }
    if (upper.contains('FULLXPET-V4') || upper.contains('V4')) {
      return ProductConstants.assetLitterBoxV4;
    }
    if (upper.contains('FULLXPET-V3') ||
        upper.contains('V3') ||
        upper.contains('PETLUX') ||
        upper.contains('FULLXPET')) {
      return ProductConstants.assetLitterBoxV3;
    }
    return '';
  }
}

/// 蓝牙设备模型
class DiscoveredDevice {
  static const String kUnifiedBrandPrefix = 'FULLXPet';

  final String id;
  final String name; // 原始蓝牙广播名（保留用于关键字过滤与 Hooget 映射）
  final int rssi;
  final BluetoothDevice? device;
  final String mac; // 广播解析出的 MAC 地址
  final String shortPid; // 广播解析出的 2字节短ID (如 2c1d)
  final String pid; // 匹配到的完整 productId（无保底）
  final String? iconUrl; // 从产品列表 API 查到的 thumbnailUrl
  final String fallbackAsset; // 本地保底内置图标
  final ProvisionMode provisionMode; // 列表决定的配网方式 (junvine / hooget)

  const DiscoveredDevice({
    required this.id,
    required this.name,
    required this.rssi,
    this.device,
    this.mac = '',
    this.shortPid = '',
    this.pid = '',
    this.iconUrl,
    this.fallbackAsset = '',
    this.provisionMode = ProvisionMode.junvine,
  });

  bool get hasShortPid => shortPid.isNotEmpty;

  /// 统一对外展示及默认绑定的设备名称：
  /// 1. 广播名含 '-'：将第一个 '-' 前的品牌前缀统一替换为 FULLXPet，保留后续版本与 MAC 后四位
  /// 2. 广播名不含 '-'：统一替换为 FULLXPet（若解析出 MAC，则拼为 FULLXPet-后四位）
  static String formatDisplayName(String rawName, {String mac = ''}) {
    final trimmed = rawName.trim();
    final int dashIndex = trimmed.indexOf('-');
    if (dashIndex > 0 && dashIndex < trimmed.length - 1) {
      return '$kUnifiedBrandPrefix-${trimmed.substring(dashIndex + 1)}';
    }
    final cleanMac = mac.replaceAll(':', '').trim().toUpperCase();
    if (cleanMac.length >= 4) {
      return '$kUnifiedBrandPrefix-${cleanMac.substring(cleanMac.length - 4)}';
    }
    return kUnifiedBrandPrefix;
  }

  String get displayName => formatDisplayName(name, mac: mac);

  /// 当产品列表 API 返回后，回填完整 PID 与网络图片地址
  DiscoveredDevice applyProductInfo(ProductDto? product) {
    if (product == null) return this;
    final resolvedPid = product.productId.isNotEmpty ? product.productId : pid;
    return DiscoveredDevice(
      id: id,
      name: name,
      rssi: rssi,
      device: device,
      mac: mac,
      shortPid: shortPid,
      pid: resolvedPid,
      iconUrl: product.thumbnailUrl.isNotEmpty ? product.thumbnailUrl : iconUrl,
      fallbackAsset: fallbackAsset.isNotEmpty
          ? fallbackAsset
          : HoogetProductCatalog.resolveFallbackAsset(name, resolvedPid),
      provisionMode: provisionMode,
    );
  }
}
