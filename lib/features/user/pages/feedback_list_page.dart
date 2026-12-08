import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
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
        return const Color(0xFF2E9E6B);
      case FeedbackStatus.processing:
        return AppTheme.primaryPurple;
      case FeedbackStatus.closed:
        return const Color(0xFF999999);
      case FeedbackStatus.pending:
        return const Color(0xFFE68A2E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        title: Text(
          s.feedbackRecords,
          style: const TextStyle(color: Color(0xFF222222), fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: _showBackToTop
          ? FloatingActionButton.small(
              heroTag: 'feedback_back_to_top',
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primaryPurple,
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
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryPurple));
    }
    if (_errorMsg.isNotEmpty && _items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 52, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text(
                _errorMsg,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF777777), fontSize: 14),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryPurple,
                  side: const BorderSide(color: AppTheme.primaryPurple),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => _loadPage(reset: true),
                child: Text(s.reload),
              ),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chat_bubble_outline_rounded, size: 32, color: AppTheme.primaryPurple),
              ),
              const SizedBox(height: 16),
              Text(
                s.noFeedback,
                style: const TextStyle(color: Color(0xFF333333), fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                s.noFeedbackSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF999999), fontSize: 13),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryPurple,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                ),
                onPressed: () => context.pop(),
                child: Text(
                  s.goSubmitFeedback,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final visibleItems = _visibleItems;

    return Column(
      children: [
        _buildFilterBar(s),
        Expanded(
          child: RefreshIndicator(
            color: AppTheme.primaryPurple,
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
                color: isSelected ? AppTheme.primaryPurple : Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: isSelected ? AppTheme.primaryPurple : const Color(0xFFE5E5EC), width: 1),
              ),
              child: Text(
                count > 0 ? '$label ($count)' : label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF666666),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilteredEmpty(S s) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
      children: [
        const SizedBox(height: 100),
        Icon(Icons.filter_list_off_rounded, size: 48, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        Center(
          child: Text(
            s.noFeedbackStatus(_selectedStatus?.getLocalizedLabel(s) ?? ''),
            style: const TextStyle(color: Color(0xFF888888), fontSize: 14),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Wrap(
            spacing: 10,
            children: [
              if (_hasMore)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryPurple,
                    side: const BorderSide(color: AppTheme.primaryPurple),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: _isLoadingMore ? null : () => _loadPage(),
                  child: Text(_isLoadingMore ? s.loading : s.continueLoadMore),
                ),
              TextButton(
                onPressed: () => _selectStatus(null),
                child: Text(s.viewAll, style: const TextStyle(color: AppTheme.primaryPurple)),
              ),
            ],
          ),
        ),
      ],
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
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryPurple),
                )
              : TextButton(
                  onPressed: () => _loadPage(),
                  child: Text(s.loadMore, style: const TextStyle(color: AppTheme.primaryPurple, fontSize: 13)),
                ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(s.allRecordsShown, style: TextStyle(color: Color(0xFFB0B0B8), fontSize: 12)),
      ),
    );
  }

  Widget _buildItemCard(S s, FeedbackItemDto item) {
    final status = item.feedbackStatus;
    final statusColor = _statusColor(status);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.025), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.push(AppRoutes.feedbackDetailPath(item.feedbackId)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryPurple.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.feedbackKind.getLocalizedLabel(s),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.primaryPurple,
                          fontWeight: FontWeight.w500,
                        ),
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
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
                ),
                if (item.body.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    item.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.45),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(item.createdAtDisplay, style: const TextStyle(fontSize: 12, color: Color(0xFF999999))),
                    const Spacer(),
                    if (item.attachments.isNotEmpty) ...[
                      const Icon(Icons.image_outlined, size: 14, color: Color(0xFF999999)),
                      const SizedBox(width: 3),
                      Text(
                        '${item.attachments.length}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
                      ),
                      const SizedBox(width: 10),
                    ],
                    if (item.hasReply) ...[
                      const Icon(Icons.mark_chat_read_outlined, size: 14, color: Color(0xFF2E9E6B)),
                      const SizedBox(width: 3),
                      Text(
                        s.replied,
                        style: TextStyle(fontSize: 12, color: Color(0xFF2E9E6B), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 6),
                    ],
                    const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFFBBBBBB)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
