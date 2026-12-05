import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';

class DeviceOtaController {
  final DeviceRepository _deviceRepo;
  final String Function() _getDeviceId;
  final String Function() _getCurrentFirmwareVersion;
  final VoidCallback _onStateChanged;
  final void Function(String message) _onError;
  final void Function(bool loading) _setLoading;

  bool _hasNewFirmware = false;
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
    required VoidCallback onStateChanged,
    required void Function(String message) onError,
    required void Function(bool loading) setLoading,
  }) : _deviceRepo = deviceRepo,
       _getDeviceId = getDeviceId,
       _getCurrentFirmwareVersion = getCurrentFirmwareVersion,
       _onStateChanged = onStateChanged,
       _onError = onError,
       _setLoading = setLoading;

  bool get hasNewFirmware => _hasNewFirmware;
  String get newFirmwareVersion => _newFirmwareVersion;
  String get firmwareType => _firmwareType;
  String get releaseNote => _releaseNote;
  bool get isOtaUpdating => _isOtaUpdating;

  String _resolveReleaseNote(Map<String, dynamic> data) {
    final i18n = data['copyI18n'];
    if (i18n is Map) {
      final zh = i18n['zh-CN']?.toString().trim() ?? '';
      final en = i18n['en-US']?.toString().trim() ?? '';
      if (zh.isNotEmpty) return zh;
      if (en.isNotEmpty) return en;
    }
    for (final key in ['copyZh', 'copy', 'copyEn', 'description', 'remark']) {
      final val = data[key]?.toString().trim() ?? '';
      if (val.isNotEmpty) return val;
    }
    return '';
  }

  Future<void> checkFirmwareUpdate({String fallbackVersion = '最新'}) async {
    final id = _getDeviceId();
    if (_isDisposed || id.isEmpty) return;

    final int seq = _requestSeq;
    try {
      final otaData = await _deviceRepo.checkPendingFirmware(id);
      if (_isDisposed || seq != _requestSeq) return;

      final recordIdStr = otaData?['recordId']?.toString().trim() ?? '';
      if (otaData != null && recordIdStr.isNotEmpty && recordIdStr != 'null') {
        final rawVersion = otaData['version']?.toString().trim();
        _hasNewFirmware = true;
        _newFirmwareVersion = (rawVersion != null && rawVersion.isNotEmpty) ? rawVersion : fallbackVersion;
        _pendingOtaRecordId = recordIdStr;
        _firmwareType = otaData['firmwareType']?.toString().trim().toLowerCase() ?? '';
        _releaseNote = _resolveReleaseNote(otaData);
      } else {
        _hasNewFirmware = false;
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
    String dispatchFailedError = '下发固件升级失败',
    String timeoutError = 'OTA 升级超时',
  }) async {
    final id = _getDeviceId();
    if (_isDisposed || id.isEmpty || _pendingOtaRecordId.isEmpty) {
      if (!_isDisposed && emptyRecordError != null) {
        _onError(emptyRecordError);
      }
      return false;
    }

    final int seq = _requestSeq;
    final targetVersion = _newFirmwareVersion;
    final recordId = _pendingOtaRecordId;

    _setLoading(true);
    final success = await _deviceRepo.dispatchFirmwareUpgrade(id, recordId);
    if (_isDisposed || seq != _requestSeq) return false;
    _setLoading(false);

    if (!success) {
      _onError(dispatchFailedError);
      return false;
    }

    _hasNewFirmware = false;
    _pendingOtaRecordId = '';
    _firmwareType = '';
    _releaseNote = '';
    _isOtaUpdating = true;
    _onStateChanged();

    _startPolling(
      deviceId: id,
      targetVersion: targetVersion,
      timeoutSeconds: timeoutSeconds,
      timeoutError: timeoutError,
      seq: seq,
    );
    return true;
  }

  String _normalizeVersion(String v) => v.trim().toLowerCase().replaceFirst(RegExp(r'^v'), '');

  void _startPolling({
    required String deviceId,
    required String targetVersion,
    required int timeoutSeconds,
    required String timeoutError,
    required int seq,
  }) {
    _pollingTimer?.cancel();
    _isPollingTickRunning = false;
    final startTime = DateTime.now();
    final normTarget = _normalizeVersion(targetVersion);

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
        await _deviceRepo.fetchDeviceProperties(deviceId);
        if (_isDisposed || seq != _requestSeq) return;
        final currentVer = _getCurrentFirmwareVersion().trim();
        if (currentVer.isNotEmpty &&
            normTarget.isNotEmpty &&
            normTarget != '最新' &&
            _normalizeVersion(currentVer) == normTarget) {
          stopPolling(notify: true);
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
