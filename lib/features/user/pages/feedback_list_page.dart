import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/app_status_view.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/locator.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../models/feedback_dto.dart';
import '../repositories/feedback_repository.dart';

class FeedbackListPage extends StatefulWidget {
  const FeedbackListPage({super.key});

  @override
  State<FeedbackListPage> createState() => _FeedbackListPageState();
}

class _FeedbackListPageState extends State<FeedbackListPage> {
  static const int _initialPage = 0;
  static const int _pageSize = 20;
  static const double _scrollToTopThreshold = 300;

  final FeedbackRepository _repo = locator<FeedbackRepository>();
  final ScrollController _scrollController = ScrollController();
  final List<FeedbackItemDto> _items = [];

  FeedbackStatus? _selectedStatus;
  bool _showBackToTop = false;
  int _currentPage = _initialPage;
  int _total = 0;
  bool _hasMore = false;
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadPage(reset: true);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final shouldShow = _scrollController.offset > _scrollToTopThreshold;
    if (shouldShow != _showBackToTop) {
      setState(() => _showBackToTop = shouldShow);
    }
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
  }

  void _selectStatus(FeedbackStatus? status) {
    if (_selectedStatus == status) return;
    setState(() => _selectedStatus = status);
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.jumpTo(0);
    }
  }

  List<FeedbackItemDto> get _visibleItems {
    if (_selectedStatus == null) return _items;
    return _items.where((e) => e.feedbackStatus == _selectedStatus).toList();
  }

  Future<void> _loadPage({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isInitialLoading = true;
        _errorMsg = '';
      });
    } else {
      if (_isLoadingMore || !_hasMore) return;
      setState(() => _isLoadingMore = true);
    }

    final targetPage = reset ? _initialPage : _currentPage + 1;

    try {
      final result = await _repo.getMyFeedbacks(page: targetPage, size: _pageSize);
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(result.items);
        _currentPage = result.page;
        _total = result.total;
        _hasMore = result.items.isNotEmpty && _items.length < _total;
        _isInitialLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = ApiException.from(e).message;
      setState(() {
        _isInitialLoading = false;
        _isLoadingMore = false;
        if (reset) _errorMsg = msg;
      });
      if (!reset) {
        context.showAppToast(message: msg, type: AppToastType.error);
      }
    }
  }

  Color _statusColor(FeedbackStatus status) {
    switch (status) {
      case FeedbackStatus.resolved:
        return AppColors.success;
      case FeedbackStatus.processing:
        return AppColors.primary;
      case FeedbackStatus.closed:
        return AppColors.textHint;
      case FeedbackStatus.pending:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(title: s.feedbackRecords, backgroundColor: Colors.transparent),
      floatingActionButton: _showBackToTop
          ? FloatingActionButton.small(
              heroTag: 'feedback_back_to_top',
              backgroundColor: AppColors.cardBg,
              foregroundColor: AppColors.primary,
              elevation: 3,
              onPressed: _scrollToTop,
              child: const Icon(Icons.vertical_align_top_rounded, size: 20),
            )
          : null,
      body: SafeArea(child: ResponsiveFormContainer(maxWidth: 600, child: _buildBody(s))),
    );
  }

  Widget _buildBody(S s) {
    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_errorMsg.isNotEmpty && _items.isEmpty) {
      return AppStatusView(
        icon: Icons.cloud_off_rounded,
        iconSize: 52,
        message: _errorMsg,
        actionLabel: s.reload,
        actionStyle: AppStatusActionStyle.outlined,
        onAction: () => _loadPage(reset: true),
      );
    }
    if (_items.isEmpty) {
      return AppStatusView(
        icon: Icons.chat_bubble_outline_rounded,
        useIconBadge: true,
        title: s.noFeedback,
        message: s.noFeedbackSubtitle,
        actionLabel: s.goSubmitFeedback,
        actionStyle: AppStatusActionStyle.filled,
        onAction: () => AppCommonAppBar.popOrFallback(context, fallbackRoute: AppRoutes.feedback),
      );
    }

    final visibleItems = _visibleItems;

    return Column(
      children: [
        _buildFilterBar(s),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => _loadPage(reset: true),
            child: visibleItems.isEmpty
                ? _buildFilteredEmpty(s)
                : ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    itemCount: visibleItems.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == visibleItems.length) {
                        return _buildFooter(s);
                      }
                      return _buildItemCard(s, visibleItems[index]);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar(S s) {
    final options = <FeedbackStatus?>[null, ...FeedbackStatus.values];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = options[index];
          final isSelected = _selectedStatus == status;
          final label = status == null ? s.all : status.getLocalizedLabel(s);
          final count = status == null ? _items.length : _items.where((e) => e.feedbackStatus == status).length;

          return GestureDetector(
            onTap: () => _selectStatus(status),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.cardBg,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: 1),
              ),
              child: Text(
                count > 0 ? '$label ($count)' : label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilteredEmpty(S s) {
    return AppStatusView(
      icon: Icons.filter_list_off_rounded,
      iconSize: 48,
      message: s.noFeedbackStatus(_selectedStatus?.getLocalizedLabel(s) ?? ''),
      scrollable: true,
      customActions: Wrap(
        spacing: 10,
        children: [
          if (_hasMore)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: _isLoadingMore ? null : () => _loadPage(),
              child: Text(_isLoadingMore ? s.loading : s.continueLoadMore),
            ),
          TextButton(
            onPressed: () => _selectStatus(null),
            child: Text(s.viewAll, style: const TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(S s) {
    if (_hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: _isLoadingMore
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                )
              : TextButton(
                  onPressed: () => _loadPage(),
                  child: Text(s.loadMore, style: const TextStyle(color: AppColors.primary, fontSize: 13)),
                ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(s.allRecordsShown, style: const TextStyle(color: AppColors.textDisabled, fontSize: 12)),
      ),
    );
  }

  Widget _buildItemCard(S s, FeedbackItemDto item) {
    final status = item.feedbackStatus;
    final statusColor = _statusColor(status);

    return AppCard(
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      onTap: () => context.push(AppRoutes.feedbackDetailPath(item.feedbackId)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.feedbackKind.getLocalizedLabel(s),
                  style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      status.getLocalizedLabel(s),
                      style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            item.title.isNotEmpty ? item.title : s.untitledFeedback,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          if (item.body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.45),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Text(item.createdAtDisplay, style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
              const Spacer(),
              if (item.attachments.isNotEmpty) ...[
                const Icon(Icons.image_outlined, size: 14, color: AppColors.textHint),
                const SizedBox(width: 3),
                Text('${item.attachments.length}', style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
                const SizedBox(width: 10),
              ],
              if (item.hasReply) ...[
                const Icon(Icons.mark_chat_read_outlined, size: 14, color: AppColors.success),
                const SizedBox(width: 3),
                Text(
                  s.replied,
                  style: const TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 6),
              ],
              const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.textDisabled),
            ],
          ),
        ],
      ),
    );
  }
}
