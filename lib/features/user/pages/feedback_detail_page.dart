import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_image_preview.dart';
import 'package:fullxpet/common/widgets/app_status_view.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/locator.dart';
import '../models/feedback_dto.dart';
import '../repositories/feedback_repository.dart';

class FeedbackDetailPage extends StatefulWidget {
  final String feedbackId;

  const FeedbackDetailPage({super.key, required this.feedbackId});

  @override
  State<FeedbackDetailPage> createState() => _FeedbackDetailPageState();
}

class _FeedbackDetailPageState extends State<FeedbackDetailPage> {
  final FeedbackRepository _repo = locator<FeedbackRepository>();

  FeedbackItemDto? _detail;
  bool _isLoading = true;
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMsg = '';
    });
    try {
      final res = await _repo.getFeedbackDetail(widget.feedbackId);
      if (!mounted) return;
      setState(() {
        _detail = res;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMsg = ApiException.from(e).message;
      });
    }
  }

  String _resolveDeviceName(BuildContext context, S s, String deviceId) {
    final deviceProvider = context.read<DeviceProvider>();
    for (final d in deviceProvider.devices) {
      if (d.deviceId == deviceId) {
        return d.nickname.isNotEmpty ? d.nickname : deviceProvider.resolveDisplayId(d);
      }
    }
    return s.relatedDevice;
  }

  void _previewAttachment(List<FeedbackAttachmentDto> attachments, int index) {
    final target = attachments[index];
    if (target.url.isEmpty) return;

    final validItems = attachments.where((e) => e.url.isNotEmpty).toList();
    final initialIndex = validItems.indexOf(target);
    if (initialIndex == -1) return;

    AppImagePreview.showGallery(context, urls: validItems.map((e) => e.url).toList(), initialIndex: initialIndex);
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

  String _emptyReplyText(S s, FeedbackStatus status) {
    switch (status) {
      case FeedbackStatus.resolved:
        return s.emptyReplyResolved;
      case FeedbackStatus.closed:
        return s.emptyReplyClosed;
      case FeedbackStatus.processing:
        return s.emptyReplyProcessing;
      case FeedbackStatus.pending:
        return s.emptyReplyPending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(title: s.feedbackDetail, backgroundColor: Colors.transparent),
      body: SafeArea(
        child: ResponsiveFormContainer(maxWidth: 600, alignment: Alignment.topCenter, child: _buildBody(s)),
      ),
    );
  }

  Widget _buildBody(S s) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_errorMsg.isNotEmpty || _detail == null) {
      return AppStatusView(
        icon: Icons.cloud_off_rounded,
        iconSize: 52,
        message: _errorMsg.isNotEmpty ? _errorMsg : s.feedbackNotFound,
        actionLabel: s.reload,
        actionStyle: AppStatusActionStyle.outlined,
        onAction: _loadDetail,
      );
    }

    final item = _detail!;
    final status = item.feedbackStatus;
    final statusColor = _statusColor(status);

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. 反馈内容卡片
          AppCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(18),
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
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
                const SizedBox(height: 14),
                Text(
                  item.title.isNotEmpty ? item.title : s.untitledFeedback,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    if (item.createdAtDisplay.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.schedule_rounded, size: 13, color: AppColors.textHint),
                          const SizedBox(width: 4),
                          Text(item.createdAtDisplay, style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
                        ],
                      ),
                    if (item.deviceId.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.devices_rounded, size: 13, color: AppColors.textHint),
                          const SizedBox(width: 4),
                          Text(
                            _resolveDeviceName(context, s, item.deviceId),
                            style: const TextStyle(fontSize: 12, color: AppColors.textHint),
                          ),
                        ],
                      ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.divider),
                Text(item.body, style: const TextStyle(fontSize: 14, color: AppColors.textMain, height: 1.65)),
                if (item.attachments.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: item.attachments.asMap().entries.map((entry) {
                      final index = entry.key;
                      final img = entry.value;
                      return GestureDetector(
                        onTap: img.url.isNotEmpty ? () => _previewAttachment(item.attachments, index) : null,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            img.url,
                            width: 84,
                            height: 84,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 84,
                              height: 84,
                              color: AppColors.pillGray,
                              child: const Icon(Icons.broken_image_outlined, color: AppColors.textHint),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. 反馈回复卡片
          AppCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.support_agent_rounded, size: 16, color: AppColors.primary),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s.feedbackReply,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const Spacer(),
                    if (item.repliedAtDisplay.isNotEmpty)
                      Text(item.repliedAtDisplay, style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
                  ],
                ),
                const SizedBox(height: 12),
                if (item.hasReply)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
                    child: SelectableText(
                      item.reply,
                      style: const TextStyle(fontSize: 14, color: AppColors.textMain, height: 1.6),
                    ),
                  )
                else
                  Text(
                    _emptyReplyText(s, status),
                    style: const TextStyle(fontSize: 13, color: AppColors.textHint, height: 1.6),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
