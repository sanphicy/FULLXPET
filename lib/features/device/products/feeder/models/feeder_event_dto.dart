/// 设备事件筛选模式
enum FeederEventFilter {
  /// 全部事件（含未识别）
  all,

  /// 仅已识别（title 非空）
  recognized,
}

/// 内部安全 JSON 读取辅助，避免依赖外部未定义的扩展方法
String _str(Map<String, dynamic> json, String key, [String fallback = '']) {
  final v = json[key];
  if (v == null) return fallback;
  return v.toString().trim();
}

String? _nullableStr(Map<String, dynamic> json, String key) {
  final v = json[key];
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

int _int(Map<String, dynamic> json, String key, [int fallback = 0]) {
  final v = json[key];
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? fallback;
}

int? _nullableInt(Map<String, dynamic> json, String key) {
  final v = json[key];
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

bool _bool(Map<String, dynamic> json, String key, [bool fallback = false]) {
  final v = json[key];
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v?.toString().trim().toLowerCase();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return fallback;
}

List<String> _strList(Map<String, dynamic> json, String key) {
  final v = json[key];
  if (v is! List) return const [];
  return [
    for (final item in v)
      if (item != null && item.toString().trim().isNotEmpty) item.toString().trim(),
  ];
}

/// 校验是否为具备有效主机名的 http/https 链接
bool _isValidHttpUrl(String? raw) {
  if (raw == null || raw.isEmpty) return false;
  final uri = Uri.tryParse(raw.trim());
  if (uri == null) return false;
  return (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
}

/// 设备事件中识别到的宠物信息
class FeederEventPetDto {
  final String petId;
  final String name;
  final String avatarUrl;
  final String source;
  final double? confidence;

  const FeederEventPetDto({
    required this.petId,
    this.name = '',
    this.avatarUrl = '',
    this.source = '',
    this.confidence,
  });

  bool get hasValidAvatar => _isValidHttpUrl(avatarUrl);

  factory FeederEventPetDto.fromJson(Map<String, dynamic> json) {
    final rawConf = json['confidence'];
    return FeederEventPetDto(
      petId: _str(json, 'petId'),
      name: _str(json, 'name'),
      avatarUrl: _str(json, 'avatarUrl'),
      source: _str(json, 'source'),
      confidence: rawConf is num ? rawConf.toDouble() : double.tryParse(rawConf?.toString() ?? ''),
    );
  }
}

/// 单条喂食器设备事件 DTO（兼容图片抓拍与视频片段）
class FeederEventDto {
  final String clipId;
  final String deviceId;
  final String type;
  final String? primaryPetId;
  final List<FeederEventPetDto> pets;
  final int cameraNo;
  final String? eid;
  final DateTime? clipStartedAt;
  final int? durationMs;
  final int sizeBytes;
  final String thumbKey;
  final String thumbUrl;
  final String? playUrl;
  final DateTime? urlExpiresAt;
  final String? title;
  final String behavior;
  final String behaviorBrief;
  final List<String> petTypes;
  final String mediaKind;
  final List<String> imageKeys;
  final List<String> imageUrls;

  const FeederEventDto({
    required this.clipId,
    this.deviceId = '',
    this.type = '',
    this.primaryPetId,
    this.pets = const [],
    this.cameraNo = 1,
    this.eid,
    this.clipStartedAt,
    this.durationMs,
    this.sizeBytes = 0,
    this.thumbKey = '',
    this.thumbUrl = '',
    this.playUrl,
    this.urlExpiresAt,
    this.title,
    this.behavior = '',
    this.behaviorBrief = '',
    this.petTypes = const [],
    this.mediaKind = 'image',
    this.imageKeys = const [],
    this.imageUrls = const [],
  });

  /// 是否已完成 AI 识别（以 title 非空为准）
  bool get isRecognized => title != null && title!.trim().isNotEmpty;

  /// 是否为视频事件
  bool get isVideo {
    final kind = mediaKind.trim().toLowerCase();
    if (kind == 'video') return true;
    if (kind == 'image') return false;
    return _isValidHttpUrl(playUrl);
  }

  /// 是否为图片抓拍事件
  bool get isImage => !isVideo;

  /// 列表封面图（优先缩略图，缺失时回退首张原图）
  String get coverUrl {
    if (_isValidHttpUrl(thumbUrl)) return thumbUrl;
    for (final url in imageUrls) {
      if (_isValidHttpUrl(url)) return url;
    }
    return '';
  }

  /// 点击预览时的图片画廊列表
  List<String> get previewImageUrls {
    final validImages = imageUrls.where(_isValidHttpUrl).toList(growable: false);
    if (validImages.isNotEmpty) return validImages;
    if (_isValidHttpUrl(thumbUrl)) return [thumbUrl];
    return const [];
  }

  /// 主识别宠物（优先匹配 primaryPetId，缺失时回退 pets 首项）
  FeederEventPetDto? get primaryPet {
    if (pets.isEmpty) return null;
    if (primaryPetId != null && primaryPetId!.isNotEmpty) {
      for (final p in pets) {
        if (p.petId == primaryPetId) return p;
      }
    }
    return pets.first;
  }

  /// 仅当摘要非空且与主标题不重复时才展示，避免文案重复
  String get displayBrief {
    final brief = behaviorBrief.trim();
    if (brief.isEmpty) return '';
    if (title != null && brief == title!.trim()) return '';
    return brief;
  }

  /// 格式化本地时间（HH:mm）
  String get formattedTime {
    final dt = clipStartedAt?.toLocal();
    if (dt == null) return '--:--';
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// 格式化本地日期时间（yyyy-MM-dd HH:mm）
  String get formattedDateTime {
    final dt = clipStartedAt?.toLocal();
    if (dt == null) return '--';
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d $formattedTime';
  }

  /// 格式化视频时长（mm:ss），无有效时长时返回空字符串
  String get formattedDuration {
    final ms = durationMs;
    if (ms == null || ms <= 0) return '';
    final totalSec = (ms / 1000).round();
    final min = (totalSec ~/ 60).toString().padLeft(2, '0');
    final sec = (totalSec % 60).toString().padLeft(2, '0');
    return '$min:$sec';
  }

  /// 签名 URL 是否已过期（提前 30 秒判定，避免临界加载失败）
  bool get isUrlExpired {
    final expires = urlExpiresAt;
    if (expires == null) return false;
    return !DateTime.now().toUtc().add(const Duration(seconds: 30)).isBefore(expires.toUtc());
  }

  /// 用详情接口返回的最新签名 URL 合并更新当前记录，保留列表独有字段
  FeederEventDto mergeDetail(FeederEventDto detail) {
    return FeederEventDto(
      clipId: clipId.isNotEmpty ? clipId : detail.clipId,
      deviceId: deviceId.isNotEmpty ? deviceId : detail.deviceId,
      type: type.isNotEmpty ? type : detail.type,
      primaryPetId: primaryPetId ?? detail.primaryPetId,
      pets: pets.isNotEmpty ? pets : detail.pets,
      cameraNo: cameraNo > 0 ? cameraNo : detail.cameraNo,
      eid: eid ?? detail.eid,
      clipStartedAt: clipStartedAt ?? detail.clipStartedAt,
      durationMs: durationMs ?? detail.durationMs,
      sizeBytes: sizeBytes > 0 ? sizeBytes : detail.sizeBytes,
      thumbKey: detail.thumbKey.isNotEmpty ? detail.thumbKey : thumbKey,
      thumbUrl: _isValidHttpUrl(detail.thumbUrl) ? detail.thumbUrl : thumbUrl,
      playUrl: _isValidHttpUrl(detail.playUrl) ? detail.playUrl : playUrl,
      urlExpiresAt: detail.urlExpiresAt ?? urlExpiresAt,
      title: (title != null && title!.isNotEmpty) ? title : detail.title,
      behavior: behavior.isNotEmpty ? behavior : detail.behavior,
      behaviorBrief: behaviorBrief.isNotEmpty ? behaviorBrief : detail.behaviorBrief,
      petTypes: petTypes.isNotEmpty ? petTypes : detail.petTypes,
      mediaKind: mediaKind.isNotEmpty ? mediaKind : detail.mediaKind,
      imageKeys: detail.imageKeys.isNotEmpty ? detail.imageKeys : imageKeys,
      imageUrls: detail.imageUrls.isNotEmpty ? detail.imageUrls : imageUrls,
    );
  }

  /// 解析 UTC ISO 时间（兼容纳秒精度时间戳）
  static DateTime? _parseIsoDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final direct = DateTime.tryParse(raw);
    if (direct != null) return direct.toUtc();
    // 兼容超过 6 位小数的纳秒时间戳，裁剪至 6 位微秒后重试
    final trimmed = raw.replaceFirstMapped(RegExp(r'(\.\d{6})\d+'), (m) => m.group(1) ?? '');
    return DateTime.tryParse(trimmed)?.toUtc();
  }

  factory FeederEventDto.fromJson(Map<String, dynamic> json) {
    final petsRaw = json['pets'];
    final parsedPets = <FeederEventPetDto>[
      if (petsRaw is List)
        for (final item in petsRaw)
          if (item is Map) FeederEventPetDto.fromJson(Map<String, dynamic>.from(item)),
    ];

    final rawTitle = _nullableStr(json, 'title');
    final cleanPlayUrl = _nullableStr(json, 'playUrl');
    final imageUrls = _strList(json, 'imageUrls');
    final rawMediaKind = _str(json, 'mediaKind').toLowerCase();
    final resolvedKind = rawMediaKind.isNotEmpty ? rawMediaKind : (_isValidHttpUrl(cleanPlayUrl) ? 'video' : 'image');

    return FeederEventDto(
      clipId: _str(json, 'clipId'),
      deviceId: _str(json, 'deviceId'),
      type: _str(json, 'type'),
      primaryPetId: _nullableStr(json, 'primaryPetId'),
      pets: parsedPets,
      cameraNo: _int(json, 'cameraNo', 1),
      eid: _nullableStr(json, 'eid'),
      clipStartedAt: _parseIsoDate(_nullableStr(json, 'clipStartedAt')),
      durationMs: _nullableInt(json, 'durationMs'),
      sizeBytes: _int(json, 'sizeBytes'),
      thumbKey: _str(json, 'thumbKey'),
      thumbUrl: _str(json, 'thumbUrl'),
      playUrl: cleanPlayUrl,
      urlExpiresAt: _parseIsoDate(_nullableStr(json, 'urlExpiresAt')),
      title: rawTitle,
      behavior: _str(json, 'behavior'),
      behaviorBrief: _str(json, 'behaviorBrief'),
      petTypes: _strList(json, 'petTypes'),
      mediaKind: resolvedKind,
      imageKeys: _strList(json, 'imageKeys'),
      imageUrls: imageUrls,
    );
  }
}

/// 设备事件分页响应 DTO
class FeederEventPageDto {
  final List<FeederEventDto> items;
  final int page;
  final int pageSize;
  final bool hasMore;

  const FeederEventPageDto({this.items = const [], this.page = 0, this.pageSize = 20, this.hasMore = false});

  factory FeederEventPageDto.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return FeederEventPageDto(
      items: [
        if (rawItems is List)
          for (final item in rawItems)
            if (item is Map) FeederEventDto.fromJson(Map<String, dynamic>.from(item)),
      ],
      page: _int(json, 'page', 0),
      pageSize: _int(json, 'pageSize', 20),
      hasMore: _bool(json, 'hasMore', false),
    );
  }
}
