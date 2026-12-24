import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import '../models/feeder_event_dto.dart';
import '../models/feeder_thing_model.dart';

/// 喂食器设备事件视频全屏回放页（基于 video_player，支持横竖屏切换、进度拖动与签名过期续期重试）
class FeederEventVideoPage extends StatefulWidget {
  final FeederEventDto initialEvent;
  final Future<FeederEventDto> Function(FeederEventDto event, {bool forceRefresh})? onRefreshEvent;

  const FeederEventVideoPage({super.key, required this.initialEvent, this.onRefreshEvent});

  static Future<void> open(
    BuildContext context, {
    required FeederEventDto event,
    Future<FeederEventDto> Function(FeederEventDto event, {bool forceRefresh})? onRefreshEvent,
  }) async {
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => FeederEventVideoPage(initialEvent: event, onRefreshEvent: onRefreshEvent),
        ),
      );
    } finally {
      // 无论通过返回键还是顶部按钮退出，均兜底恢复竖屏与系统栏
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  @override
  State<FeederEventVideoPage> createState() => _FeederEventVideoPageState();
}

class _FeederEventVideoPageState extends State<FeederEventVideoPage> {
  VideoPlayerController? _controller;
  late FeederEventDto _event;

  bool _isInitializing = true;
  bool _hasError = false;
  bool _showControls = true;
  bool _isMuted = !FeederFeatureFlags.audioEnabled;
  bool _isLandscape = false;
  bool _isDraggingSlider = false;
  double _sliderDragMs = 0;

  Timer? _hideTimer;
  int _initSeq = 0;

  @override
  void initState() {
    super.initState();
    _event = widget.initialEvent;
    unawaited(_initPlayer(forceRefreshUrl: _event.isUrlExpired));
  }

  @override
  void dispose() {
    _initSeq++;
    _hideTimer?.cancel();
    _controller?.removeListener(_onControllerUpdated);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initPlayer({bool forceRefreshUrl = false}) async {
    final int seq = ++_initSeq;
    _hideTimer?.cancel();
    setState(() {
      _isInitializing = true;
      _hasError = false;
    });

    final oldCtrl = _controller;
    _controller = null;
    if (oldCtrl != null) {
      oldCtrl.removeListener(_onControllerUpdated);
      await oldCtrl.dispose();
    }
    if (!mounted || seq != _initSeq) return;

    try {
      if (forceRefreshUrl && widget.onRefreshEvent != null) {
        _event = await widget.onRefreshEvent!(_event, forceRefresh: true);
        if (!mounted || seq != _initSeq) return;
      }

      final url = _event.playUrl?.trim() ?? '';
      final uri = Uri.tryParse(url);
      if (url.isEmpty || uri == null || !uri.hasScheme) {
        throw StateError('Empty or invalid playUrl');
      }

      final ctrl = VideoPlayerController.networkUrl(uri);
      await ctrl.initialize();
      if (!mounted || seq != _initSeq) {
        await ctrl.dispose();
        return;
      }

      final bool effectiveMuted = !FeederFeatureFlags.audioEnabled || _isMuted;
      await ctrl.setVolume(effectiveMuted ? 0.0 : 1.0);
      ctrl.addListener(_onControllerUpdated);
      await ctrl.play();

      setState(() {
        _controller = ctrl;
        _isInitializing = false;
        _showControls = true;
      });
      _restartHideTimer();
    } catch (_) {
      if (!mounted || seq != _initSeq) return;
      setState(() {
        _isInitializing = false;
        _hasError = true;
        _showControls = true;
      });
    }
  }

  void _onControllerUpdated() {
    if (!mounted) return;
    final ctrl = _controller;
    if (ctrl == null) return;
    if (ctrl.value.hasError && !_hasError) {
      setState(() {
        _hasError = true;
        _showControls = true;
      });
      return;
    }
    if (!_isDraggingSlider) {
      setState(() {});
    }
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isPlaying) return;
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _showControls && (_controller?.value.isPlaying ?? false)) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) {
      _restartHideTimer();
    } else {
      _hideTimer?.cancel();
    }
  }

  Future<void> _togglePlayPause() async {
    final ctrl = _controller;
    if (ctrl == null) return;
    final val = ctrl.value;
    if (val.isPlaying) {
      await ctrl.pause();
      _hideTimer?.cancel();
      if (mounted) setState(() => _showControls = true);
    } else {
      if (val.position >= val.duration && val.duration > Duration.zero) {
        await ctrl.seekTo(Duration.zero);
      }
      await ctrl.play();
      _restartHideTimer();
      if (mounted) setState(() {});
    }
  }

  Future<void> _toggleMute() async {
    if (!FeederFeatureFlags.audioEnabled) return;
    final ctrl = _controller;
    final nextMuted = !_isMuted;
    setState(() => _isMuted = nextMuted);
    if (ctrl != null) {
      await ctrl.setVolume(nextMuted ? 0.0 : 1.0);
    }
    _restartHideTimer();
  }

  Future<void> _toggleOrientation() async {
    final nextLandscape = !_isLandscape;
    setState(() => _isLandscape = nextLandscape);
    if (nextLandscape) {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      await SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    } else {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
    _restartHideTimer();
  }

  String _formatDuration(Duration d) {
    final totalSec = d.inSeconds.clamp(0, 35999);
    final min = (totalSec ~/ 60).toString().padLeft(2, '0');
    final sec = (totalSec % 60).toString().padLeft(2, '0');
    return '$min:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final ctrl = _controller;
    final bool isReady = ctrl != null && ctrl.value.isInitialized;
    final bool isPlaying = isReady && ctrl.value.isPlaying;
    final int totalMs = isReady ? ctrl.value.duration.inMilliseconds : (_event.durationMs ?? 0);
    final double currentMs = _isDraggingSlider
        ? _sliderDragMs
        : (isReady ? ctrl.value.position.inMilliseconds.toDouble() : 0.0);
    final double safeMaxMs = totalMs > 0 ? totalMs.toDouble() : 1.0;

    final String headerTitle = _event.isRecognized
        ? _event.title!
        : (_event.type.toLowerCase() == 'motion' ? s.eventTypeMotion : s.eventTypeVideo);

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 视频主体
            if (_isInitializing)
              const Center(child: CircularProgressIndicator(color: AppColors.primary))
            else if (_hasError || !isReady)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Colors.white54, size: 42),
                    const SizedBox(height: 10),
                    Text(s.eventPlayFailed, style: const TextStyle(color: Colors.white70, fontSize: 13.5)),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () => _initPlayer(forceRefreshUrl: true),
                      icon: const Icon(Icons.refresh_rounded, size: 17),
                      label: Text(s.eventRetry, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              )
            else
              Center(
                child: AspectRatio(
                  aspectRatio: ctrl.value.aspectRatio > 0 ? ctrl.value.aspectRatio : 16 / 9,
                  child: VideoPlayer(ctrl),
                ),
              ),

            // 居中播放/暂停按钮
            if (isReady && _showControls && !_hasError)
              Center(
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), shape: BoxShape.circle),
                    child: Icon(
                      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
              ),

            // 顶部导航栏
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                ignoring: !_showControls,
                child: AnimatedOpacity(
                  opacity: _showControls ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 16, 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withValues(alpha: 0.72), Colors.transparent],
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 19),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  headerTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _event.formattedDateTime,
                                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 底部进度条与控制按钮
            if (isReady)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  ignoring: !_showControls,
                  child: AnimatedOpacity(
                    opacity: _showControls ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 180),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black.withValues(alpha: 0.78), Colors.transparent],
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Text(
                                  _formatDuration(Duration(milliseconds: currentMs.round())),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 3,
                                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                                      activeTrackColor: AppColors.primary,
                                      inactiveTrackColor: Colors.white30,
                                      thumbColor: Colors.white,
                                    ),
                                    child: Slider(
                                      value: currentMs.clamp(0.0, safeMaxMs),
                                      min: 0.0,
                                      max: safeMaxMs,
                                      onChangeStart: (v) {
                                        _hideTimer?.cancel();
                                        setState(() {
                                          _isDraggingSlider = true;
                                          _sliderDragMs = v;
                                        });
                                      },
                                      onChanged: (v) => setState(() => _sliderDragMs = v),
                                      onChangeEnd: (v) async {
                                        await ctrl.seekTo(Duration(milliseconds: v.round()));
                                        if (mounted) {
                                          setState(() => _isDraggingSlider = false);
                                          _restartHideTimer();
                                        }
                                      },
                                    ),
                                  ),
                                ),
                                Text(
                                  _formatDuration(Duration(milliseconds: totalMs)),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11.5,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (FeederFeatureFlags.audioEnabled)
                                  IconButton(
                                    onPressed: _toggleMute,
                                    icon: Icon(
                                      _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                      color: Colors.white,
                                      size: 21,
                                    ),
                                  ),
                                IconButton(
                                  onPressed: _toggleOrientation,
                                  icon: Icon(
                                    _isLandscape ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                                    color: Colors.white,
                                    size: 23,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
