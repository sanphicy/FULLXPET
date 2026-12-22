import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/models/mqtt_attr_report_dto.dart';
import 'package:fullxpet/features/device/products/feeder/models/feeder_thing_model.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';
import '../models/feeder_audio_dto.dart';
import '../repositories/feeder_audio_repository.dart';

class FeederAudioViewModel extends BaseProvider {
  final String deviceId;
  final FeederAudioRepository _repo = locator<FeederAudioRepository>();
  final DeviceRepository _deviceRepo = locator<DeviceRepository>();
  final AudioPlayer _player = AudioPlayer();

  S get _s => locator<LocaleProvider>().l10n;

  List<FeederAudioItemDto> _items = [];
  List<FeederAudioItemDto> get items => List.unmodifiable(_items);

  /// 手机本地试听中的音频 ID
  String? _playingAudioId;
  String? get playingAudioId => _playingAudioId;

  /// 设备端当前正在播放（或暂停）的音频 ID（通过 DP 229 / DP 230 控制）
  String? _devicePlayingAudioId;
  String? get devicePlayingAudioId => _devicePlayingAudioId;

  /// 设备端当前是否处于暂停态（DP 230: 1=暂停, 2=恢复）
  bool _isDevicePaused = false;
  bool get isDevicePaused => _isDevicePaused;

  /// 正在下发设备播放/暂停指令的音频 ID（防并发连点）
  String? _dispatchingAudioId;
  String? get dispatchingAudioId => _dispatchingAudioId;

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  bool get isDeviceOnline => _deviceRepo.getDeviceBasic(deviceId)?.online ?? false;

  final Map<String, Timer> _pollTimers = {};
  final Map<String, int> _pollAttempts = {};
  final Map<String, int> _pollErrors = {};
  final Set<String> _inFlightPolls = {};
  StreamSubscription<void>? _playerCompleteSub;
  StreamSubscription<MqttAttrReportDto>? _mqttSub;
  StreamSubscription<String>? _deviceUpdateSub;

  // 设备端播放完成兜底复位计时器（支持暂停冻结剩余时长、恢复续跑）
  Timer? _deviceAutoResetTimer;
  DateTime? _devicePlayResumedAt;
  int _deviceRemainingMs = 0;

  static const int _maxPollAttempts = 10;
  static const int _maxPollErrors = 3;
  static const Duration _pollInterval = Duration(seconds: 3);
  static const int _fallbackBufferMs = 2000;
  static const int _defaultDurationMs = 5000;

  FeederAudioViewModel({required this.deviceId}) {
    _playerCompleteSub = _player.onPlayerComplete.listen((_) {
      if (!isDisposed && _playingAudioId != null) {
        _playingAudioId = null;
        notifyListeners();
      }
    });
    _mqttSub = _deviceRepo.onMqttAttrReport.listen(_handleMqttAttrReport);
    _deviceUpdateSub = _deviceRepo.onDeviceUpdated.listen(_handleDeviceUpdated);
  }

  @override
  void dispose() {
    for (final timer in _pollTimers.values) {
      timer.cancel();
    }
    _pollTimers.clear();
    _pollAttempts.clear();
    _pollErrors.clear();
    _inFlightPolls.clear();
    _deviceAutoResetTimer?.cancel();
    _deviceAutoResetTimer = null;
    _mqttSub?.cancel();
    _deviceUpdateSub?.cancel();
    _playerCompleteSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  void _handleDeviceUpdated(String updatedId) {
    if (isDisposed) return;
    if (updatedId != deviceId && updatedId != 'ALL') return;
    if (!isDeviceOnline && _devicePlayingAudioId != null) {
      _clearDevicePlayState(notify: false);
    }
    notifyListeners();
  }

  /// 监听喂食器 DP 229 (audio_play) / DP 230 (play_control) MQTT 上报，同步设备真实播放态
  void _handleMqttAttrReport(MqttAttrReportDto report) {
    if (isDisposed || report.deviceId != deviceId) return;
    final changes = report.effectiveChanges;
    if (changes.isEmpty) return;

    final String playDpid = FeederThingModel.audioPlay.dpid;
    final String ctrlDpid = FeederThingModel.playControl.dpid;
    final bool has229 = changes.containsKey(playDpid);
    final bool has230 = changes.containsKey(ctrlDpid);
    if (!has229 && !has230) return;

    final dynamic raw229 = changes[playDpid];
    final dynamic raw230 = changes[ctrlDpid];
    debugPrint('🔊 [呼唤录音 MQTT] device=$deviceId | 229=$raw229 | 230=$raw230');

    bool changed = false;

    if (has229) {
      final str229 = raw229?.toString().trim() ?? '';
      if (str229.isEmpty || str229.toLowerCase() == 'null' || str229 == '-1') {
        if (_devicePlayingAudioId != null) {
          _clearDevicePlayState(notify: false);
          changed = true;
        }
      } else {
        final idx = int.tryParse(str229);
        if (idx != null) {
          final matched = _items.where((e) => e.deviceIndex == idx).firstOrNull;
          if (matched != null && _devicePlayingAudioId != matched.audioId) {
            _devicePlayingAudioId = matched.audioId;
            _isDevicePaused = false;
            _startDeviceResetTimer(_resolveFallbackDurationMs(matched));
            changed = true;
          }
        }
      }
    }

    if (has230 && _devicePlayingAudioId != null) {
      final int? ctrlVal = int.tryParse(raw230?.toString().trim() ?? '');
      if (ctrlVal == 1 && !_isDevicePaused) {
        _isDevicePaused = true;
        _pauseDeviceResetTimer();
        changed = true;
      } else if (ctrlVal == 2 && _isDevicePaused) {
        _isDevicePaused = false;
        _resumeDeviceResetTimer();
        changed = true;
      }
    }

    if (changed) notifyListeners();
  }

  int _resolveFallbackDurationMs(FeederAudioItemDto item) {
    final base = item.durationMs > 0 ? item.durationMs : _defaultDurationMs;
    return base + _fallbackBufferMs;
  }

  void _startDeviceResetTimer(int durationMs) {
    _deviceAutoResetTimer?.cancel();
    _deviceRemainingMs = durationMs.clamp(1500, 35000);
    _devicePlayResumedAt = DateTime.now();
    _deviceAutoResetTimer = Timer(Duration(milliseconds: _deviceRemainingMs), () {
      if (isDisposed || _isDevicePaused) return;
      _clearDevicePlayState(notify: true);
    });
  }

  void _pauseDeviceResetTimer() {
    _deviceAutoResetTimer?.cancel();
    _deviceAutoResetTimer = null;
    if (_devicePlayResumedAt != null) {
      final elapsed = DateTime.now().difference(_devicePlayResumedAt!).inMilliseconds;
      _deviceRemainingMs = (_deviceRemainingMs - elapsed).clamp(1500, 35000);
      _devicePlayResumedAt = null;
    }
  }

  void _resumeDeviceResetTimer() {
    final int remaining = _deviceRemainingMs > 0 ? _deviceRemainingMs : _defaultDurationMs;
    _startDeviceResetTimer(remaining);
  }

  void _clearDevicePlayState({required bool notify}) {
    _deviceAutoResetTimer?.cancel();
    _deviceAutoResetTimer = null;
    _devicePlayResumedAt = null;
    _deviceRemainingMs = 0;
    _devicePlayingAudioId = null;
    _isDevicePaused = false;
    if (notify && !isDisposed) {
      notifyListeners();
    }
  }

  /// 加载音频列表（仅查一次列表，不对历史残留的 syncing 项自动开启后台轮询，避免进页刷请求；
  /// 仅当本次会话新上传或新删除录音时，才针对该条目做短时同步状态轮询）
  Future<void> loadAudios({bool silent = false}) async {
    if (!silent) setLoading(true);
    clearError();
    try {
      final list = await _repo.fetchAudioList(deviceId);
      if (isDisposed) return;
      _items = list;
      if (_devicePlayingAudioId != null && !_items.any((e) => e.audioId == _devicePlayingAudioId)) {
        _clearDevicePlayState(notify: false);
      }

      // 清理已不再列表或已退出 syncing 状态的旧轮询任务
      final syncingIds = {
        for (final item in _items)
          if (item.isSyncing) item.audioId,
      };
      for (final activeId in _pollTimers.keys.toList()) {
        if (!syncingIds.contains(activeId)) {
          _stopPolling(activeId);
        }
      }
      notifyListeners();
    } catch (e) {
      if (!isDisposed) setError(ApiException.from(e).message);
    } finally {
      if (!isDisposed && !silent) setLoading(false);
    }
  }

  /// 完整上传 + 新增下发流程
  Future<bool> uploadAndCreateAudio({required String filePath, required int durationMs, required String name}) async {
    if (_isUploading) return false;
    _isUploading = true;
    clearError();
    notifyListeners();

    try {
      final uploaded = await _repo.uploadAudioFile(deviceId: deviceId, filePath: filePath, durationMs: durationMs);
      if (isDisposed) return false;

      final created = await _repo.createDeviceAudio(
        deviceId: deviceId,
        mediaAssetId: uploaded.mediaAssetId,
        name: name.trim(),
      );
      if (isDisposed) return false;

      _items = [created, ..._items];
      notifyListeners();

      if (created.isSyncing) {
        _startPolling(created.audioId);
      }
      return true;
    } catch (e) {
      if (!isDisposed) setError(ApiException.from(e).message);
      return false;
    } finally {
      if (!isDisposed) {
        _isUploading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> renameAudio(String audioId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return false;
    clearError();
    try {
      final confirmedName = await _repo.renameAudio(deviceId: deviceId, audioId: audioId, newName: trimmed);
      if (isDisposed) return false;
      _items = _items.map((e) => e.audioId == audioId ? e.copyWith(name: confirmedName) : e).toList();
      notifyListeners();
      return true;
    } catch (e) {
      if (!isDisposed) setError(ApiException.from(e).message);
      return false;
    }
  }

  Future<bool> deleteAudio(String audioId) async {
    clearError();
    if (_playingAudioId == audioId) {
      await stopPlaying();
    }
    if (_devicePlayingAudioId == audioId) {
      _clearDevicePlayState(notify: false);
    }
    try {
      await _repo.deleteAudio(deviceId: deviceId, audioId: audioId);
      if (isDisposed) return false;
      _items = _items.map((e) => e.audioId == audioId ? e.copyWith(syncStatus: 'syncing') : e).toList();
      notifyListeners();
      _startPolling(audioId, isDeleteOp: true);
      return true;
    } catch (e) {
      if (!isDisposed) setError(ApiException.from(e).message);
      return false;
    }
  }

  /// 手机本地试听 / 停止播放云端音频
  Future<void> togglePlay(FeederAudioItemDto item) async {
    if (item.playUrl.isEmpty) return;
    if (_playingAudioId == item.audioId) {
      await stopPlaying();
      return;
    }
    try {
      await _player.stop();
      _playingAudioId = item.audioId;
      notifyListeners();
      await _player.play(UrlSource(item.playUrl));
    } catch (_) {
      _playingAudioId = null;
      setError(_s.audioPlayFailed);
    }
  }

  Future<void> stopPlaying() async {
    try {
      await _player.stop();
    } catch (_) {}
    if (_playingAudioId != null) {
      _playingAudioId = null;
      notifyListeners();
    }
  }

  /// 在喂食器设备上播放指定音频（DP 229, type: 3, value: deviceIndex）
  /// 若点击当前已在设备上播放的音频，则自动切换为 DP 230 暂停 / 恢复
  Future<bool> triggerDevicePlayOrTogglePause(FeederAudioItemDto item) async {
    if (_dispatchingAudioId != null) return false;
    clearError();

    if (!isDeviceOnline) {
      setError(_s.deviceOfflineError);
      return false;
    }
    if (!item.isSynced) {
      setError(_s.audioNotSyncedYet);
      return false;
    }

    // 已经是当前设备播放条目 -> 下发 DP 230 切换暂停/恢复
    if (_devicePlayingAudioId == item.audioId) {
      return _toggleDevicePauseResume(item.audioId);
    }

    // 下发设备播放前停止手机试听，避免双端同时出声
    if (_playingAudioId != null) {
      await stopPlaying();
    }

    _dispatchingAudioId = item.audioId;
    notifyListeners();

    bool ok = false;
    try {
      ok = await _deviceRepo
          .sendDeviceCommand(deviceId, [
            {'dpid': FeederThingModel.audioPlay.dpid, 'type': 3, 'value': item.deviceIndex.toString()},
          ])
          .timeout(const Duration(seconds: 4), onTimeout: () => false);
    } catch (_) {
      ok = false;
    }

    if (isDisposed) return false;
    _dispatchingAudioId = null;

    if (!ok) {
      setError(_s.devicePlayFailed);
      return false;
    }

    _devicePlayingAudioId = item.audioId;
    _isDevicePaused = false;
    _startDeviceResetTimer(_resolveFallbackDurationMs(item));
    notifyListeners();
    return true;
  }

  /// 控制设备播放暂停(1) / 恢复(2)（DP 230, type: 4）
  Future<bool> _toggleDevicePauseResume(String audioId) async {
    final bool nextPaused = !_isDevicePaused;
    final int controlVal = nextPaused ? 1 : 2;

    _dispatchingAudioId = audioId;
    notifyListeners();

    bool ok = false;
    try {
      ok = await _deviceRepo
          .sendDeviceCommand(deviceId, [
            {'dpid': FeederThingModel.playControl.dpid, 'type': 4, 'value': controlVal},
          ])
          .timeout(const Duration(seconds: 4), onTimeout: () => false);
    } catch (_) {
      ok = false;
    }

    if (isDisposed) return false;
    _dispatchingAudioId = null;

    if (!ok) {
      setError(_s.operationFailed);
      return false;
    }

    _isDevicePaused = nextPaused;
    if (nextPaused) {
      _pauseDeviceResetTimer();
    } else {
      _resumeDeviceResetTimer();
    }
    notifyListeners();
    return true;
  }

  void _startPolling(String audioId, {bool isDeleteOp = false}) {
    _pollTimers[audioId]?.cancel();
    _pollAttempts[audioId] = 0;
    _pollErrors[audioId] = 0;
    _inFlightPolls.remove(audioId);

    _pollTimers[audioId] = Timer.periodic(_pollInterval, (timer) async {
      if (isDisposed) {
        timer.cancel();
        return;
      }
      // 上一次请求未返回时跳过本轮 tick，防止弱网下并发堆积
      if (_inFlightPolls.contains(audioId)) return;
      _inFlightPolls.add(audioId);

      final attempts = (_pollAttempts[audioId] ?? 0) + 1;
      _pollAttempts[audioId] = attempts;

      try {
        final status = await _repo.fetchSyncStatus(deviceId: deviceId, audioId: audioId);
        if (isDisposed) return;
        _pollErrors[audioId] = 0;

        if (status.deleted || (isDeleteOp && status.isSynced)) {
          _stopPolling(audioId);
          _items = _items.where((e) => e.audioId != audioId).toList();
          if (_devicePlayingAudioId == audioId) {
            _clearDevicePlayState(notify: false);
          }
          notifyListeners();
          return;
        }

        if (!status.isSyncing) {
          _stopPolling(audioId);
          _items = _items
              .map(
                (e) => e.audioId == audioId
                    ? e.copyWith(
                        syncStatus: status.syncStatus,
                        syncError: status.syncError,
                        lastSyncAt: status.lastSyncAt,
                      )
                    : e,
              )
              .toList();
          notifyListeners();
          return;
        }
      } catch (_) {
        final errors = (_pollErrors[audioId] ?? 0) + 1;
        _pollErrors[audioId] = errors;
        // 连续报错 3 次立即熔断停止，避免异常接口持续刷请求
        if (errors >= _maxPollErrors) {
          _stopPolling(audioId);
          return;
        }
      } finally {
        _inFlightPolls.remove(audioId);
      }

      if (attempts >= _maxPollAttempts) {
        _stopPolling(audioId);
        if (!isDisposed) {
          await loadAudios(silent: true);
        }
      }
    });
  }

  void _stopPolling(String audioId) {
    _pollTimers.remove(audioId)?.cancel();
    _pollAttempts.remove(audioId);
    _pollErrors.remove(audioId);
    _inFlightPolls.remove(audioId);
  }
}
