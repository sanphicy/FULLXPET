import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/locator.dart';
import '../viewmodels/feeder_audio_viewmodel.dart';

class FeederAudioRecordSheet extends StatefulWidget {
  final FeederAudioViewModel vm;

  const FeederAudioRecordSheet({super.key, required this.vm});

  static Future<void> show(BuildContext context, FeederAudioViewModel vm) {
    return AppBottomSheet.show<void>(
      context,
      useRootNavigator: true,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      adjustForKeyboard: true,
      builder: (_) => FeederAudioRecordSheet(vm: vm),
    );
  }

  @override
  State<FeederAudioRecordSheet> createState() => _FeederAudioRecordSheetState();
}

class _FeederAudioRecordSheetState extends State<FeederAudioRecordSheet> {
  static const int _minDurationMs = 1000;
  static const int _maxDurationMs = 30000;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _previewPlayer = AudioPlayer();
  final TextEditingController _nameController = TextEditingController();

  bool _isStartingRecording = false;
  bool _isRecording = false;
  bool _isPreviewPlaying = false;
  bool _isSubmitting = false;
  bool _isFileLockedForUpload = false;

  String? _recordedFilePath;
  int _elapsedMs = 0;
  DateTime? _recordStartAt;
  Timer? _tickTimer;
  StreamSubscription<void>? _previewCompleteSub;

  @override
  void initState() {
    super.initState();
    final nextIndex = widget.vm.items.length + 1;
    _nameController.text = locator<LocaleProvider>().l10n.recordingNameAuto(
      nextIndex,
    );
    _previewCompleteSub = _previewPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPreviewPlaying = false);
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _previewCompleteSub?.cancel();
    _previewPlayer.dispose();
    _recorder.dispose();
    _nameController.dispose();
    // 若文件正在上传读取中，延迟至上传 finally 完成后再清理，避免读写竞态
    if (!_isFileLockedForUpload) {
      unawaited(_cleanupTempFile());
    }
    super.dispose();
  }

  Future<void> _cleanupTempFile([String? targetPath]) async {
    final path = targetPath ?? _recordedFilePath;
    if (path == null || path.isEmpty) return;
    if (_isFileLockedForUpload && path == _recordedFilePath) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  Future<void> _startRecording() async {
    if (_isStartingRecording || _isRecording || _isSubmitting) return;
    _isStartingRecording = true;

    try {
      final hasPerm = await _recorder.hasPermission();
      if (!mounted) return;
      if (!hasPerm) {
        context.showAppToast(
          message: S.of(context)!.grantMicPermission,
          type: AppToastType.info,
        );
        return;
      }

      await _stopPreview();
      await _cleanupTempFile();
      if (!mounted) return;

      final tempDir = await getTemporaryDirectory();
      if (!mounted) return;
      final ts = DateTime.now().millisecondsSinceEpoch;
      final path = '${tempDir.path}/feeder_voice_$ts.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: path,
      );

      if (!mounted) {
        try {
          await _recorder.stop();
        } catch (_) {}
        await _cleanupTempFile(path);
        return;
      }

      _recordStartAt = DateTime.now();
      setState(() {
        _isRecording = true;
        _recordedFilePath = null;
        _elapsedMs = 0;
      });

      _tickTimer?.cancel();
      _tickTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (!mounted || !_isRecording || _recordStartAt == null) return;
        final ms = DateTime.now().difference(_recordStartAt!).inMilliseconds;
        if (ms >= _maxDurationMs) {
          _elapsedMs = _maxDurationMs;
          unawaited(_stopRecording(autoReachedLimit: true));
        } else {
          setState(() => _elapsedMs = ms);
        }
      });
    } catch (_) {
      _tickTimer?.cancel();
      if (mounted) {
        setState(() {
          _isRecording = false;
          _elapsedMs = 0;
        });
        context.showAppToast(
          message: S.of(context)!.operationFailed,
          type: AppToastType.error,
        );
      }
    } finally {
      _isStartingRecording = false;
    }
  }

  Future<void> _stopRecording({bool autoReachedLimit = false}) async {
    if (!_isRecording) return;
    _tickTimer?.cancel();

    // 同步退出录音态，防止 30s 自动停止与手动点击并发重入
    final DateTime? startedAt = _recordStartAt;
    _recordStartAt = null;
    if (mounted) {
      setState(() => _isRecording = false);
    } else {
      _isRecording = false;
    }

    String? finalPath;
    try {
      finalPath = await _recorder.stop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _elapsedMs = 0;
          _recordedFilePath = null;
        });
        context.showAppToast(
          message: S.of(context)!.operationFailed,
          type: AppToastType.error,
        );
      }
      return;
    }

    final rawMs = startedAt != null
        ? DateTime.now().difference(startedAt).inMilliseconds
        : _elapsedMs;
    final clampedMs = rawMs.clamp(0, _maxDurationMs);

    if (!mounted) {
      await _cleanupTempFile(finalPath);
      return;
    }

    if (clampedMs < _minDurationMs || finalPath == null || finalPath.isEmpty) {
      setState(() {
        _elapsedMs = 0;
        _recordedFilePath = null;
      });
      await _cleanupTempFile(finalPath);
      if (mounted) {
        context.showAppToast(
          message: S.of(context)!.recordingTooShort,
          type: AppToastType.info,
        );
      }
      return;
    }

    setState(() {
      _elapsedMs = clampedMs;
      _recordedFilePath = finalPath;
    });

    if (autoReachedLimit) {
      context.showAppToast(
        message: S.of(context)!.recordingReachedLimit,
        type: AppToastType.info,
      );
    }
  }

  Future<void> _togglePreview() async {
    final path = _recordedFilePath;
    if (path == null) return;
    if (_isPreviewPlaying) {
      await _stopPreview();
      return;
    }
    try {
      await _previewPlayer.play(DeviceFileSource(path));
      if (mounted) setState(() => _isPreviewPlaying = true);
    } catch (_) {
      if (mounted) {
        context.showAppToast(
          message: S.of(context)!.previewFailed,
          type: AppToastType.error,
        );
      }
    }
  }

  Future<void> _stopPreview() async {
    try {
      await _previewPlayer.stop();
    } catch (_) {}
    if (mounted && _isPreviewPlaying) {
      setState(() => _isPreviewPlaying = false);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || _isRecording || _isStartingRecording) return;
    final path = _recordedFilePath;
    final name = _nameController.text.trim();
    if (path == null || _elapsedMs < _minDurationMs) {
      context.showAppToast(
        message: S.of(context)!.recordFirst,
        type: AppToastType.info,
      );
      return;
    }
    if (name.isEmpty) {
      context.showAppToast(
        message: S.of(context)!.enterRecordingName,
        type: AppToastType.info,
      );
      return;
    }

    await _stopPreview();
    if (!mounted) return;

    _isFileLockedForUpload = true;
    setState(() => _isSubmitting = true);

    bool ok = false;
    try {
      ok = await widget.vm.uploadAndCreateAudio(
        filePath: path,
        durationMs: _elapsedMs.clamp(_minDurationMs, _maxDurationMs),
        name: name,
      );
    } finally {
      _isFileLockedForUpload = false;
      if (!mounted) {
        unawaited(_cleanupTempFile(path));
      }
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (ok) {
      context.showAppToast(
        message: S.of(context)!.uploadedSyncing,
        type: AppToastType.success,
      );
      Navigator.pop(context);
    }
  }

  String _formatMs(int ms) {
    final sec = (ms / 1000).floor().clamp(0, 30);
    return '00:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final bool hasRecorded = _recordedFilePath != null && !_isRecording;
    final bool isBusy = _isRecording || _isStartingRecording || _isSubmitting;

    return PopScope(
      canPop: !isBusy,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.recordCallVoice,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMain,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: isBusy ? null : () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 计时显示
            Text(
              '${_formatMs(_elapsedMs)} / 00:30',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: _isRecording ? AppColors.primary : AppColors.textMain,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _isRecording
                  ? s.recordingInProgress
                  : (hasRecorded ? s.recordingDone : s.recordingHint),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            // 录音 / 试听主操作区
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (hasRecorded) ...[
                  _buildCircleAction(
                    icon: _isPreviewPlaying
                        ? Icons.stop_rounded
                        : Icons.play_arrow_rounded,
                    label: _isPreviewPlaying ? s.stop : s.preview,
                    bgColor: AppColors.primaryLight,
                    iconColor: AppColors.primary,
                    onTap: _isSubmitting ? null : _togglePreview,
                  ),
                  const SizedBox(width: 28),
                ],
                GestureDetector(
                  onTap: (_isSubmitting || _isStartingRecording)
                      ? null
                      : (_isRecording ? _stopRecording : _startRecording),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: _isRecording
                              ? AppColors.dangerBright
                              : AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color:
                                  (_isRecording
                                          ? AppColors.dangerBright
                                          : AppColors.primary)
                                      .withValues(alpha: 0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isRecording
                            ? s.stopRecording
                            : (hasRecorded ? s.rerecord : s.startRecording),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (hasRecorded) ...[
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                enabled: !_isSubmitting,
                maxLength: 20,
                decoration: InputDecoration(
                  labelText: s.recordingName,
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.surfaceGray,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          s.uploadAndSync,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCircleAction({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
