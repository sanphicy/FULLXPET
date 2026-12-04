/// 上传音频文件返回 DTO
class FeederAudioUploadDto {
  final String mediaAssetId;
  final String playUrl;
  final int durationMs;
  final int fileSizeBytes;
  final String createdAt;

  const FeederAudioUploadDto({
    required this.mediaAssetId,
    required this.playUrl,
    required this.durationMs,
    required this.fileSizeBytes,
    required this.createdAt,
  });

  factory FeederAudioUploadDto.fromJson(Map<String, dynamic> json) {
    return FeederAudioUploadDto(
      mediaAssetId: json['mediaAssetId']?.toString() ?? '',
      playUrl: json['playUrl']?.toString() ?? '',
      durationMs: int.tryParse(json['durationMs']?.toString() ?? '') ?? 0,
      fileSizeBytes: int.tryParse(json['fileSizeBytes']?.toString() ?? '') ?? 0,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}

/// 喂食器录音列表项 DTO
class FeederAudioItemDto {
  final String audioId;
  final int deviceIndex;
  final String name;
  final String playUrl;
  final int durationMs;
  final int fileSizeBytes;
  final String syncStatus;
  final String? syncError;
  final String? lastSyncAt;
  final String createdAt;

  const FeederAudioItemDto({
    required this.audioId,
    required this.deviceIndex,
    required this.name,
    required this.playUrl,
    required this.durationMs,
    required this.fileSizeBytes,
    required this.syncStatus,
    this.syncError,
    this.lastSyncAt,
    required this.createdAt,
  });

  bool get isSyncing => syncStatus == 'syncing';
  bool get isSynced => syncStatus == 'synced' && (syncError == null || syncError!.isEmpty);
  bool get isSyncFailed => !isSyncing && !isSynced;

  String get formattedDuration {
    final totalSec = (durationMs / 1000).round().clamp(1, 30);
    final secStr = totalSec.toString().padLeft(2, '0');
    return '00:$secStr';
  }

  FeederAudioItemDto copyWith({String? name, String? syncStatus, String? syncError, String? lastSyncAt}) {
    return FeederAudioItemDto(
      audioId: audioId,
      deviceIndex: deviceIndex,
      name: name ?? this.name,
      playUrl: playUrl,
      durationMs: durationMs,
      fileSizeBytes: fileSizeBytes,
      syncStatus: syncStatus ?? this.syncStatus,
      syncError: syncError ?? this.syncError,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      createdAt: createdAt,
    );
  }

  factory FeederAudioItemDto.fromJson(Map<String, dynamic> json) {
    return FeederAudioItemDto(
      audioId: json['audioId']?.toString() ?? '',
      deviceIndex: int.tryParse(json['deviceIndex']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      playUrl: json['playUrl']?.toString() ?? '',
      durationMs: int.tryParse(json['durationMs']?.toString() ?? '') ?? 0,
      fileSizeBytes: int.tryParse(json['fileSizeBytes']?.toString() ?? '') ?? 0,
      syncStatus: json['syncStatus']?.toString() ?? 'syncing',
      syncError: json['syncError']?.toString(),
      lastSyncAt: json['lastSyncAt']?.toString(),
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}

/// 同步状态轮询返回 DTO
class FeederAudioSyncStatusDto {
  final String audioId;
  final int deviceIndex;
  final String name;
  final String operation;
  final String syncStatus;
  final String? syncError;
  final String? lastSyncAt;
  final bool deleted;

  const FeederAudioSyncStatusDto({
    required this.audioId,
    required this.deviceIndex,
    required this.name,
    required this.operation,
    required this.syncStatus,
    this.syncError,
    this.lastSyncAt,
    required this.deleted,
  });

  bool get isSyncing => syncStatus == 'syncing';
  bool get isSynced => syncStatus == 'synced' && (syncError == null || syncError!.isEmpty);

  factory FeederAudioSyncStatusDto.fromJson(Map<String, dynamic> json) {
    return FeederAudioSyncStatusDto(
      audioId: json['audioId']?.toString() ?? '',
      deviceIndex: int.tryParse(json['deviceIndex']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      operation: json['operation']?.toString() ?? '',
      syncStatus: json['syncStatus']?.toString() ?? '',
      syncError: json['syncError']?.toString(),
      lastSyncAt: json['lastSyncAt']?.toString(),
      deleted: json['deleted'] == true || json['deleted']?.toString() == 'true',
    );
  }
}
