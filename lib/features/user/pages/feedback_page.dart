import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/app_image_picker_sheet.dart';
import 'package:fullxpet/common/widgets/app_image_preview.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/locator.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../models/feedback_dto.dart';
import '../repositories/feedback_repository.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  static const int _maxTitleLength = 256;
  static const int _maxBodyLength = 8000;
  static const int _maxAttachments = 6;

  final FeedbackRepository _repo = locator<FeedbackRepository>();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _bodyCtrl = TextEditingController();

  FeedbackKind _kind = FeedbackKind.general;
  DeviceItemDto? _selectedDevice;
  final List<FeedbackAttachmentDto> _attachments = [];
  bool _isUploading = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _onKindChanged(FeedbackKind kind) {
    if (_kind == kind) return;
    setState(() {
      _kind = kind;
      if (kind == FeedbackKind.general) {
        _selectedDevice = null;
      }
    });
    if (kind == FeedbackKind.device) {
      final deviceProvider = context.read<DeviceProvider>();
      if (deviceProvider.devices.isEmpty) {
        deviceProvider.fetchDevices();
      }
    }
  }

  void _showDevicePicker(List<DeviceItemDto> devices) {
    final s = S.of(context)!;
    final deviceProvider = context.read<DeviceProvider>();
    FocusManager.instance.primaryFocus?.unfocus();

    AppBottomSheet.show<void>(
      context,
      maxHeightFactor: 0.6,
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Text(
                s.selectProblemDevice,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                physics: const ClampingScrollPhysics(),
                children: [
                  ListTile(
                    leading: const Icon(Icons.not_interested_rounded, color: AppColors.textHint, size: 20),
                    title: Text(s.notSelect, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                    trailing: _selectedDevice == null
                        ? const Icon(Icons.check_rounded, color: AppColors.primary)
                        : null,
                    onTap: () {
                      setState(() => _selectedDevice = null);
                      Navigator.pop(ctx);
                    },
                  ),
                  if (devices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          s.noDeviceAvailable,
                          style: const TextStyle(color: AppColors.textHint, fontSize: 13),
                        ),
                      ),
                    )
                  else
                    ...devices.map((d) {
                      final selected = _selectedDevice?.deviceId == d.deviceId;
                      final displayId = deviceProvider.resolveDisplayId(d);
                      final title = d.nickname.isNotEmpty ? d.nickname : displayId;
                      return ListTile(
                        leading: AppDeviceImage(
                          imageUrl: deviceProvider.resolveImageUrl(d),
                          width: 36,
                          height: 36,
                          borderRadius: 10,
                          padding: const EdgeInsets.all(4),
                          backgroundColor: AppColors.primaryLight,
                          placeholderIcon: Icons.devices_rounded,
                          placeholderColor: AppColors.primary,
                          placeholderIconSize: 18,
                        ),
                        title: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textMain),
                        ),
                        trailing: selected ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                        onTap: () {
                          setState(() => _selectedDevice = d);
                          Navigator.pop(ctx);
                        },
                      );
                    }),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Future<void> _showImagePicker() async {
    if (_isUploading) return;
    final source = await AppImagePickerSheet.show(context);
    if (source == null || !mounted) return;
    await _pickAndUploadImage(source);
  }

  void _previewAttachment(int index) {
    final target = _attachments[index];
    if (target.url.isEmpty) return;

    final validItems = _attachments.where((e) => e.url.isNotEmpty).toList();
    final initialIndex = validItems.indexOf(target);
    if (initialIndex == -1) return;

    AppImagePreview.showGallery(
      context,
      urls: validItems.map((e) => e.url).toList(),
      initialIndex: initialIndex,
      onDelete: (previewIdx) {
        if (previewIdx < 0 || previewIdx >= validItems.length) return;
        final removed = validItems.removeAt(previewIdx);
        if (mounted) {
          setState(() => _attachments.remove(removed));
        }
      },
    );
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    final XFile? image;
    try {
      final picker = ImagePicker();
      image = await picker.pickImage(source: source, imageQuality: 80, maxWidth: 1280);
    } catch (_) {
      return;
    }
    if (image == null || !mounted) return;

    setState(() => _isUploading = true);
    try {
      final attachment = await _repo.uploadImage(image);
      if (!mounted) return;
      setState(() {
        _attachments.add(attachment);
        _isUploading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      context.showAppToast(message: ApiException.from(e).message, type: AppToastType.error);
    }
  }

  Future<void> _submit() async {
    final s = S.of(context)!;
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    if (title.isEmpty) {
      context.showAppToast(message: s.enterFeedbackTitle, type: AppToastType.warning);
      return;
    }
    if (body.isEmpty) {
      context.showAppToast(message: s.enterFeedbackDesc, type: AppToastType.warning);
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSubmitting = true);
    try {
      await _repo.createFeedback(
        kind: _kind,
        title: title,
        body: body,
        deviceId: _kind == FeedbackKind.device ? _selectedDevice?.deviceId : null,
        productId: _kind == FeedbackKind.device ? _selectedDevice?.productId : null,
        attachments: _attachments,
      );
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _titleCtrl.clear();
        _bodyCtrl.clear();
        _selectedDevice = null;
        _attachments.clear();
      });
      context.showAppToast(message: s.feedbackSubmitted, type: AppToastType.success);
      context.push(AppRoutes.feedbackList);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      context.showAppToast(message: ApiException.from(e).message, type: AppToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final bodyHint = _kind == FeedbackKind.device ? s.deviceFeedbackHint : s.generalFeedbackHint;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: AppColors.pageBg,
        appBar: AppCommonAppBar(
          title: s.feedback,
          backgroundColor: Colors.transparent,
          actions: [
            TextButton(
              onPressed: () => context.push(AppRoutes.feedbackList),
              child: Text(
                s.feedbackRecords,
                style: const TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: ResponsiveFormContainer(
            maxWidth: 600,
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. 反馈类型
                  _buildSectionLabel(s.feedbackType),
                  const SizedBox(height: 10),
                  Row(
                    children: FeedbackKind.values.map((k) {
                      final selected = _kind == k;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: k == FeedbackKind.general ? 12 : 0),
                          child: GestureDetector(
                            onTap: () => _onKindChanged(k),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: selected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.cardBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 1.5),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    k == FeedbackKind.general
                                        ? Icons.chat_bubble_outline_rounded
                                        : Icons.devices_other_rounded,
                                    size: 18,
                                    color: selected ? AppColors.primary : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    k.getLocalizedLabel(s),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                                      color: selected ? AppColors.primary : AppColors.textMain,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // 2. 关联设备（仅设备问题展示，选填）
                  if (_kind == FeedbackKind.device) ...[
                    const SizedBox(height: 18),
                    _buildSectionLabel(s.relatedDevice, optional: true),
                    const SizedBox(height: 10),
                    Consumer<DeviceProvider>(
                      builder: (context, deviceProvider, _) {
                        final label = _selectedDevice == null
                            ? s.selectDevice
                            : (_selectedDevice!.nickname.isNotEmpty
                                  ? _selectedDevice!.nickname
                                  : deviceProvider.resolveDisplayId(_selectedDevice!));
                        return AppCard(
                          borderRadius: 18,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                          onTap: () => _showDevicePicker(deviceProvider.devices),
                          child: Row(
                            children: [
                              const Icon(Icons.devices_rounded, size: 18, color: AppColors.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: _selectedDevice != null ? AppColors.textPrimary : AppColors.textHint,
                                    fontWeight: _selectedDevice != null ? FontWeight.w500 : FontWeight.normal,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textDisabled, size: 14),
                            ],
                          ),
                        );
                      },
                    ),
                  ],

                  // 3. 反馈内容
                  const SizedBox(height: 18),
                  _buildSectionLabel(s.feedbackContent, requiredField: true),
                  const SizedBox(height: 10),
                  AppCard(
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: TextField(
                            controller: _titleCtrl,
                            maxLength: _maxTitleLength,
                            textInputAction: TextInputAction.next,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: s.feedbackTitleHint,
                              hintStyle: const TextStyle(
                                color: AppColors.textHint,
                                fontSize: 14,
                                fontWeight: FontWeight.normal,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(vertical: 6),
                              counterText: '',
                            ),
                          ),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.divider),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                          child: TextField(
                            controller: _bodyCtrl,
                            minLines: 4,
                            maxLines: 8,
                            maxLength: _maxBodyLength,
                            style: const TextStyle(fontSize: 14, color: AppColors.textMain, height: 1.55),
                            decoration: InputDecoration(
                              hintText: bodyHint,
                              hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13, height: 1.5),
                              border: InputBorder.none,
                              counterStyle: const TextStyle(fontSize: 11, color: AppColors.textHint),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 4. 问题截图 / 照片
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _buildSectionLabel(s.feedbackImages, optional: true),
                      const Spacer(),
                      Text(
                        '${_attachments.length}/$_maxAttachments',
                        style: const TextStyle(fontSize: 12, color: AppColors.textHint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AppCard(
                    borderRadius: 18,
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        ..._attachments.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              GestureDetector(
                                onTap: item.url.isNotEmpty ? () => _previewAttachment(index) : null,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    item.url,
                                    width: 78,
                                    height: 78,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 78,
                                      height: 78,
                                      color: AppColors.pillGray,
                                      child: const Icon(Icons.broken_image_outlined, color: AppColors.textHint),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: -6,
                                right: -6,
                                child: GestureDetector(
                                  onTap: () => setState(() => _attachments.removeAt(index)),
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: AppColors.textPrimary.withValues(alpha: 0.8),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 13),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                        if (_attachments.length < _maxAttachments)
                          GestureDetector(
                            onTap: _isUploading ? null : _showImagePicker,
                            child: Container(
                              width: 78,
                              height: 78,
                              decoration: BoxDecoration(
                                color: AppColors.pageBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border, width: 1.2),
                              ),
                              child: _isUploading
                                  ? const Center(
                                      child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                      ),
                                    )
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.add_photo_alternate_outlined,
                                          color: AppColors.primary,
                                          size: 24,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          s.addImage,
                                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // 5. 提交按钮
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.45),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        elevation: 0,
                      ),
                      onPressed: (_isSubmitting || _isUploading) ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              s.submitFeedback,
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title, {bool requiredField = false, bool optional = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMain),
        ),
        if (requiredField) ...[
          const SizedBox(width: 3),
          const Text(
            '*',
            style: TextStyle(fontSize: 14, color: AppColors.danger, fontWeight: FontWeight.bold),
          ),
        ],
        if (optional) ...[
          const SizedBox(width: 6),
          Text(S.of(context)!.optional, style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
        ],
      ],
    );
  }
}
