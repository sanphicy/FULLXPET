import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/locator.dart';
import '../models/feeder_audio_dto.dart';
import '../repositories/feeder_audio_repository.dart';

class FeederAudioViewModel extends BaseProvider {
  final String deviceId;
  final FeederAudioRepository _repo = locator<FeederAudioRepository>();
  final AudioPlayer _player = AudioPlayer();

  List<FeederAudioItemDto> _items = [];
  List<FeederAudioItemDto> get items => List.unmodifiable(_items);

  String? _playingAudioId;
  String? get playingAudioId => _playingAudioId;

  bool _isUploading = false;
  bool get isUploading => _isUploading;

  final Map<String, Timer> _pollTimers = {};
  final Map<String, int> _pollAttempts = {};
  StreamSubscription<void>? _playerCompleteSub;

  static const int _maxPollAttempts = 15;
  static const Duration _pollInterval = Duration(seconds: 2);

  FeederAudioViewModel({required this.deviceId}) {
    _playerCompleteSub = _player.onPlayerComplete.listen((_) {
      if (!isDisposed && _playingAudioId != null) {
        _playingAudioId = null;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    for (final timer in _pollTimers.values) {
      timer.cancel();
    }
    _pollTimers.clear();
    _playerCompleteSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> loadAudios({bool silent = false}) async {
    if (!silent) setLoading(true);
    clearError();
    try {
      final list = await _repo.fetchAudioList(deviceId);
      if (isDisposed) return;
      _items = list;
      for (final item in _items) {
        if (item.isSyncing) {
          _startPolling(item.audioId);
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
  Future<bool> uploadAndCreateAudio({
    required String filePath,
    required int durationMs,
    required String name,
  }) async {
    if (_isUploading) return false;
    _isUploading = true;
    clearError();
    notifyListeners();

    try {
      final uploaded = await _repo.uploadAudioFile(
        deviceId: deviceId,
        filePath: filePath,
        durationMs: durationMs,
      );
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
      final confirmedName = await _repo.renameAudio(
        deviceId: deviceId,
        audioId: audioId,
        newName: trimmed,
      );
      if (isDisposed) return false;
      _items = _items
          .map(
            (e) => e.audioId == audioId ? e.copyWith(name: confirmedName) : e,
          )
          .toList();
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
    try {
      await _repo.deleteAudio(deviceId: deviceId, audioId: audioId);
      if (isDisposed) return false;
      _items = _items
          .map(
            (e) => e.audioId == audioId ? e.copyWith(syncStatus: 'syncing') : e,
          )
          .toList();
      notifyListeners();
      _startPolling(audioId, isDeleteOp: true);
      return true;
    } catch (e) {
      if (!isDisposed) setError(ApiException.from(e).message);
      return false;
    }
  }

  /// 试听 / 停止播放云端音频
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
    } catch (e) {
      _playingAudioId = null;
      setError(locator<LocaleProvider>().l10n.audioPlayFailed);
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

  void _startPolling(String audioId, {bool isDeleteOp = false}) {
    _pollTimers[audioId]?.cancel();
    _pollAttempts[audioId] = 0;

    _pollTimers[audioId] = Timer.periodic(_pollInterval, (timer) async {
      if (isDisposed) {
        timer.cancel();
        return;
      }
      final attempts = (_pollAttempts[audioId] ?? 0) + 1;
      _pollAttempts[audioId] = attempts;

      try {
        final status = await _repo.fetchSyncStatus(
          deviceId: deviceId,
          audioId: audioId,
        );
        if (isDisposed) return;

        if (status.deleted || (isDeleteOp && status.isSynced)) {
          _stopPolling(audioId);
          _items = _items.where((e) => e.audioId != audioId).toList();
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
      } catch (_) {}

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
  }
}
