import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/app_image_preview.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import '../models/feeder_event_dto.dart';
import '../viewmodels/feeder_viewmodel.dart';
import '../widgets/feeder_event_section.dart';
import '../widgets/feeder_event_video_page.dart';

/// 独立全屏「设备事件」历史浏览页
/// 特性：顶部吸顶筛选与日期切换栏、加载圈与进度条反馈、无限翻页、下滑一键回到顶部；
///       推入本页时自动触发 RouteAware 暂停主控页实时直播省流，退出时自动恢复主控页今日视图。
class FeederEventListPage extends StatefulWidget {
  const FeederEventListPage({super.key});

  /// 复用喂食器会话的 FeederViewModel 打开独立事件页，0ms 展示已拉取的今日事件
  static Future<void> open(BuildContext context, FeederViewModel vm) async {
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider<FeederViewModel>.value(value: vm, child: const FeederEventListPage()),
        ),
      );
    } finally {
      // 返回主控页时自动恢复为「今天 + 全部」，避免主控页最近 3 条预览串日期
      unawaited(vm.resetEventToTodayView());
    }
  }

  @override
  State<FeederEventListPage> createState() => _FeederEventListPageState();
}

class _FeederEventListPageState extends State<FeederEventListPage> {
  final ScrollController _scrollCtrl = ScrollController();
  bool _showBackToTop = false;
  String? _openingClipId;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;

    // 向下滚动超过 360px 显示「回到顶部」按钮
    final bool shouldShow = pos.pixels > 360;
    if (shouldShow != _showBackToTop && mounted) {
      setState(() => _showBackToTop = shouldShow);
    }

    // 距离底部 220px 自动触发翻页
    if (pos.maxScrollExtent > 0 && pos.pixels >= pos.maxScrollExtent - 220) {
      unawaited(context.read<FeederViewModel>().loadMoreEvents());
    }
  }

  Future<void> _scrollToTop() async {
    if (!_scrollCtrl.hasClients) return;
    await _scrollCtrl.animateTo(0, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  }

  Future<void> _pickEventDate(BuildContext context, FeederViewModel vm) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = vm.eventSelectedDate.isAfter(today) ? today : vm.eventSelectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025, 1, 1),
      lastDate: today,
      helpText: S.of(context)!.selectEventDate,
    );
    if (picked != null && mounted) {
      await vm.selectEventDate(picked);
      if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(0);
    }
  }

  Future<void> _shiftEventDate(FeederViewModel vm, int delta) async {
    await vm.shiftEventDate(delta);
    if (mounted && _scrollCtrl.hasClients) {
      _scrollCtrl.jumpTo(0);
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
    final shownEvents = vm.filteredEvents;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(
        title: s.deviceEvents,
        backgroundColor: AppColors.pageBg,
        foregroundColor: AppColors.textMain,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: vm.isLoadingEvents
                ? const SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                      ),
                    ),
                  )
                : IconButton(
                    onPressed: () => unawaited(vm.fetchEvents(silent: false)),
                    icon: const Icon(Icons.refresh_rounded, size: 21, color: AppColors.textMain),
                  ),
          ),
        ],
      ),
      floatingActionButton: _showBackToTop
          ? FloatingActionButton.small(
              onPressed: _scrollToTop,
              backgroundColor: AppColors.cardBg,
              foregroundColor: AppColors.primary,
              elevation: 3,
              shape: CircleBorder(side: BorderSide(color: AppColors.primary.withValues(alpha: 0.2))),
              child: const Icon(Icons.arrow_upward_rounded, size: 20),
            )
          : null,
      body: SafeArea(
        top: false,
        child: ResponsiveFormContainer(
          maxWidth: 600,
          child: Column(
            children: [
              // 顶部固定吸顶操作栏（筛选胶囊 + 按天日期切换），翻看历史时不随列表滚走
              Container(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                decoration: const BoxDecoration(
                  color: AppColors.pageBg,
                  border: Border(bottom: BorderSide(color: AppColors.divider)),
                ),
                child: FeederEventHeader(
                  selectedDate: vm.eventSelectedDate,
                  isToday: vm.isEventDateToday,
                  canGoNext: vm.canGoNextEventDate,
                  filter: vm.eventFilter,
                  totalCount: allEvents.length,
                  recognizedCount: vm.recognizedEventCount,
                  showTitle: false,
                  onShiftDate: (delta) => unawaited(_shiftEventDate(vm, delta)),
                  onPickDate: () => unawaited(_pickEventDate(context, vm)),
                  onFilterChanged: (next) {
                    vm.setEventFilter(next);
                    if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(0);
                  },
                ),
              ),

              // 列表已有数据但正在刷新时，顶部显示细进度条明确反馈加载状态
              if (vm.isLoadingEvents && allEvents.isNotEmpty)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.primary,
                  backgroundColor: AppColors.primaryLight,
                ),

              // 事件列表主体
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    await vm.fetchEvents(silent: false);
                  },
                  child: _buildListBody(context, s, vm, allEvents, shownEvents),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListBody(
    BuildContext context,
    S s,
    FeederViewModel vm,
    List<FeederEventDto> allEvents,
    List<FeederEventDto> shownEvents,
  ) {
    if (vm.isLoadingEvents && allEvents.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: const [FeederEventLoadingCard()],
      );
    }

    if (vm.eventErrorMsg.isNotEmpty && allEvents.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          FeederEventEmptyCard(
            icon: Icons.cloud_off_rounded,
            title: vm.eventErrorMsg,
            actionLabel: s.eventRetry,
            onAction: () => unawaited(vm.fetchEvents(silent: false)),
          ),
        ],
      );
    }

    if (shownEvents.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          FeederEventEmptyCard(
            icon: Icons.photo_camera_outlined,
            title: vm.eventFilter == FeederEventFilter.recognized
                ? s.eventEmptyRecognized
                : (vm.isEventDateToday ? s.eventEmptyToday : s.eventEmptyDate),
            subtitle: vm.eventFilter == FeederEventFilter.all ? s.eventEmptySubtitle : null,
            actionLabel: (vm.eventFilter == FeederEventFilter.recognized && vm.hasMoreEvents) ? s.loadMore : null,
            onAction: (vm.eventFilter == FeederEventFilter.recognized && vm.hasMoreEvents)
                ? () => unawaited(vm.loadMoreEvents())
                : null,
          ),
        ],
      );
    }

    return CustomScrollView(
      controller: _scrollCtrl,
      physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverList.separated(
            itemCount: shownEvents.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, index) {
              final item = shownEvents[index];
              return FeederEventCard(
                event: item,
                isOpeningMedia: _openingClipId == item.clipId,
                onTap: () => unawaited(_handleEventTap(ctx, vm, item)),
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: FeederEventFooter(
            isLoadingMore: vm.isLoadingMoreEvents,
            hasMore: vm.hasMoreEvents,
            hasItems: shownEvents.isNotEmpty,
            onLoadMore: () => unawaited(vm.loadMoreEvents()),
          ),
        ),
      ],
    );
  }
}
