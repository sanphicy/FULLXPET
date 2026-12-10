import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';
import 'package:fullxpet/common/widgets/app_avatar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';
import '../models/pet_dto.dart';
import '../pet_provider.dart';
import '../widgets/breed_picker_sheet.dart';
import '../widgets/pet_image_preview.dart';
import '../widgets/pet_photo_guide_sheet.dart';
import '../widgets/pet_photo_section.dart';

class PetEditPage extends StatefulWidget {
  final PetDto? initialPet;
  const PetEditPage({super.key, this.initialPet});

  @override
  State<PetEditPage> createState() => _PetEditPageState();
}

class _PetEditPageState extends State<PetEditPage> {
  static const Color _primaryPurple = AppTheme.primaryPurple;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _extInfoCtrl = TextEditingController();
  final GlobalKey _avatarSectionKey = GlobalKey();
  final GlobalKey _photoSectionKey = GlobalKey();

  final List<PetPhotoDto> _photos = [];
  final Set<String> _selectedDeviceIds = {};
  final Set<String> _initialDeviceIds = {};

  String _petType = 'cat';
  int _sex = 1;
  int _activeness = 1;
  int? _birthTimestamp;
  String _avatarPath = '';
  String _avatarDisplay = '';
  String _breedCode = '';
  String _breedName = '';
  bool _isSaving = false;
  bool _isUploadingAvatar = false;
  bool _isUploadingPhoto = false;

  bool get _isEditMode => widget.initialPet != null;

  bool get _hasDeviceSelectionChanged {
    if (_selectedDeviceIds.length != _initialDeviceIds.length) return true;
    return !_selectedDeviceIds.containsAll(_initialDeviceIds);
  }

  /// 判断单台设备是否属于需要 AI 视觉识别的设备（优先匹配 linkType，再匹配 productId）
  bool _isAiRecognitionDevice(String deviceId, List<DeviceItemDto> allDevices) {
    for (final linked in widget.initialPet?.linkedDevices ?? const <LinkedDeviceDto>[]) {
      if (linked.deviceId == deviceId) {
        if (linked.linkType.trim().toLowerCase() == 'feeder') return true;
        if (ProductConstants.isFeeder(linked.productId.trim().toLowerCase())) return true;
      }
    }
    for (final device in allDevices) {
      if (device.deviceId == deviceId) {
        if (ProductConstants.isFeeder(device.productId.trim().toLowerCase())) return true;
      }
    }
    return false;
  }

  /// 当前已勾选的设备中是否包含 AI 识别设备
  bool _hasAiRecognitionDevice(List<DeviceItemDto> allDevices) {
    return _selectedDeviceIds.any((id) => _isAiRecognitionDevice(id, allDevices));
  }

  int _resolveMaxPhotos(List<DeviceItemDto> allDevices) {
    return _hasAiRecognitionDevice(allDevices)
        ? PetPhotoSection.kAiRecommendedMaxPhotos
        : PetPhotoSection.kDefaultMaxPhotos;
  }

  @override
  void initState() {
    super.initState();
    final p = widget.initialPet;
    if (p != null) {
      _nameCtrl.text = p.name;
      if (p.weight > 0) {
        _weightCtrl.text = (p.weight / 1000.0).toStringAsFixed(1);
      }
      _extInfoCtrl.text = p.extInfo;
      _petType = p.petType;
      _sex = p.sex;
      _activeness = p.activeness;
      _birthTimestamp = p.birth;
      _avatarPath = p.avatar;
      _avatarDisplay = p.avatarDisplay;
      _breedCode = p.breedCode;
      _breedName = p.breedName;
      // 老档案完整保留已有照片（最多 5 张），不在初始化时强行截断
      _photos.addAll(p.photos.take(PetPhotoSection.kDefaultMaxPhotos));

      for (final d in p.linkedDevices) {
        final id = d.deviceId.trim();
        if (id.isNotEmpty) {
          _selectedDeviceIds.add(id);
          _initialDeviceIds.add(id);
        }
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DeviceProvider>().fetchDevices();
      final deviceRepo = locator<DeviceRepository>();
      if (deviceRepo.cachedProducts.isEmpty) {
        deviceRepo.fetchProducts().then((_) {
          if (mounted) setState(() {});
        });
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    _extInfoCtrl.dispose();
    super.dispose();
  }

  String _formatDateFromTimestamp(int timestamp) {
    final ms = timestamp < 100000000000 ? timestamp * 1000 : timestamp;
    final dt = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void _onPetTypeChanged(String newType) {
    if (_petType == newType) return;
    setState(() {
      _petType = newType;
      _breedCode = '';
      _breedName = '';
    });
  }

  Future<void> _openBreedPicker() async {
    final selected = await BreedPickerSheet.show(context, petType: _petType, selectedBreedCode: _breedCode);
    if (selected != null && mounted) {
      setState(() {
        _breedCode = selected.breedCode;
        _breedName = selected.breedName;
      });
    }
  }

  Future<void> _showImagePicker({bool isAvatar = true}) async {
    if (_isUploadingAvatar || _isUploadingPhoto) return;

    final allDevices = context.read<DeviceProvider>().devices;
    final bool isAiDevice = _hasAiRecognitionDevice(allDevices);
    final int maxPhotos = _resolveMaxPhotos(allDevices);

    if (!isAvatar && _photos.length >= maxPhotos) {
      context.showAppToast(
        message: isAiDevice ? S.of(context)!.aiPhotosTooManyHint(maxPhotos) : S.of(context)!.maxPhotosHint(maxPhotos),
        type: AppToastType.info,
      );
      return;
    }

    final source = await PetPhotoGuideSheet.show(
      context,
      isAvatar: isAvatar,
      petType: _petType,
      isAiDevice: isAiDevice,
    );
    if (source == null || !mounted) return;

    final s = S.of(context)!;
    final provider = context.read<PetProvider>();
    if (isAvatar) {
      await _handleAvatarUpload(provider, source, s);
    } else {
      await _handlePhotoUpload(provider, source, s, maxPhotos: maxPhotos);
    }
  }

  Future<void> _handleAvatarUpload(PetProvider provider, ImageSource source, S s) async {
    if (_isUploadingAvatar) return;
    setState(() => _isUploadingAvatar = true);
    try {
      final uploadRes = await provider.uploadAvatar(source);
      if (!mounted) return;

      if (uploadRes != null) {
        setState(() {
          _avatarPath = uploadRes.avatar;
          _avatarDisplay = uploadRes.avatarDisplay;
        });
        context.showAppToast(message: s.operationSuccess, type: AppToastType.success);
      }
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  Future<void> _handlePhotoUpload(PetProvider provider, ImageSource source, S s, {required int maxPhotos}) async {
    if (_isUploadingPhoto || _photos.length >= maxPhotos) return;
    setState(() => _isUploadingPhoto = true);
    try {
      final uploadRes = await provider.uploadAvatar(source);
      if (!mounted) return;

      if (uploadRes != null && uploadRes.avatar.isNotEmpty) {
        setState(() {
          if (_photos.length < maxPhotos) {
            _photos.add(PetPhotoDto(key: uploadRes.avatar, url: uploadRes.avatarDisplay));
          }
        });
        context.showAppToast(message: s.operationSuccess, type: AppToastType.success);
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Widget _buildDeviceThumbnail({
    required String productId,
    required IconData fallbackIcon,
    required Color fallbackColor,
    double size = 40,
  }) {
    final imageUrl = productId.isNotEmpty
        ? (locator<DeviceRepository>().getProduct(productId)?.thumbnailUrl ?? '')
        : '';
    if (imageUrl.isEmpty) {
      return Icon(fallbackIcon, color: fallbackColor, size: size * 0.5);
    }
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Image.network(
        imageUrl,
        width: size - 8,
        height: size - 8,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(fallbackIcon, color: fallbackColor, size: size * 0.5),
      ),
    );
  }

  /// 多选设备弹窗（新增与编辑共用；新关联喂食器时联动提示照片数量）
  void _showDeviceMultiPickerDialog(BuildContext context, List<DeviceItemDto> devices) {
    final s = S.of(context)!;
    final deviceProvider = context.read<DeviceProvider>();
    final Set<String> tempSelected = Set<String>.from(_selectedDeviceIds);
    final bool wasAiDevice = _hasAiRecognitionDevice(devices);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return Container(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(color: const Color(0xFFE2E2EA), borderRadius: BorderRadius.circular(2)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.selectBoundDevices,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF222222),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.multiDeviceSubtitle,
                                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF8C8C96)),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF9999A6)),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F5)),
                    Flexible(
                      child: devices.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 36),
                              child: Center(
                                child: Text(
                                  s.noBindableDevice,
                                  style: const TextStyle(color: Color(0xFF8C8C96), fontSize: 13),
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                              itemCount: devices.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (_, index) {
                                final d = devices[index];
                                final isSelected = tempSelected.contains(d.deviceId);
                                final displayId = deviceProvider.resolveDisplayId(d);

                                return _buildDevicePickerOption(
                                  title: d.nickname.isNotEmpty ? d.nickname : displayId,
                                  subtitle: 'ID: $displayId',
                                  icon: Icons.devices_rounded,
                                  productId: d.productId,
                                  isSelected: isSelected,
                                  onTap: () {
                                    setSheetState(() {
                                      if (isSelected) {
                                        tempSelected.remove(d.deviceId);
                                      } else {
                                        tempSelected.add(d.deviceId);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryPurple,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () {
                            setState(() {
                              _selectedDeviceIds
                                ..clear()
                                ..addAll(tempSelected);
                            });
                            Navigator.pop(ctx);

                            // 若本次新勾选了 AI 识别设备，根据当前照片状态给予轻量提示
                            final isNowAiDevice = _hasAiRecognitionDevice(devices);
                            if (!wasAiDevice && isNowAiDevice && mounted) {
                              if (_photos.length > PetPhotoSection.kAiRecommendedMaxPhotos) {
                                context.showAppToast(message: s.aiTrimPhotosHint, type: AppToastType.info);
                              } else if (_avatarPath.isEmpty ||
                                  _photos.length < PetPhotoSection.kAiRecommendedMaxPhotos) {
                                context.showAppToast(message: s.aiCompletePhotosHint, type: AppToastType.info);
                              }
                            }
                          },
                          child: Text(
                            tempSelected.isEmpty ? s.confirmNoBind : s.confirmSelectedDevices(tempSelected.length),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDevicePickerOption({
    required String title,
    required String subtitle,
    required IconData icon,
    String productId = '',
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? _primaryPurple.withValues(alpha: 0.08) : const Color(0xFFF7F7FA),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11)),
                child: _buildDeviceThumbnail(
                  productId: productId,
                  fallbackIcon: icon,
                  fallbackColor: isSelected ? _primaryPurple : const Color(0xFF8C8C96),
                  size: 38,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? _primaryPurple : const Color(0xFF222222),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF8C8C96)),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                size: 21,
                color: isSelected ? _primaryPurple : const Color(0xFFC5C5D0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initialDate = _birthTimestamp != null
        ? DateTime.fromMillisecondsSinceEpoch(_birthTimestamp!, isUtc: true).toLocal()
        : DateTime(now.year - 1, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isAfter(now) ? now : initialDate,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: S.of(context)!.selectBirthDate,
    );
    if (picked != null) {
      setState(() {
        _birthTimestamp = picked.toUtc().millisecondsSinceEpoch;
      });
    }
  }

  /// 绑定喂食器且照片超过 2 张时的保存前软提醒
  Future<bool> _confirmSaveWhenPhotosOverAiLimit() async {
    final s = S.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          s.photoCountNotice,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF222222)),
        ),
        content: Text(
          s.photoOverLimitContent,
          style: const TextStyle(fontSize: 13.5, color: Color(0xFF555555), height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.saveAnyway, style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              s.goTrim,
              style: const TextStyle(color: _primaryPurple, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (result == false) {
      final photoCtx = _photoSectionKey.currentContext;
      if (photoCtx != null && mounted) {
        Scrollable.ensureVisible(
          photoCtx,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 0.2,
        );
      }
      return false;
    }
    return result == true;
  }

  /// 绑定喂食器但未上传头像或侧身照时的保存前软提醒
  Future<bool> _confirmSaveWhenMissingAiPhotos() async {
    final s = S.of(context)!;
    final bool missingAvatar = _avatarPath.isEmpty;
    final bool missingPhotos = _photos.isEmpty;

    final String tipText;
    if (missingAvatar && missingPhotos) {
      tipText = s.missingBothHint;
    } else if (missingAvatar) {
      tipText = s.missingAvatarHint;
    } else {
      tipText = s.missingPhotoHint;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          s.photoSupplementNotice,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF222222)),
        ),
        content: Text(tipText, style: const TextStyle(fontSize: 13.5, color: Color(0xFF555555), height: 1.45)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.uploadLater, style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              s.goUpload,
              style: const TextStyle(color: _primaryPurple, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (result == false) {
      final targetCtx = (missingAvatar ? _avatarSectionKey : _photoSectionKey).currentContext;
      if (targetCtx != null && mounted) {
        Scrollable.ensureVisible(
          targetCtx,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 0.2,
        );
      }
      return false;
    }
    return result == true;
  }

  Future<void> _submit() async {
    if (_isUploadingAvatar || _isUploadingPhoto) {
      context.showAppToast(message: S.of(context)!.uploadingImage, type: AppToastType.info);
      return;
    }

    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      context.showAppToast(message: S.of(context)!.enterPetNickname, type: AppToastType.warning);
      return;
    }
    if (_breedCode.isEmpty) {
      context.showAppToast(message: S.of(context)!.selectPetBreed, type: AppToastType.warning);
      return;
    }

    final allDevices = context.read<DeviceProvider>().devices;
    final bool isAiDevice = _hasAiRecognitionDevice(allDevices);
    if (isAiDevice && _photos.length > PetPhotoSection.kAiRecommendedMaxPhotos) {
      final shouldContinue = await _confirmSaveWhenPhotosOverAiLimit();
      if (!shouldContinue || !mounted) return;
    } else if (isAiDevice && (_avatarPath.isEmpty || _photos.isEmpty)) {
      final shouldContinue = await _confirmSaveWhenMissingAiPhotos();
      if (!shouldContinue || !mounted) return;
    }

    final weightKg = double.tryParse(_weightCtrl.text.trim()) ?? 0.0;
    final weightGrams = (weightKg * 1000).round();

    setState(() => _isSaving = true);
    final provider = context.read<PetProvider>();
    final photoKeys = _photos.take(PetPhotoSection.kDefaultMaxPhotos).map((e) => e.key).toList();
    bool ok;
    if (_isEditMode) {
      ok = await provider.updatePet(
        petId: widget.initialPet!.id,
        petType: _petType,
        name: name,
        avatarPath: _avatarPath,
        photoKeys: photoKeys,
        sex: _sex,
        activeness: _activeness,
        birth: _birthTimestamp,
        weight: weightGrams,
        breedCode: _breedCode,
        extInfo: _extInfoCtrl.text.trim(),
        deviceIds: _hasDeviceSelectionChanged ? _selectedDeviceIds.toList() : null,
      );
    } else {
      ok = await provider.savePet(
        petType: _petType,
        name: name,
        avatarPath: _avatarPath,
        photoKeys: photoKeys,
        sex: _sex,
        activeness: _activeness,
        birth: _birthTimestamp,
        weight: weightGrams,
        breedCode: _breedCode,
        extInfo: _extInfoCtrl.text.trim(),
        deviceIds: _selectedDeviceIds.isNotEmpty ? _selectedDeviceIds.toList() : null,
      );
    }

    if (mounted) {
      setState(() => _isSaving = false);
      if (ok) {
        context.showAppToast(message: S.of(context)!.operationSuccess, type: AppToastType.success);
        context.pop();
      } else if (!provider.hasError) {
        context.showAppToast(message: S.of(context)!.saveFailed, type: AppToastType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final deviceProvider = context.watch<DeviceProvider>();
    final bool isAiDevice = _hasAiRecognitionDevice(deviceProvider.devices);
    final bool isBusy = _isSaving || _isUploadingAvatar || _isUploadingPhoto;

    return PopScope(
      canPop: !isBusy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isBusy) {
          context.showAppToast(message: S.of(context)!.savingPleaseWait, type: AppToastType.info);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9FC),
        appBar: AppBar(
          title: Text(
            _isEditMode ? s.editPet : s.addPet,
            style: const TextStyle(color: Color(0xFF222222), fontSize: 18, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
            onPressed: () {
              if (_isSaving || _isUploadingAvatar || _isUploadingPhoto) {
                context.showAppToast(message: S.of(context)!.savingPleaseWait, type: AppToastType.info);
                return;
              }
              context.pop();
            },
          ),
        ),
        body: SafeArea(
          child: ResponsiveFormContainer(
            maxWidth: 600,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 头像区：有图时点头像预览大图，点相机图标直接更换
                  Center(
                    key: _avatarSectionKey,
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (_avatarDisplay.isNotEmpty) {
                                  PetImagePreview.showAvatar(
                                    context,
                                    imageUrl: _avatarDisplay,
                                    onReplace: () => _showImagePicker(isAvatar: true),
                                  );
                                } else {
                                  _showImagePicker(isAvatar: true);
                                }
                              },
                              child: AppAvatar(avatarUrl: _avatarDisplay, radius: 46),
                            ),
                            if (_isUploadingAvatar)
                              Container(
                                width: 92,
                                height: 92,
                                decoration: const BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                                child: const Center(
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  ),
                                ),
                              ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: GestureDetector(
                                onTap: () => _showImagePicker(isAvatar: true),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(color: _primaryPurple, shape: BoxShape.circle),
                                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => _showImagePicker(isAvatar: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _primaryPurple.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.center_focus_weak_rounded, size: 13.5, color: _primaryPurple),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    isAiDevice ? s.aiAvatarHint : s.avatarHint,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: _primaryPurple,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _buildChoiceCard(s.cat, Icons.pets, _petType == 'cat', () => _onPetTypeChanged('cat')),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildChoiceCard(
                          s.dog,
                          Icons.cruelty_free,
                          _petType == 'dog',
                          () => _onPetTypeChanged('dog'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildCardGroup(
                    children: [
                      _buildTextFieldItem(s.nameLabel, s.enterPetName, _nameCtrl),
                      const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0EFF5)),
                      ListTile(
                        title: Text(s.breed, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: Text(
                                _breedName.isNotEmpty
                                    ? _breedName
                                    : (_breedCode.isNotEmpty ? _breedCode : s.selectBreed),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _breedCode.isNotEmpty ? const Color(0xFF333333) : Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 14),
                          ],
                        ),
                        onTap: _openBreedPicker,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0EFF5)),
                      _buildTextFieldItem(
                        s.weightKgLabel,
                        s.weightExample,
                        _weightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0EFF5)),
                      ListTile(
                        title: Text(s.birthday, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _birthTimestamp != null ? _formatDateFromTimestamp(_birthTimestamp!) : s.selectBirthday,
                              style: TextStyle(
                                color: _birthTimestamp != null ? const Color(0xFF333333) : Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 14),
                          ],
                        ),
                        onTap: _pickBirthDate,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 绑定设备卡片（新增与编辑共用，支持多选与改绑）
                  _buildBoundDevicesCard(context, deviceProvider),
                  const SizedBox(height: 16),

                  // 宠物照片墙（根据是否绑定喂食器自动切换 5 张 / 2 张模式 + 大图预览）
                  PetPhotoSection(
                    key: _photoSectionKey,
                    photos: _photos,
                    isUploading: _isUploadingPhoto,
                    isAiDevice: isAiDevice,
                    onAddPhoto: () => _showImagePicker(isAvatar: false),
                    onRemovePhoto: (index) {
                      if (index >= 0 && index < _photos.length) {
                        setState(() => _photos.removeAt(index));
                      }
                    },
                    onShowGuide: () => PetPhotoGuideSheet.showTipsOnly(
                      context,
                      isAvatar: false,
                      petType: _petType,
                      isAiDevice: isAiDevice,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildCardGroup(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                        child: Text(
                          s.gender,
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: Wrap(
                          spacing: 8,
                          children: PetSex.values.map((sex) {
                            final selected = _sex == sex.value;
                            return ChoiceChip(
                              label: Text(sex.getLocalizedLabel(s)),
                              selected: selected,
                              selectedColor: _primaryPurple.withValues(alpha: 0.15),
                              labelStyle: TextStyle(
                                color: selected ? _primaryPurple : const Color(0xFF555555),
                                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12,
                              ),
                              onSelected: (_) => setState(() => _sex = sex.value),
                            );
                          }).toList(),
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0EFF5)),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                        child: Text(
                          s.activenessLabel,
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                        child: Wrap(
                          spacing: 8,
                          children: PetActiveness.values.map((a) {
                            final selected = _activeness == a.value;
                            return ChoiceChip(
                              label: Text(a.getLocalizedLabel(s)),
                              selected: selected,
                              selectedColor: _primaryPurple.withValues(alpha: 0.15),
                              labelStyle: TextStyle(
                                color: selected ? _primaryPurple : const Color(0xFF555555),
                                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 12,
                              ),
                              onSelected: (_) => setState(() => _activeness = a.value),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildCardGroup(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                        child: Text(
                          s.remarkInfo,
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: TextField(
                          controller: _extInfoCtrl,
                          minLines: 2,
                          maxLines: 4,
                          maxLength: 200,
                          style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
                          decoration: InputDecoration(
                            hintText: s.remarkHint,
                            hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                            border: InputBorder.none,
                            counterStyle: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryPurple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        elevation: 0,
                      ),
                      onPressed: _isSaving ? null : _submit,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              s.save,
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 绑定设备统一卡片（展示已选设备 + 支持点击多选/改绑）
  Widget _buildBoundDevicesCard(BuildContext context, DeviceProvider deviceProvider) {
    final s = S.of(context)!;
    final allDevices = deviceProvider.devices;
    final linkedMap = <String, LinkedDeviceDto>{
      for (final d in widget.initialPet?.linkedDevices ?? const <LinkedDeviceDto>[])
        if (d.deviceId.isNotEmpty) d.deviceId: d,
    };
    final deviceMap = <String, DeviceItemDto>{
      for (final d in allDevices)
        if (d.deviceId.isNotEmpty) d.deviceId: d,
    };

    final selectedList = _selectedDeviceIds.toList();

    return _buildCardGroup(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        s.boundDevices,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                      ),
                    ),
                    if (selectedList.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        s.deviceUnit(selectedList.length),
                        style: const TextStyle(fontSize: 12, color: Color(0xFF8C8C96)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => _showDeviceMultiPickerDialog(context, allDevices),
                icon: Icon(
                  selectedList.isEmpty ? Icons.add_link_rounded : Icons.tune_rounded,
                  size: 15,
                  color: _primaryPurple,
                ),
                label: Text(
                  selectedList.isEmpty ? s.selectDevice : s.modifyBinding,
                  style: const TextStyle(fontSize: 12.5, color: _primaryPurple, fontWeight: FontWeight.w600),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
        if (selectedList.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: GestureDetector(
              onTap: () => _showDeviceMultiPickerDialog(context, allDevices),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(color: const Color(0xFFF7F7FA), borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    const Icon(Icons.link_off_rounded, size: 18, color: Color(0xFFB0B0BC)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(s.noBoundDevice, style: const TextStyle(fontSize: 13, color: Color(0xFF8C8C96))),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Color(0xFFB0B0BC)),
                  ],
                ),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: List.generate(selectedList.length, (index) {
                final id = selectedList[index];
                final linked = linkedMap[id];
                final deviceItem = deviceMap[id];

                final productId = (deviceItem?.productId.isNotEmpty == true)
                    ? deviceItem!.productId
                    : (linked?.productId ?? '');
                final displayName = (deviceItem?.nickname.isNotEmpty == true)
                    ? deviceItem!.nickname
                    : ((linked?.nickname.isNotEmpty == true) ? linked!.nickname : id);
                final displayId = deviceItem != null ? deviceProvider.resolveDisplayId(deviceItem) : id;
                final linkedDateStr = (linked != null && linked.linkedAt > 0)
                    ? _formatDateFromTimestamp(linked.linkedAt)
                    : '';
                final isNewlyAdded = _isEditMode && !_initialDeviceIds.contains(id);

                return Padding(
                  padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFF7F7FA), borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          child: _buildDeviceThumbnail(
                            productId: productId,
                            fallbackIcon: Icons.devices_rounded,
                            fallbackColor: _primaryPurple,
                            size: 40,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    displayName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF333333),
                                    ),
                                  ),
                                  if (isNewlyAdded)
                                    _buildDeviceTag(
                                      label: s.pendingSave,
                                      bgColor: const Color(0xFFFFF4E5),
                                      textColor: const Color(0xFFD97706),
                                    ),
                                  if (linked?.isPrimary == true)
                                    _buildDeviceTag(
                                      label: s.primaryDevice,
                                      bgColor: _primaryPurple.withValues(alpha: 0.12),
                                      textColor: _primaryPurple,
                                    ),
                                  if (linked?.isDefaultOnDevice == true)
                                    _buildDeviceTag(
                                      label: s.defaultPet,
                                      bgColor: const Color(0xFFEEF7E6),
                                      textColor: const Color(0xFF6BA832),
                                    ),
                                ],
                              ),
                              if (linkedDateStr.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  s.boundOn(linkedDateStr),
                                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF8C8C96)),
                                ),
                              ],
                              if (displayId.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () async {
                                    await Clipboard.setData(ClipboardData(text: displayId));
                                    if (mounted) {
                                      context.showAppToast(message: s.deviceIdCopied, type: AppToastType.success);
                                    }
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'ID: $displayId',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11, color: Color(0xFFA0A0AC)),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.copy_rounded, size: 12, color: Color(0xFFA0A0AC)),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildDeviceTag({required String label, required Color bgColor, required Color textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: textColor, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildChoiceCard(String label, IconData icon, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? _primaryPurple.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? _primaryPurple : const Color(0xFFE5E5E5), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? _primaryPurple : Colors.grey, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected ? _primaryPurple : const Color(0xFF555555),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardGroup({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildTextFieldItem(
    String title,
    String hint,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF333333)),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              textAlign: TextAlign.end,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
