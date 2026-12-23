import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';

class DeviceOtaController {
  final DeviceRepository _deviceRepo;
  final String Function() _getDeviceId;
  final String Function() _getCurrentFirmwareVersion;
  final String Function(String firmwareType)? _getVersionByType;
  final VoidCallback _onStateChanged;
  final void Function(String message) _onError;
  final void Function(String message)? _onSuccess;
  final void Function(bool loading) _setLoading;

  bool _hasNewFirmware = false;
  bool _hasExactTargetVersion = false;
  String _newFirmwareVersion = '';
  String _pendingOtaRecordId = '';
  String _firmwareType = '';
  String _releaseNote = '';
  bool _isOtaUpdating = false;
  bool _isDisposed = false;
  bool _isPollingTickRunning = false;
  int _requestSeq = 0;
  Timer? _pollingTimer;

  DeviceOtaController({
    required DeviceRepository deviceRepo,
    required String Function() getDeviceId,
    required String Function() getCurrentFirmwareVersion,
    String Function(String firmwareType)? getVersionByType,
    required VoidCallback onStateChanged,
    required void Function(String message) onError,
    void Function(String message)? onSuccess,
    required void Function(bool loading) setLoading,
  }) : _deviceRepo = deviceRepo,
       _getDeviceId = getDeviceId,
       _getCurrentFirmwareVersion = getCurrentFirmwareVersion,
       _getVersionByType = getVersionByType,
       _onStateChanged = onStateChanged,
       _onError = onError,
       _onSuccess = onSuccess,
       _setLoading = setLoading;

  bool get hasNewFirmware => _hasNewFirmware;
  String get newFirmwareVersion => _newFirmwareVersion;
  String get firmwareType => _firmwareType;
  String get releaseNote => _releaseNote;
  bool get isOtaUpdating => _isOtaUpdating;

  String _resolveCurrentVersion(String type) {
    final byType = _getVersionByType?.call(type).trim() ?? '';
    if (byType.isNotEmpty) return byType;
    return _getCurrentFirmwareVersion().trim();
  }

  String _resolveReleaseNote(Map<String, dynamic> data) {
    final isZh = locator<LocaleProvider>().apiLocale == 'zh';
    final i18n = data['copyI18n'];
    if (i18n is Map) {
      final zh = (i18n['zh-CN'] ?? i18n['zh'])?.toString().trim() ?? '';
      final en = (i18n['en-US'] ?? i18n['en'])?.toString().trim() ?? '';
      final primary = isZh ? zh : en;
      final secondary = isZh ? en : zh;
      if (primary.isNotEmpty) return primary;
      if (secondary.isNotEmpty) return secondary;
    }

    final fallbackKeys = isZh
        ? const ['copyZh', 'copy', 'copyEn', 'description', 'remark']
        : const ['copyEn', 'copy', 'copyZh', 'description', 'remark'];
    for (final key in fallbackKeys) {
      final val = data[key]?.toString().trim() ?? '';
      if (val.isNotEmpty) return val;
    }
    return '';
  }

  Future<void> checkFirmwareUpdate({String? fallbackVersion}) async {
    final id = _getDeviceId();
    if (_isDisposed || id.isEmpty) return;

    final int seq = _requestSeq;
    try {
      final otaData = await _deviceRepo.checkPendingFirmware(id);
      if (_isDisposed || seq != _requestSeq) return;

      final recordIdStr = otaData?['recordId']?.toString().trim() ?? '';
      if (otaData != null && recordIdStr.isNotEmpty && recordIdStr != 'null') {
        final rawVersion = otaData['version']?.toString().trim();
        final hasExact = rawVersion != null && rawVersion.isNotEmpty;
        final resolvedFallback = fallbackVersion ?? locator<LocaleProvider>().l10n.latestVersion;
        _hasNewFirmware = true;
        _hasExactTargetVersion = hasExact;
        _newFirmwareVersion = hasExact ? rawVersion : resolvedFallback;
        _pendingOtaRecordId = recordIdStr;
        _firmwareType = otaData['firmwareType']?.toString().trim().toLowerCase() ?? '';
        _releaseNote = _resolveReleaseNote(otaData);
      } else {
        _hasNewFirmware = false;
        _hasExactTargetVersion = false;
        _newFirmwareVersion = '';
        _pendingOtaRecordId = '';
        _firmwareType = '';
        _releaseNote = '';
      }
      _onStateChanged();
    } catch (_) {}
  }

  Future<bool> startFirmwareUpgrade({
    int timeoutSeconds = 120,
    String? emptyRecordError,
    String? dispatchFailedError,
    String? timeoutError,
    String? successMessage,
  }) async {
    final l10n = locator<LocaleProvider>().l10n;
    final resolvedDispatchError = dispatchFailedError ?? l10n.firmwareDispatchFailed;
    final resolvedTimeoutError = timeoutError ?? l10n.upgradeTimeout;
    final resolvedSuccessMessage = successMessage ?? l10n.upgradeSuccess;

    final id = _getDeviceId();
    if (_isDisposed || id.isEmpty || _pendingOtaRecordId.isEmpty) {
      if (!_isDisposed && emptyRecordError != null) {
        _onError(emptyRecordError);
      }
      return false;
    }

    final int seq = _requestSeq;
    final targetVersion = _newFirmwareVersion;
    final hasExactTarget = _hasExactTargetVersion;
    final targetType = _firmwareType;
    final initialVersion = _resolveCurrentVersion(targetType);
    final recordId = _pendingOtaRecordId;

    _setLoading(true);
    final success = await _deviceRepo.dispatchFirmwareUpgrade(id, recordId);
    if (_isDisposed || seq != _requestSeq) return false;
    _setLoading(false);

    if (!success) {
      _onError(resolvedDispatchError);
      return false;
    }

    _hasNewFirmware = false;
    _hasExactTargetVersion = false;
    _pendingOtaRecordId = '';
    _firmwareType = '';
    _releaseNote = '';
    _isOtaUpdating = true;
    _onStateChanged();

    _startPolling(
      deviceId: id,
      targetType: targetType,
      initialVersion: initialVersion,
      targetVersion: targetVersion,
      hasExactTargetVersion: hasExactTarget,
      timeoutSeconds: timeoutSeconds,
      timeoutError: resolvedTimeoutError,
      successMessage: resolvedSuccessMessage,
      seq: seq,
    );
    return true;
  }

  String _normalizeVersion(String v) => v.trim().toLowerCase().replaceFirst(RegExp(r'^v'), '');

  void _startPolling({
    required String deviceId,
    required String targetType,
    required String initialVersion,
    required String targetVersion,
    required bool hasExactTargetVersion,
    required int timeoutSeconds,
    required String timeoutError,
    required String successMessage,
    required int seq,
  }) {
    _pollingTimer?.cancel();
    _isPollingTickRunning = false;
    final startTime = DateTime.now();
    final normTarget = _normalizeVersion(targetVersion);
    final normInitial = _normalizeVersion(initialVersion);

    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (_isDisposed || seq != _requestSeq) {
        stopPolling();
        return;
      }
      if (DateTime.now().difference(startTime).inSeconds >= timeoutSeconds) {
        stopPolling();
        _onError(timeoutError);
        _onStateChanged();
        return;
      }
      if (_isPollingTickRunning) return;
      _isPollingTickRunning = true;
      try {
        // OTA 升级检测必须强制拉取最新硬件版本号，跳过 whenStale 缓存
        await _deviceRepo.fetchDeviceProperties(deviceId, policy: PropertySyncPolicy.forceRefresh);
        if (_isDisposed || seq != _requestSeq) return;

        final normCurrent = _normalizeVersion(_resolveCurrentVersion(targetType));
        final bool matchedExact =
            hasExactTargetVersion && normCurrent.isNotEmpty && normTarget.isNotEmpty && normCurrent == normTarget;
        final bool changedWithoutExact =
            !hasExactTargetVersion && normInitial.isNotEmpty && normCurrent.isNotEmpty && normCurrent != normInitial;

        if (matchedExact || changedWithoutExact) {
          stopPolling(notify: true);
          _onSuccess?.call(successMessage);
        }
      } catch (e) {
        debugPrint('Device OTA Polling Exception [$deviceId]: $e');
      } finally {
        _isPollingTickRunning = false;
      }
    });
  }

  void stopPolling({bool notify = false}) {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _isPollingTickRunning = false;
    _isOtaUpdating = false;
    if (notify && !_isDisposed) {
      _onStateChanged();
    }
  }

  void reset() {
    _requestSeq++;
    stopPolling();
    _hasNewFirmware = false;
    _hasExactTargetVersion = false;
    _newFirmwareVersion = '';
    _pendingOtaRecordId = '';
    _firmwareType = '';
    _releaseNote = '';
  }

  void dispose() {
    _isDisposed = true;
    _requestSeq++;
    stopPolling();
  }
}
