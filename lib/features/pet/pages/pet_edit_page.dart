import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../models/pet_dto.dart';
import '../pet_provider.dart';
import '../widgets/breed_picker_sheet.dart';
import '../widgets/pet_avatar_section.dart';
import '../widgets/pet_bound_devices_card.dart';
import '../widgets/pet_device_multi_picker_sheet.dart';
import '../widgets/pet_photo_guide_sheet.dart';
import '../widgets/pet_photo_section.dart';

class PetEditPage extends StatefulWidget {
  final PetDto? initialPet;
  const PetEditPage({super.key, this.initialPet});

  @override
  State<PetEditPage> createState() => _PetEditPageState();
}

class _PetEditPageState extends State<PetEditPage> {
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

  /// 判断单台设备是否属于需要 AI 视觉识别的设备（优先匹配 linkType，再查询产品能力注册表）
  bool _isAiRecognitionDevice(String deviceId, List<DeviceItemDto> allDevices) {
    for (final linked
        in widget.initialPet?.linkedDevices ?? const <LinkedDeviceDto>[]) {
      if (linked.deviceId == deviceId) {
        if (linked.linkType.trim().toLowerCase() == 'feeder') return true;
        if (ProductConstants.supportsAiRecognition(linked.productId))
          return true;
      }
    }
    for (final device in allDevices) {
      if (device.deviceId == deviceId) {
        if (ProductConstants.supportsAiRecognition(device.productId))
          return true;
      }
    }
    return false;
  }

  /// 当前已勾选的设备中是否包含 AI 识别设备
  bool _hasAiRecognitionDevice(List<DeviceItemDto> allDevices) {
    return _selectedDeviceIds.any(
      (id) => _isAiRecognitionDevice(id, allDevices),
    );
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
    final selected = await BreedPickerSheet.show(
      context,
      petType: _petType,
      selectedBreedCode: _breedCode,
    );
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
        message: isAiDevice
            ? S.of(context)!.aiPhotosTooManyHint(maxPhotos)
            : S.of(context)!.maxPhotosHint(maxPhotos),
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

  Future<void> _handleAvatarUpload(
    PetProvider provider,
    ImageSource source,
    S s,
  ) async {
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
        context.showAppToast(
          message: s.operationSuccess,
          type: AppToastType.success,
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  Future<void> _handlePhotoUpload(
    PetProvider provider,
    ImageSource source,
    S s, {
    required int maxPhotos,
  }) async {
    if (_isUploadingPhoto || _photos.length >= maxPhotos) return;
    setState(() => _isUploadingPhoto = true);
    try {
      final uploadRes = await provider.uploadAvatar(source);
      if (!mounted) return;

      if (uploadRes != null && uploadRes.avatar.isNotEmpty) {
        setState(() {
          if (_photos.length < maxPhotos) {
            _photos.add(
              PetPhotoDto(key: uploadRes.avatar, url: uploadRes.avatarDisplay),
            );
          }
        });
        context.showAppToast(
          message: s.operationSuccess,
          type: AppToastType.success,
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  /// 多选设备弹窗（新增与编辑共用；新关联喂食器时联动提示照片数量）
  Future<void> _showDeviceMultiPickerDialog(List<DeviceItemDto> devices) async {
    final s = S.of(context)!;
    final deviceProvider = context.read<DeviceProvider>();
    final bool wasAiDevice = _hasAiRecognitionDevice(devices);

    final picked = await PetDeviceMultiPickerSheet.show(
      context,
      devices: devices,
      initialSelectedIds: _selectedDeviceIds,
      deviceProvider: deviceProvider,
    );
    if (picked == null || !mounted) return;

    setState(() {
      _selectedDeviceIds
        ..clear()
        ..addAll(picked);
    });

    // 若本次新勾选了 AI 识别设备，根据当前照片状态给予轻量提示
    final isNowAiDevice = _hasAiRecognitionDevice(devices);
    if (!wasAiDevice && isNowAiDevice && mounted) {
      if (_photos.length > PetPhotoSection.kAiRecommendedMaxPhotos) {
        context.showAppToast(
          message: s.aiTrimPhotosHint,
          type: AppToastType.info,
        );
      } else if (_avatarPath.isEmpty ||
          _photos.length < PetPhotoSection.kAiRecommendedMaxPhotos) {
        context.showAppToast(
          message: s.aiCompletePhotosHint,
          type: AppToastType.info,
        );
      }
    }
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initialDate = _birthTimestamp != null
        ? DateTime.fromMillisecondsSinceEpoch(
            _birthTimestamp!,
            isUtc: true,
          ).toLocal()
        : DateTime(now.year - 1, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isAfter(now) ? now : initialDate,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: S.of(context)!.selectBirthDate,
    );
    if (picked != null && mounted) {
      setState(() {
        _birthTimestamp = picked.toUtc().millisecondsSinceEpoch;
      });
    }
  }

  /// 绑定喂食器且照片超过 2 张时的保存前软提醒
  Future<bool> _confirmSaveWhenPhotosOverAiLimit() async {
    final s = S.of(context)!;
    final goTrim = await context.showAppDialog(
      title: s.photoCountNotice,
      content: s.photoOverLimitContent,
      cancelText: s.saveAnyway,
      confirmText: s.goTrim,
    );

    if (goTrim == true) {
      final photoCtx = _photoSectionKey.currentContext;
      if (photoCtx != null && photoCtx.mounted) {
        Scrollable.ensureVisible(
          photoCtx,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 0.2,
        );
      }
      return false;
    }
    return goTrim == false;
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

    final goUpload = await context.showAppDialog(
      title: s.photoSupplementNotice,
      content: tipText,
      cancelText: s.uploadLater,
      confirmText: s.goUpload,
    );

    if (goUpload == true) {
      final targetCtx =
          (missingAvatar ? _avatarSectionKey : _photoSectionKey).currentContext;
      if (targetCtx != null && targetCtx.mounted) {
        Scrollable.ensureVisible(
          targetCtx,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 0.2,
        );
      }
      return false;
    }
    return goUpload == false;
  }

  Future<void> _submit() async {
    if (_isUploadingAvatar || _isUploadingPhoto) {
      context.showAppToast(
        message: S.of(context)!.uploadingImage,
        type: AppToastType.info,
      );
      return;
    }

    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      context.showAppToast(
        message: S.of(context)!.enterPetNickname,
        type: AppToastType.warning,
      );
      return;
    }
    if (_breedCode.isEmpty) {
      context.showAppToast(
        message: S.of(context)!.selectPetBreed,
        type: AppToastType.warning,
      );
      return;
    }

    final allDevices = context.read<DeviceProvider>().devices;
    final bool isAiDevice = _hasAiRecognitionDevice(allDevices);
    if (isAiDevice &&
        _photos.length > PetPhotoSection.kAiRecommendedMaxPhotos) {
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
    final photoKeys = _photos
        .take(PetPhotoSection.kDefaultMaxPhotos)
        .map((e) => e.key)
        .toList();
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
        deviceIds: _hasDeviceSelectionChanged
            ? _selectedDeviceIds.toList()
            : null,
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
        deviceIds: _selectedDeviceIds.isNotEmpty
            ? _selectedDeviceIds.toList()
            : null,
      );
    }

    if (mounted) {
      setState(() => _isSaving = false);
      if (ok) {
        context.showAppToast(
          message: S.of(context)!.operationSuccess,
          type: AppToastType.success,
        );
        AppCommonAppBar.popOrFallback(
          context,
          fallbackRoute: AppRoutes.petList,
        );
      } else {
        final msg = provider.errorMsg.isNotEmpty
            ? provider.errorMsg
            : S.of(context)!.saveFailed;
        context.showAppToast(message: msg, type: AppToastType.error);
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
          context.showAppToast(
            message: S.of(context)!.savingPleaseWait,
            type: AppToastType.info,
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBg,
        appBar: AppCommonAppBar(
          title: _isEditMode ? s.editPet : s.addPet,
          backgroundColor: Colors.transparent,
          onBack: () {
            if (isBusy) {
              context.showAppToast(
                message: S.of(context)!.savingPleaseWait,
                type: AppToastType.info,
              );
              return;
            }
            AppCommonAppBar.popOrFallback(
              context,
              fallbackRoute: AppRoutes.petList,
            );
          },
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
                  PetAvatarSection(
                    key: _avatarSectionKey,
                    avatarDisplay: _avatarDisplay,
                    isUploading: _isUploadingAvatar,
                    isAiDevice: isAiDevice,
                    onPickAvatar: () => _showImagePicker(isAvatar: true),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _buildChoiceCard(
                          s.cat,
                          Icons.pets,
                          _petType == 'cat',
                          () => _onPetTypeChanged('cat'),
                        ),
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

                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextFieldItem(
                          s.nameLabel,
                          s.enterPetName,
                          _nameCtrl,
                        ),
                        const Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: AppColors.divider,
                        ),
                        ListTile(
                          title: Text(
                            s.breed,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMain,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 180,
                                ),
                                child: Text(
                                  _breedName.isNotEmpty
                                      ? _breedName
                                      : (_breedCode.isNotEmpty
                                            ? _breedCode
                                            : s.selectBreed),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _breedCode.isNotEmpty
                                        ? AppColors.textMain
                                        : AppColors.textHint,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: AppColors.textDisabled,
                                size: 14,
                              ),
                            ],
                          ),
                          onTap: _openBreedPicker,
                        ),
                        const Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: AppColors.divider,
                        ),
                        _buildTextFieldItem(
                          s.weightKgLabel,
                          s.weightExample,
                          _weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: AppColors.divider,
                        ),
                        ListTile(
                          title: Text(
                            s.birthday,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMain,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _birthTimestamp != null
                                    ? _formatDateFromTimestamp(_birthTimestamp!)
                                    : s.selectBirthday,
                                style: TextStyle(
                                  color: _birthTimestamp != null
                                      ? AppColors.textMain
                                      : AppColors.textHint,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: AppColors.textDisabled,
                                size: 14,
                              ),
                            ],
                          ),
                          onTap: _pickBirthDate,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 绑定设备卡片（新增与编辑共用，支持多选与改绑）
                  PetBoundDevicesCard(
                    selectedDeviceIds: _selectedDeviceIds,
                    initialDeviceIds: _initialDeviceIds,
                    isEditMode: _isEditMode,
                    initialLinkedDevices:
                        widget.initialPet?.linkedDevices ??
                        const <LinkedDeviceDto>[],
                    deviceProvider: deviceProvider,
                    onEditBindingTap: () =>
                        _showDeviceMultiPickerDialog(deviceProvider.devices),
                  ),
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

                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                          child: Text(
                            s.gender,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: Wrap(
                            spacing: 8,
                            children: PetSex.values.map((sex) {
                              final selected = _sex == sex.value;
                              return ChoiceChip(
                                label: Text(sex.getLocalizedLabel(s)),
                                selected: selected,
                                selectedColor: AppColors.primary.withValues(
                                  alpha: 0.15,
                                ),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 12,
                                ),
                                onSelected: (_) =>
                                    setState(() => _sex = sex.value),
                              );
                            }).toList(),
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: AppColors.divider,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                          child: Text(
                            s.activenessLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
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
                                selectedColor: AppColors.primary.withValues(
                                  alpha: 0.15,
                                ),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 12,
                                ),
                                onSelected: (_) =>
                                    setState(() => _activeness = a.value),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                          child: Text(
                            s.remarkInfo,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: TextField(
                            controller: _extInfoCtrl,
                            minLines: 2,
                            maxLines: 4,
                            maxLength: 200,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textMain,
                            ),
                            decoration: InputDecoration(
                              hintText: s.remarkHint,
                              hintStyle: const TextStyle(
                                color: AppColors.textHint,
                                fontSize: 13,
                              ),
                              border: InputBorder.none,
                              counterStyle: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textHint,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _isSaving ? null : _submit,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              s.save,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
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

  Widget _buildChoiceCard(
    String label,
    IconData icon,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.primary : AppColors.textHint,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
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
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textMain,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 14, color: AppColors.textMain),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: 13,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
