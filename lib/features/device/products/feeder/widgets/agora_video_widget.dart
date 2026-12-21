import 'dart:async';
import 'dart:io';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/features/device/models/feeder_live_info.dart';

/// 共享给横屏全屏浮层的实时视频快照（复用同一个 RtcEngine，零重连闪屏）
class _AgoraLiveState {
  final RtcEngine? engine;
  final int? remoteUid;
  final String channel;
  final bool isOnline;
  final bool isLoading;
  final bool isMuted;
  final bool isTakingSnapshot;
  final bool showShutterFlash;
  final String errorTip;

  const _AgoraLiveState({
    required this.engine,
    required this.remoteUid,
    required this.channel,
    required this.isOnline,
    required this.isLoading,
    required this.isMuted,
    required this.isTakingSnapshot,
    required this.showShutterFlash,
    required this.errorTip,
  });

  bool get isReady => isOnline && engine != null && remoteUid != null;
}

class AgoraVideoWidget extends StatefulWidget {
  final bool isOnline;
  final bool isPaused;
  final FeederLiveInfo? liveInfo;
  final bool isLoading;
  final String errorMsg;
  final VoidCallback? onRetry;

  const AgoraVideoWidget({
    super.key,
    required this.isOnline,
    this.isPaused = false,
    required this.liveInfo,
    this.isLoading = false,
    this.errorMsg = '',
    this.onRetry,
  });

  @override
  State<AgoraVideoWidget> createState() => _AgoraVideoWidgetState();
}

class _AgoraVideoWidgetState extends State<AgoraVideoWidget> with WidgetsBindingObserver {
  /// 视频离线静默底色（深色播放器专用）
  static const Color _offlineSurfaceBg = Color(0xFF1C1D24);

  RtcEngine? _engine;
  int? _remoteUid;
  String _currentChannel = '';

  /// 串行互斥队列：保证声网原生单实例的创建、进房、离房、销毁绝不并发重入
  Future<void> _opChain = Future.value();
  int _initSeq = 0;
  bool _isDisposed = false;
  bool _isInitializing = false;
  bool _isAppInBackground = false;
  String _engineError = '';

  // 端侧快捷操作状态
  bool _isMuted = false;
  bool _isTakingSnapshot = false;
  bool _showShutterFlash = false;
  bool _isFullscreen = false;
  Timer? _snapshotTimeoutTimer;
  late final ValueNotifier<_AgoraLiveState> _liveStateNotifier;

  /// 综合暂停态：路由被遮挡或 App 切入后台/锁屏均视为暂停并释放引擎
  bool get _isEffectivelyPaused => widget.isPaused || _isAppInBackground;

  @override
  void initState() {
    super.initState();
    _liveStateNotifier = ValueNotifier(_buildLiveSnapshot());
    WidgetsBinding.instance.addObserver(this);
    if (widget.isOnline &&
        !_isEffectivelyPaused &&
        !widget.isLoading &&
        widget.liveInfo != null &&
        widget.liveInfo!.isValid) {
      _scheduleInit(widget.liveInfo!);
    }
  }

  _AgoraLiveState _buildLiveSnapshot() {
    final tip = _engineError.isNotEmpty ? _engineError : widget.errorMsg;
    return _AgoraLiveState(
      engine: _engine,
      remoteUid: _remoteUid,
      channel: _currentChannel,
      isOnline: widget.isOnline,
      isLoading: widget.isLoading || _isInitializing,
      isMuted: _isMuted,
      isTakingSnapshot: _isTakingSnapshot,
      showShutterFlash: _showShutterFlash,
      errorTip: tip,
    );
  }

  void _emitLiveState() {
    if (_isDisposed) return;
    _liveStateNotifier.value = _buildLiveSnapshot();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (!_isAppInBackground) {
        _isAppInBackground = true;
        if (_engine != null || _isInitializing || _engineError.isNotEmpty || _remoteUid != null) {
          _scheduleRelease();
        }
        if (mounted) setState(() {});
        _emitLiveState();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_isAppInBackground) {
        _isAppInBackground = false;
        if (mounted) setState(() {});
        _emitLiveState();
        if (widget.isOnline && !widget.isPaused && !widget.isLoading) {
          if (widget.onRetry != null) {
            // 回到前台重新拉取最新直播凭证，避免长时间后台导致 Token 过期
            widget.onRetry!.call();
          } else if (widget.liveInfo != null && widget.liveInfo!.isValid && _engine == null && !_isInitializing) {
            _scheduleInit(widget.liveInfo!);
          }
        }
      }
    }
  }

  @override
  void didUpdateWidget(covariant AgoraVideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) _emitLiveState();
    });

    if (!widget.isOnline || _isEffectivelyPaused) {
      if (_engine != null || _isInitializing || _engineError.isNotEmpty || _remoteUid != null) {
        _scheduleRelease();
      }
      return;
    }

    // 正在拉取最新直播参数时等待返回，避免先用旧凭证建连再触发二次重连
    if (widget.isLoading) {
      return;
    }

    final newInfo = widget.liveInfo;
    if (newInfo == null || !newInfo.isValid) {
      if (_engine != null || _isInitializing || _remoteUid != null) {
        _scheduleRelease();
      }
      return;
    }

    final bool paramsChanged =
        newInfo.token != oldWidget.liveInfo?.token ||
        newInfo.channelName != oldWidget.liveInfo?.channelName ||
        newInfo.uid != oldWidget.liveInfo?.uid;
    final bool recoveredActive = (!oldWidget.isOnline || oldWidget.isPaused) && _engine == null && !_isInitializing;
    final bool retriedSameToken = oldWidget.isLoading && !widget.isLoading && _engine == null && !_isInitializing;

    if (paramsChanged || recoveredActive || retriedSameToken) {
      _scheduleInit(newInfo);
    }
  }

  Future<void> _enqueue(Future<void> Function() task) {
    final next = _opChain.then((_) => task()).catchError((Object e) {
      debugPrint('===== 声网任务队列异常: $e =====');
    });
    _opChain = next;
    return next;
  }

  void _scheduleInit(FeederLiveInfo info) {
    final int seq = ++_initSeq;
    _isInitializing = true;
    _engineError = '';
    _remoteUid = null;
    _emitLiveState();
    unawaited(_enqueue(() => _initAgoraInternal(info, seq)));
  }

  void _scheduleRelease() {
    _initSeq++;
    _isInitializing = false;
    _engineError = '';
    _remoteUid = null;
    _isTakingSnapshot = false;
    _snapshotTimeoutTimer?.cancel();
    _emitLiveState();
    unawaited(_enqueue(_releaseEngineInternal));
  }

  Future<void> _initAgoraInternal(FeederLiveInfo info, int seq) async {
    await _releaseEngineInternal();
    if (_isDisposed || !mounted || seq != _initSeq || !widget.isOnline || _isEffectivelyPaused) return;

    final String targetChannel = info.channelName;
    RtcEngine? createdEngine;
    bool hasJoined = false;

    try {
      createdEngine = createAgoraRtcEngine();
      await createdEngine.initialize(
        RtcEngineContext(appId: info.appId, channelProfile: ChannelProfileType.channelProfileLiveBroadcasting),
      );

      if (_isDisposed || !mounted || seq != _initSeq || !widget.isOnline || _isEffectivelyPaused) {
        await _disposeTempEngine(createdEngine, joined: false);
        return;
      }

      createdEngine.registerEventHandler(
        RtcEngineEventHandler(
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            if (connection.channelId != targetChannel) return;
            debugPrint('===== 收到远端用户加入: $remoteUid (channel: ${connection.channelId}) =====');
          },
          // 校验频道 ID，并仅当远端真正推送/解码视频流时绑定画面，避免多端同看误绑到其他手机
          onRemoteVideoStateChanged:
              (
                RtcConnection connection,
                int remoteUid,
                RemoteVideoState state,
                RemoteVideoStateReason reason,
                int elapsed,
              ) {
                if (connection.channelId != targetChannel) return;
                if (state == RemoteVideoState.remoteVideoStateStarting ||
                    state == RemoteVideoState.remoteVideoStateDecoding) {
                  if (!_isDisposed && mounted && seq == _initSeq && _remoteUid == null) {
                    debugPrint('===== 绑定远端视频流 UID: $remoteUid ($state) =====');
                    setState(() => _remoteUid = remoteUid);
                    _emitLiveState();
                  }
                }
              },
          onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
            if (connection.channelId != targetChannel) return;
            debugPrint('===== 远端用户离线: $remoteUid (channel: ${connection.channelId}) =====');
            if (!_isDisposed && mounted && seq == _initSeq && _remoteUid == remoteUid) {
              setState(() => _remoteUid = null);
              _emitLiveState();
            }
          },
          onSnapshotTaken: (RtcConnection connection, int uid, String filePath, int width, int height, int errCode) {
            if (connection.channelId != targetChannel) return;
            unawaited(_handleSnapshotTaken(filePath, errCode));
          },
          onError: (ErrorCodeType err, String msg) {
            debugPrint('===== 声网回调异常: $err, $msg =====');
          },
        ),
      );

      // 开启视频模块接收远端画面，关闭手机本地摄像头与麦克风采集
      await createdEngine.enableVideo();
      await createdEngine.enableLocalVideo(false);
      await createdEngine.enableLocalAudio(false);

      // 通过 ChannelMediaOptions 统一指定 Broadcaster 角色（触发设备端唤醒推流）且禁止发布本地流
      await createdEngine.joinChannel(
        token: info.token,
        channelId: targetChannel,
        uid: info.uid,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishCameraTrack: false,
          publishMicrophoneTrack: false,
          autoSubscribeVideo: true,
          autoSubscribeAudio: true,
        ),
      );
      hasJoined = true;

      if (_isMuted) {
        await createdEngine.muteAllRemoteAudioStreams(true);
      }

      if (_isDisposed || !mounted || seq != _initSeq || !widget.isOnline || _isEffectivelyPaused) {
        await _disposeTempEngine(createdEngine, joined: true);
        return;
      }

      setState(() {
        _engine = createdEngine;
        _currentChannel = targetChannel;
        _isInitializing = false;
      });
      _emitLiveState();
    } catch (e) {
      debugPrint('===== 声网初始化失败: $e =====');
      if (createdEngine != null) {
        await _disposeTempEngine(createdEngine, joined: hasJoined);
      }
      if (!_isDisposed && mounted && seq == _initSeq) {
        setState(() {
          _isInitializing = false;
          _engineError = S.of(context)!.videoConnectFailed;
        });
        _emitLiveState();
      }
    }
  }

  Future<void> _disposeTempEngine(RtcEngine engine, {required bool joined}) async {
    if (joined) {
      try {
        await engine.leaveChannel();
      } catch (_) {}
    }
    try {
      await engine.release();
    } catch (_) {}
  }

  Future<void> _releaseEngineInternal() async {
    final engine = _engine;
    _engine = null;
    _currentChannel = '';
    if (_remoteUid != null) {
      if (!_isDisposed && mounted) {
        setState(() => _remoteUid = null);
      } else {
        _remoteUid = null;
      }
    }
    _emitLiveState();
    if (engine != null) {
      await _disposeTempEngine(engine, joined: true);
    }
  }

  Future<void> _toggleMute() async {
    final engine = _engine;
    if (engine == null) return;
    final nextMuted = !_isMuted;
    try {
      await engine.muteAllRemoteAudioStreams(nextMuted);
      if (mounted) {
        setState(() => _isMuted = nextMuted);
        _emitLiveState();
      }
    } catch (e) {
      debugPrint('===== 切换静音失败: $e =====');
    }
  }

  Future<void> _takeSnapshot() async {
    final engine = _engine;
    final remoteUid = _remoteUid;
    if (engine == null || remoteUid == null || _isTakingSnapshot) return;

    try {
      final hasAccess = await Gal.hasAccess(toAlbum: false);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: false);
        if (!granted) {
          if (mounted) {
            context.showAppToast(message: S.of(context)!.grantAlbumPermission, type: AppToastType.info);
          }
          return;
        }
      }

      final tempDir = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${tempDir.path}/feeder_snap_$ts.jpg';

      if (mounted) {
        setState(() {
          _isTakingSnapshot = true;
          _showShutterFlash = true;
        });
        _emitLiveState();
      }
      Future.delayed(const Duration(milliseconds: 140), () {
        if (mounted) {
          setState(() => _showShutterFlash = false);
          _emitLiveState();
        }
      });

      _snapshotTimeoutTimer?.cancel();
      _snapshotTimeoutTimer = Timer(const Duration(seconds: 5), () {
        if (!_isDisposed && mounted && _isTakingSnapshot) {
          setState(() => _isTakingSnapshot = false);
          _emitLiveState();
          context.showAppToast(message: S.of(context)!.screenshotTimeout, type: AppToastType.error);
        }
      });

      await engine.takeSnapshot(uid: remoteUid, filePath: filePath);
    } catch (e) {
      _snapshotTimeoutTimer?.cancel();
      if (mounted) {
        setState(() => _isTakingSnapshot = false);
        _emitLiveState();
        context.showAppToast(message: S.of(context)!.screenshotFailed, type: AppToastType.error);
      }
    }
  }

  Future<void> _handleSnapshotTaken(String filePath, int errCode) async {
    _snapshotTimeoutTimer?.cancel();
    if (_isDisposed) return;

    if (errCode != 0 || filePath.isEmpty) {
      if (mounted) {
        setState(() => _isTakingSnapshot = false);
        _emitLiveState();
        context.showAppToast(message: S.of(context)!.screenshotFailedCode(errCode), type: AppToastType.error);
      }
      return;
    }

    try {
      await Gal.putImage(filePath);
      if (mounted) {
        context.showAppToast(message: S.of(context)!.screenshotSaved, type: AppToastType.success);
      }
    } catch (e) {
      if (mounted) {
        context.showAppToast(message: S.of(context)!.saveAlbumFailed, type: AppToastType.error);
      }
    } finally {
      try {
        final file = File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
      if (mounted) {
        setState(() => _isTakingSnapshot = false);
        _emitLiveState();
      }
    }
  }

  /// 打开横屏全屏直播浮层（采用 PopupRoute，不触发 RouteAware.didPushNext，零断流重连）
  Future<void> _openFullscreen() async {
    if (_isFullscreen || _engine == null || _remoteUid == null) return;
    setState(() => _isFullscreen = true);
    _emitLiveState();

    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    if (!mounted) return;

    try {
      await showGeneralDialog<void>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: false,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (_, __, ___) => _FullscreenLiveView(
          stateListenable: _liveStateNotifier,
          onToggleMute: _toggleMute,
          onTakeSnapshot: _takeSnapshot,
          onRetry: widget.onRetry,
        ),
        transitionBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      );
    } finally {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      if (mounted) {
        setState(() => _isFullscreen = false);
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _initSeq++;
    WidgetsBinding.instance.removeObserver(this);
    _snapshotTimeoutTimer?.cancel();
    if (_isFullscreen) {
      unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
      unawaited(SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));
    }
    _liveStateNotifier.dispose();
    unawaited(_enqueue(_releaseEngineInternal));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final bool isStreamReady = widget.isOnline && !_isEffectivelyPaused && _engine != null && _remoteUid != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(aspectRatio: 16 / 10, child: _buildVideoSurface(s)),
        _buildActionBar(s, isStreamReady),
      ],
    );
  }

  Widget _buildVideoSurface(S s) {
    // 1. 设备离线：不拉流，显示深灰静默离线态
    if (!widget.isOnline) {
      return Container(
        color: _offlineSurfaceBg,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.07), shape: BoxShape.circle),
                child: const Icon(Icons.videocam_off_rounded, color: Colors.white54, size: 22),
              ),
              const SizedBox(height: 10),
              Text(s.deviceOffline, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),
      );
    }

    // 2. 离开管理页或切入后台暂停态：静默黑底，避免转场/切前台闪现错误文案
    if (_isEffectivelyPaused) {
      return Container(color: Colors.black);
    }

    // 3. 视频准备中 / 初始化中
    if (widget.isLoading || _isInitializing) {
      return Container(
        color: Colors.black,
        child: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    // 4. 视频连接或加载失败
    if (_engineError.isNotEmpty || widget.liveInfo == null || !widget.liveInfo!.isValid || _engine == null) {
      final tip = _engineError.isNotEmpty
          ? _engineError
          : (widget.errorMsg.isNotEmpty ? widget.errorMsg : s.liveFetchFailed);
      return Container(
        color: Colors.black,
        child: Center(
          child: GestureDetector(
            onTap: widget.onRetry,
            child: Text(s.tapRetry(tip), style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ),
        ),
      );
    }

    // 5. 正常播放；全屏开启时卸载内联 AgoraVideoView，避免 Android 同 UID 双 SurfaceView 黑屏
    return Container(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_isFullscreen)
            const Center(child: Icon(Icons.fullscreen_rounded, color: Colors.white38, size: 32))
          else if (_remoteUid != null)
            AgoraVideoView(
              controller: VideoViewController.remote(
                rtcEngine: _engine!,
                canvas: VideoCanvas(uid: _remoteUid),
                connection: RtcConnection(channelId: _currentChannel),
              ),
            )
          else
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),

          // 右下角快捷全屏按钮
          if (!_isFullscreen && _remoteUid != null)
            Positioned(
              right: 10,
              bottom: 10,
              child: GestureDetector(
                onTap: _openFullscreen,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.fullscreen_rounded, color: Colors.white, size: 20),
                ),
              ),
            ),

          // 快门闪光反馈层
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _showShutterFlash ? 0.55 : 0.0,
              duration: const Duration(milliseconds: 120),
              child: Container(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  /// 视频下方一体式纯白快捷条（静音 / 截图 / 全屏）
  Widget _buildActionBar(S s, bool enabled) {
    return Container(
      color: AppColors.cardBg,
      height: 50,
      child: Row(
        children: [
          Expanded(
            child: _buildActionItem(
              icon: _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              label: _isMuted ? s.muted : s.sound,
              enabled: enabled,
              active: _isMuted,
              onTap: _toggleMute,
            ),
          ),
          Container(width: 1, height: 20, color: AppColors.divider),
          Expanded(
            child: _buildActionItem(
              icon: Icons.camera_alt_outlined,
              label: s.screenshot,
              enabled: enabled && !_isTakingSnapshot,
              loading: _isTakingSnapshot,
              onTap: _takeSnapshot,
            ),
          ),
          Container(width: 1, height: 20, color: AppColors.divider),
          Expanded(
            child: _buildActionItem(
              icon: Icons.fullscreen_rounded,
              label: s.fullscreen,
              enabled: enabled,
              onTap: _openFullscreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
    bool active = false,
    bool loading = false,
  }) {
    final Color color = !enabled ? AppColors.textDisabled : (active ? AppColors.primary : AppColors.textMain);

    return InkWell(
      onTap: enabled ? onTap : null,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 1.8, color: AppColors.primary),
                )
              else
                Icon(icon, size: 18, color: color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.w700 : FontWeight.w600, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 横屏全屏实时视频浮层（直接挂载外层 RtcEngine，renderModeFit 完整呈现原画面比例）
class _FullscreenLiveView extends StatefulWidget {
  final ValueListenable<_AgoraLiveState> stateListenable;
  final Future<void> Function() onToggleMute;
  final Future<void> Function() onTakeSnapshot;
  final VoidCallback? onRetry;

  const _FullscreenLiveView({
    required this.stateListenable,
    required this.onToggleMute,
    required this.onTakeSnapshot,
    this.onRetry,
  });

  @override
  State<_FullscreenLiveView> createState() => _FullscreenLiveViewState();
}

class _FullscreenLiveViewState extends State<_FullscreenLiveView> {
  bool _showControls = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _restartHideTimer();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _showControls) {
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

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: ValueListenableBuilder<_AgoraLiveState>(
        valueListenable: widget.stateListenable,
        builder: (context, live, _) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggleControls,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (!live.isOnline)
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.videocam_off_rounded, color: Colors.white54, size: 36),
                        const SizedBox(height: 10),
                        Text(s.deviceOffline, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  )
                else if (live.isLoading)
                  const Center(child: CircularProgressIndicator(color: AppColors.primary))
                else if (live.isReady)
                  SizedBox.expand(
                    child: AgoraVideoView(
                      controller: VideoViewController.remote(
                        rtcEngine: live.engine!,
                        canvas: VideoCanvas(uid: live.remoteUid, renderMode: RenderModeType.renderModeFit),
                        connection: RtcConnection(channelId: live.channel),
                      ),
                    ),
                  )
                else
                  Center(
                    child: GestureDetector(
                      onTap: widget.onRetry,
                      child: Text(
                        s.tapRetry(live.errorTip.isNotEmpty ? live.errorTip : s.liveFetchFailed),
                        style: const TextStyle(color: Colors.white70, fontSize: 13.5),
                      ),
                    ),
                  ),

                // 快门闪光
                IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: live.showShutterFlash ? 0.55 : 0.0,
                    duration: const Duration(milliseconds: 120),
                    child: Container(color: Colors.white),
                  ),
                ),

                // 顶部返回条
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    ignoring: !_showControls,
                    child: AnimatedOpacity(
                      opacity: _showControls ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black.withValues(alpha: 0.65), Colors.transparent],
                          ),
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () => Navigator.of(context).pop(),
                                style: IconButton.styleFrom(backgroundColor: Colors.black38),
                                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 底部快捷控制栏（声音 / 截图 / 退出全屏）
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    ignoring: !_showControls,
                    child: AnimatedOpacity(
                      opacity: _showControls ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildOverlayBtn(
                                icon: live.isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                label: live.isMuted ? s.muted : s.sound,
                                enabled: live.isReady,
                                onTap: () {
                                  _restartHideTimer();
                                  widget.onToggleMute();
                                },
                              ),
                              const SizedBox(width: 24),
                              _buildOverlayBtn(
                                icon: Icons.camera_alt_outlined,
                                label: s.screenshot,
                                enabled: live.isReady && !live.isTakingSnapshot,
                                loading: live.isTakingSnapshot,
                                onTap: () {
                                  _restartHideTimer();
                                  widget.onTakeSnapshot();
                                },
                              ),
                              const SizedBox(width: 24),
                              _buildOverlayBtn(
                                icon: Icons.fullscreen_exit_rounded,
                                label: s.exitFullscreen,
                                enabled: true,
                                onTap: () => Navigator.of(context).pop(),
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
          );
        },
      ),
    );
  }

  Widget _buildOverlayBtn({
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
    bool loading = false,
  }) {
    final Color fg = enabled ? Colors.white : Colors.white38;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 1.8, color: Colors.white),
              )
            else
              Icon(icon, size: 18, color: fg),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
