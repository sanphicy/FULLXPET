import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';

/// 全站统一全屏大图预览（支持双指缩放、双击放大/还原、多图左右滑动、删除与自定义底部操作）
class AppImagePreview {
  /// 预览单张图片（可选顶部标题与底部操作按钮，如宠物头像「更换头像」）
  static Future<void> showSingle(
    BuildContext context, {
    required String imageUrl,
    String? title,
    String? actionLabel,
    IconData? actionIcon,
    VoidCallback? onAction,
  }) {
    if (imageUrl.trim().isEmpty) return Future.value();
    return _open(
      context,
      urls: [imageUrl],
      initialIndex: 0,
      isSingleMode: true,
      singleTitle: title,
      actionLabel: actionLabel,
      actionIcon: actionIcon,
      onAction: onAction,
    );
  }

  /// 预览多张图片画廊（支持左右滑动切换及可选的删除当前张回调）
  static Future<void> showGallery(
    BuildContext context, {
    required List<String> urls,
    int initialIndex = 0,
    ValueChanged<int>? onDelete,
  }) {
    if (urls.isEmpty) return Future.value();
    return _open(context, urls: urls, initialIndex: initialIndex, isSingleMode: false, onDeletePhoto: onDelete);
  }

  static Future<void> _open(
    BuildContext context, {
    required List<String> urls,
    required int initialIndex,
    required bool isSingleMode,
    String? singleTitle,
    String? actionLabel,
    IconData? actionIcon,
    VoidCallback? onAction,
    ValueChanged<int>? onDeletePhoto,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'app_image_preview',
      barrierColor: Colors.black.withValues(alpha: 0.94),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) => _AppImagePreviewView(
        initialUrls: urls,
        initialIndex: initialIndex,
        isSingleMode: isSingleMode,
        singleTitle: singleTitle,
        actionLabel: actionLabel,
        actionIcon: actionIcon,
        onAction: onAction,
        onDeletePhoto: onDeletePhoto,
      ),
      transitionBuilder: (_, anim, __, child) {
        return FadeTransition(opacity: anim, child: child);
      },
    );
  }
}

class _AppImagePreviewView extends StatefulWidget {
  final List<String> initialUrls;
  final int initialIndex;
  final bool isSingleMode;
  final String? singleTitle;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final ValueChanged<int>? onDeletePhoto;

  const _AppImagePreviewView({
    required this.initialUrls,
    required this.initialIndex,
    required this.isSingleMode,
    this.singleTitle,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.onDeletePhoto,
  });

  @override
  State<_AppImagePreviewView> createState() => _AppImagePreviewViewState();
}

class _AppImagePreviewViewState extends State<_AppImagePreviewView> {
  late final PageController _pageController;
  late List<String> _urls;
  late int _currentIndex;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _urls = List<String>.from(widget.initialUrls);
    _currentIndex = widget.initialIndex.clamp(0, _urls.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleDeleteCurrent() {
    final removeIdx = _currentIndex;
    widget.onDeletePhoto?.call(removeIdx);

    if (_urls.length <= 1) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _urls.removeAt(removeIdx);
      if (_currentIndex >= _urls.length) {
        _currentIndex = _urls.length - 1;
      }
      _isZoomed = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) {
        _pageController.jumpToPage(_currentIndex);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final String? topBadgeText = widget.isSingleMode
        ? (widget.singleTitle != null && widget.singleTitle!.isNotEmpty ? widget.singleTitle : null)
        : '${_currentIndex + 1} / ${_urls.length}';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              physics: _isZoomed ? const NeverScrollableScrollPhysics() : const BouncingScrollPhysics(),
              itemCount: _urls.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                  _isZoomed = false;
                });
              },
              itemBuilder: (_, index) {
                return _ZoomableNetworkImage(
                  key: ValueKey('${_urls[index]}_$index'),
                  url: _urls[index],
                  onSingleTap: () => Navigator.pop(context),
                  onZoomChanged: (zoomed) {
                    if (_isZoomed != zoomed && mounted) {
                      setState(() => _isZoomed = zoomed);
                    }
                  },
                );
              },
            ),
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  if (topBadgeText != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        topBadgeText,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  const Spacer(),
                  if (!widget.isSingleMode && widget.onDeletePhoto != null) ...[
                    IconButton(
                      onPressed: _handleDeleteCurrent,
                      style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.14)),
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 20),
                      tooltip: s.deletePhoto,
                    ),
                    const SizedBox(width: 8),
                  ],
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.14)),
                    icon: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                    tooltip: s.close,
                  ),
                ],
              ),
            ),
            if (widget.isSingleMode && widget.onAction != null && widget.actionLabel != null)
              Positioned(
                left: 24,
                right: 24,
                bottom: 24,
                child: Center(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onAction?.call();
                      },
                      icon: Icon(widget.actionIcon ?? Icons.photo_camera_outlined, size: 18),
                      label: Text(
                        widget.actionLabel!,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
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

/// 单张可双指缩放 + 双击放大/还原的网络图片视图
class _ZoomableNetworkImage extends StatefulWidget {
  final String url;
  final VoidCallback onSingleTap;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomableNetworkImage({super.key, required this.url, required this.onSingleTap, required this.onZoomChanged});

  @override
  State<_ZoomableNetworkImage> createState() => _ZoomableNetworkImageState();
}

class _ZoomableNetworkImageState extends State<_ZoomableNetworkImage> with SingleTickerProviderStateMixin {
  final TransformationController _controller = TransformationController();
  late final AnimationController _animController;
  Animation<Matrix4>? _matrixAnim;
  TapDownDetails? _doubleTapDetails;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 220))
      ..addListener(() {
        if (_matrixAnim != null) {
          _controller.value = _matrixAnim!.value;
        }
      });
  }

  @override
  void dispose() {
    _animController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    final currentScale = _controller.value.getMaxScaleOnAxis();
    final Matrix4 target;
    final bool willZoom;

    if (currentScale > 1.1) {
      target = Matrix4.identity();
      willZoom = false;
    } else {
      const double scale = 2.4;
      final pos = _doubleTapDetails?.localPosition ?? Offset.zero;
      target = Matrix4.identity()
        ..setEntry(0, 0, scale)
        ..setEntry(1, 1, scale)
        ..setEntry(2, 2, 1.0)
        ..setEntry(0, 3, -pos.dx * (scale - 1))
        ..setEntry(1, 3, -pos.dy * (scale - 1));
      willZoom = true;
    }

    _matrixAnim = Matrix4Tween(
      begin: _controller.value,
      end: target,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward(from: 0);
    widget.onZoomChanged(willZoom);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onSingleTap,
      onDoubleTapDown: (details) => _doubleTapDetails = details,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _controller,
        minScale: 1.0,
        maxScale: 4.0,
        onInteractionEnd: (_) {
          final scale = _controller.value.getMaxScaleOnAxis();
          widget.onZoomChanged(scale > 1.05);
        },
        child: Center(
          child: Image.network(
            widget.url,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(color: AppTheme.primaryPurple, strokeWidth: 2.2),
              );
            },
            errorBuilder: (_, __, ___) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 44),
                const SizedBox(height: 8),
                Text(s.imageLoadFailed, style: const TextStyle(color: Colors.white54, fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
