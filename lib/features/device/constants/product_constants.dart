/// 设备一级品类枚举
enum DeviceCategory { litterBox, feeder, unknown }

/// 单款硬件产品的能力与元数据配置
class ProductCapability {
  final DeviceCategory category;
  final String modelBadge;
  final bool supportPlasma;
  final bool supportWeighing;
  final bool supportAiRecognition;
  final bool supportHealthStats;
  final String fallbackAsset;

  const ProductCapability({
    this.category = DeviceCategory.unknown,
    this.modelBadge = '',
    this.supportPlasma = false,
    this.supportWeighing = false,
    this.supportAiRecognition = false,
    this.supportHealthStats = false,
    this.fallbackAsset = '',
  });

  /// 未登记型号的默认空能力占位
  static const ProductCapability unknown = ProductCapability();
}

/// 全局产品能力注册表（集中管理品类归属、型号徽章、硬件能力开关与本地兜底图）
class ProductConstants {
  ProductConstants._();

  // ==================== 已登记产品 ID ====================
  static const String pidLitterBoxV3 = 'f7k2m9xplq8n3v6w';
  static const String pidLitterBoxV4 = '1a731d3e68cca08b';
  static const String pidFeeder = '9c2608de680bf9b6';
  static const String junvineFeeder = '2a2aeb52999d2a16';

  // ==================== 本地兜底产品图资源路径 ====================
  static const String assetLitterBoxV3 = 'assets/images/product-pic.png';
  static const String assetLitterBoxV4 = 'assets/images/product-v4.png';
  static const String assetFeeder = 'assets/images/product-feeder.png';

  /// 产品能力配置注册表（key 统一为小写 productId）
  static const Map<String, ProductCapability> _capabilityRegistry = {
    pidLitterBoxV3: ProductCapability(
      category: DeviceCategory.litterBox,
      modelBadge: 'V3',
      supportPlasma: true,
      supportWeighing: true,
      supportAiRecognition: false,
      supportHealthStats: true,
      fallbackAsset: assetLitterBoxV3,
    ),
    pidLitterBoxV4: ProductCapability(
      category: DeviceCategory.litterBox,
      modelBadge: 'V4',
      supportPlasma: false,
      supportWeighing: false,
      supportAiRecognition: false,
      supportHealthStats: true,
      fallbackAsset: assetLitterBoxV4,
    ),
    pidFeeder: ProductCapability(
      category: DeviceCategory.feeder,
      modelBadge: 'AI',
      supportPlasma: false,
      supportWeighing: false,
      supportAiRecognition: true,
      supportHealthStats: true,
      fallbackAsset: assetFeeder,
    ),
    junvineFeeder: ProductCapability(
      category: DeviceCategory.feeder,
      modelBadge: 'AI',
      supportPlasma: false,
      supportWeighing: false,
      supportAiRecognition: true,
      supportHealthStats: true,
      fallbackAsset: assetFeeder,
    ),
  };

  static String _normalize(String? productId) => productId?.trim().toLowerCase() ?? '';

  /// 精确查询已登记产品能力；未登记时返回 null（便于调用方自行指定兜底策略）
  static ProductCapability? findCapability(String? productId) {
    final key = _normalize(productId);
    if (key.isEmpty) return null;
    return _capabilityRegistry[key];
  }

  /// 查询产品能力；未登记时返回 [ProductCapability.unknown]
  static ProductCapability resolveCapability(String? productId) {
    return findCapability(productId) ?? ProductCapability.unknown;
  }

  static DeviceCategory resolveCategory(String? productId) => resolveCapability(productId).category;

  static bool isLitterBox(String? productId) => resolveCategory(productId) == DeviceCategory.litterBox;

  static bool isFeeder(String? productId) => resolveCategory(productId) == DeviceCategory.feeder;

  /// 解析型号徽章（如 V3 / V4 / AI）；未命中时返回 [fallback]
  static String resolveModelBadge(String? productId, {String fallback = ''}) {
    final badge = resolveCapability(productId).modelBadge;
    return badge.isNotEmpty ? badge : fallback;
  }

  /// 是否支持等离子除臭功能
  static bool supportsPlasma(String? productId) => resolveCapability(productId).supportPlasma;

  /// 是否支持称重与称重校准功能
  static bool supportsWeighing(String? productId) => resolveCapability(productId).supportWeighing;

  /// 是否支持 AI 视觉识别（需引导宠物正面/侧身照）
  static bool supportsAiRecognition(String? productId) => resolveCapability(productId).supportAiRecognition;

  /// 是否支持健康数据统计页展示
  static bool supportsHealthStats(String? productId) => resolveCapability(productId).supportHealthStats;

  /// 获取已登记产品的本地兜底图路径
  static String resolveFallbackAsset(String? productId) => resolveCapability(productId).fallbackAsset;
}
