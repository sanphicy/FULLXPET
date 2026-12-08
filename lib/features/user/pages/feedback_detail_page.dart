import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';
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

  void _previewImage(String url) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, color: Colors.white, size: 48),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                style: IconButton.styleFrom(backgroundColor: Colors.black45),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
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
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        title: Text(
          s.feedbackDetail,
          style: const TextStyle(color: Color(0xFF222222), fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: ResponsiveFormContainer(maxWidth: 600, alignment: Alignment.topCenter, child: _buildBody(s)),
      ),
    );
  }

  Widget _buildBody(S s) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryPurple));
    }
    if (_errorMsg.isNotEmpty || _detail == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 52, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text(
                _errorMsg.isNotEmpty ? _errorMsg : s.feedbackNotFound,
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
                onPressed: _loadDetail,
                child: Text(s.reload),
              ),
            ],
          ),
        ),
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
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.025), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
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
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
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
                          const Icon(Icons.schedule_rounded, size: 13, color: Color(0xFF999999)),
                          const SizedBox(width: 4),
                          Text(item.createdAtDisplay, style: const TextStyle(fontSize: 12, color: Color(0xFF999999))),
                        ],
                      ),
                    if (item.deviceId.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.devices_rounded, size: 13, color: Color(0xFF999999)),
                          const SizedBox(width: 4),
                          Text(
                            _resolveDeviceName(context, s, item.deviceId),
                            style: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
                          ),
                        ],
                      ),
                  ],
                ),
                const Divider(height: 24, color: Color(0xFFF0EFF5)),
                Text(item.body, style: const TextStyle(fontSize: 14, color: Color(0xFF333333), height: 1.65)),
                if (item.attachments.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: item.attachments.map((img) {
                      return GestureDetector(
                        onTap: img.url.isNotEmpty ? () => _previewImage(img.url) : null,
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
                              color: const Color(0xFFF0EFF5),
                              child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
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
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.025), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryPurple.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.support_agent_rounded, size: 16, color: AppTheme.primaryPurple),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s.feedbackReply,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
                    ),
                    const Spacer(),
                    if (item.repliedAtDisplay.isNotEmpty)
                      Text(item.repliedAtDisplay, style: const TextStyle(fontSize: 12, color: Color(0xFF999999))),
                  ],
                ),
                const SizedBox(height: 12),
                if (item.hasReply)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: const Color(0xFFF6F4FD), borderRadius: BorderRadius.circular(12)),
                    child: SelectableText(
                      item.reply,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF333333), height: 1.6),
                    ),
                  )
                else
                  Text(
                    _emptyReplyText(s, status),
                    style: const TextStyle(fontSize: 13, color: Color(0xFF999999), height: 1.6),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
