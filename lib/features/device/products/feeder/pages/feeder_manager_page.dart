import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/app_image_preview.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/device/shared/widgets/device_detail_app_bar.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../models/feeder_event_dto.dart';
import '../models/feeder_thing_model.dart';
import '../viewmodels/feeder_viewmodel.dart';
import '../widgets/agora_video_widget.dart';
import '../widgets/feeder_control_board.dart';
import '../widgets/feeder_event_section.dart';
import '../widgets/feeder_event_video_page.dart';
import 'feeder_event_list_page.dart';

class FeederManagerPage extends StatelessWidget {
  final String deviceId;
  const FeederManagerPage({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    return const _FeederManagerView();
  }
}

class _FeederManagerView extends StatefulWidget {
  const _FeederManagerView();

  @override
  State<_FeederManagerView> createState() => _FeederManagerViewState();
}

class _FeederManagerViewState extends State<_FeederManagerView> with RouteAware {
  /// 主控页最多展示最新 3 条事件，避免长列表拉长页面影响实时画面与硬件操控
  static const int _kPreviewEventLimit = 3;

  PageRoute<dynamic>? _subscribedRoute;
  bool _isLivePaused = false;
  String? _openingClipId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        AppRouter.feederRouteObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      AppRouter.feederRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    if (_subscribedRoute != null) {
      AppRouter.feederRouteObserver.unsubscribe(this);
      _subscribedRoute = null;
    }
    super.dispose();
  }

  @override
  void didPushNext() {
    if (!_isLivePaused && mounted) {
      setState(() => _isLivePaused = true);
    }
  }

  @override
  void didPopNext() {
    if (!mounted) return;
    final vm = context.read<FeederViewModel>();
    if (vm.isOnline) {
      unawaited(vm.fetchLiveStreamInfo());
    }
    unawaited(vm.refreshEventsIfStale());
    if (_isLivePaused) {
      setState(() => _isLivePaused = false);
    }
  }

  Future<void> _handleEventTap(BuildContext context, FeederViewModel vm, FeederEventDto event) async {
    if (_openingClipId != null) return;
    final bool mayNeedRefresh =
        event.isUrlExpired ||
        (event.isVideo && (event.playUrl == null || event.playUrl!.isEmpty)) ||
        (event.isImage && event.previewImageUrls.isEmpty);

    FeederEventDto target = event;
    if (mayNeedRefresh) {
      setState(() => _openingClipId = event.clipId);
      try {
        target = await vm.resolveFreshEvent(event);
      } finally {
        if (mounted) setState(() => _openingClipId = null);
      }
      if (!context.mounted) return;
    }

    if (target.isVideo) {
      if (target.playUrl == null || target.playUrl!.isEmpty) {
        context.showAppToast(message: S.of(context)!.eventUrlExpired, type: AppToastType.warning);
        return;
      }
      await FeederEventVideoPage.open(
        context,
        event: target,
        onRefreshEvent: (e, {bool forceRefresh = false}) => vm.resolveFreshEvent(e, forceRefresh: forceRefresh),
      );
      return;
    }

    final urls = target.previewImageUrls;
    if (urls.isEmpty) {
      context.showAppToast(message: S.of(context)!.eventUrlExpired, type: AppToastType.warning);
      return;
    }
    await AppImagePreview.showGallery(context, urls: urls, initialIndex: 0);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.watch<FeederViewModel>();
    final allEvents = vm.events;
    final previewEvents = allEvents.take(_kPreviewEventLimit).toList(growable: false);
    final bool hasMoreThanPreview = allEvents.length > _kPreviewEventLimit || vm.hasMoreEvents;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: DeviceDetailAppBar(
        title: vm.deviceName,
        modelBadge: vm.modelBadge,
        subtitle: 'ID: ${vm.displayId}',
        onSettingTap: () {
          if (vm.deviceId.isNotEmpty) {
            context.push(AppRoutes.feederSettingPath(vm.deviceId));
          }
        },
      ),
      body: SafeArea(
        top: false,
        child: ResponsiveFormContainer(
          maxWidth: 600,
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              await vm.fetchEvents(silent: false);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
              slivers: [
                // ① 实时画面 + ② 硬件控制（工作模式 + 合并开关卡）
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildMediaViewport(vm),
                        const SizedBox(height: 12),
                        const FeederControlBoard(),
                        const SizedBox(height: 12),
                        _buildCombinedSwitchCard(context, s, vm),
                      ],
                    ),
                  ),
                ),

                // ③ 设备事件精简头部（标题 + 加载圈/手动刷新 + 查看全部入口）
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                  sliver: SliverToBoxAdapter(
                    child: FeederEventPreviewHeader(
                      isLoading: vm.isLoadingEvents,
                      totalCount: allEvents.length,
                      onRefresh: () => unawaited(vm.fetchEvents(silent: false)),
                      onViewAll: () => unawaited(FeederEventListPage.open(context, vm)),
                    ),
                  ),
                ),

                // 设备事件预览区（明确加载圈 / 错误 / 空态 / 最多 3 条最新事件）
                if (vm.isLoadingEvents && allEvents.isEmpty)
                  const SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(child: FeederEventLoadingCard()),
                  )
                else if (vm.eventErrorMsg.isNotEmpty && allEvents.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: FeederEventEmptyCard(
                        icon: Icons.cloud_off_rounded,
                        title: vm.eventErrorMsg,
                        actionLabel: s.eventRetry,
                        onAction: () => unawaited(vm.fetchEvents(silent: false)),
                      ),
                    ),
                  )
                else if (previewEvents.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: FeederEventEmptyCard(
                        icon: Icons.photo_camera_outlined,
                        title: s.eventEmptyToday,
                        subtitle: s.eventEmptySubtitle,
                        actionLabel: s.eventViewAll,
                        onAction: () => unawaited(FeederEventListPage.open(context, vm)),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList.separated(
                      itemCount: previewEvents.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (ctx, index) {
                        final item = previewEvents[index];
                        return FeederEventCard(
                          event: item,
                          isOpeningMedia: _openingClipId == item.clipId,
                          onTap: () => unawaited(_handleEventTap(ctx, vm, item)),
                        );
                      },
                    ),
                  ),

                // 超过 3 条时提供明显的「查看全部」跳转入口；保持主控页短小轻快
                SliverToBoxAdapter(
                  child: hasMoreThanPreview
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                          child: SizedBox(
                            height: 42,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                backgroundColor: AppColors.cardBg,
                                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.25)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () => unawaited(FeederEventListPage.open(context, vm)),
                              icon: const Icon(Icons.history_rounded, size: 17),
                              label: Text(
                                s.eventViewAll,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        )
                      : const SizedBox(height: 28),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMediaViewport(FeederViewModel vm) {
    return AppCard(
      borderRadius: 16,
      boxShadow: [
        BoxShadow(color: AppColors.shadow.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 6)),
      ],
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AgoraVideoWidget(
          isOnline: vm.isOnline,
          isPaused: _isLivePaused,
          liveInfo: vm.liveInfo,
          isLoading: vm.isLiveLoading,
          errorMsg: vm.liveErrorMsg,
          onRetry: () => vm.fetchLiveStreamInfo(),
        ),
      ),
    );
  }

  /// 合并「推拉杆」与「童锁保护」为紧凑双行开关卡片，释放首屏空间让「设备事件」自然露出
  Widget _buildCombinedSwitchCard(BuildContext context, S s, FeederViewModel vm) {
    final bool isDispensed = vm.isDoorDispensed;
    final bool canManualControl = vm.currentMode == FeederMode.open;

    return AppCard(
      borderRadius: 20,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.door_sliding_outlined, color: AppColors.primary, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.pushRod,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textMain),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isDispensed ? AppColors.online : AppColors.textDisabled,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isDispensed ? s.pushedOut : s.retracted,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isDispensed ? AppColors.online : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (canManualControl)
                  Switch(
                    value: isDispensed,
                    activeThumbColor: AppColors.primary,
                    onChanged: (_) => vm.toggleFeedSwitch(),
                  )
                else
                  GestureDetector(
                    onTap: () {
                      context.showAppToast(message: s.manualPushOnlyInOpenMode, type: AppToastType.info);
                    },
                    child: Opacity(
                      opacity: 0.42,
                      child: AbsorbPointer(
                        child: Switch(value: isDispensed, activeThumbColor: AppColors.primary, onChanged: (_) {}),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 64, endIndent: 16, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    vm.isChildLock ? Icons.lock_rounded : Icons.lock_open_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.childLockProtection,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textMain),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.childLockSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: vm.isChildLock,
                  activeThumbColor: AppColors.primary,
                  onChanged: (_) => vm.toggleChildLock(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
