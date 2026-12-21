import 'package:image_picker/image_picker.dart';
import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/locator.dart';
import 'models/pet_dto.dart';
import 'repositories/pet_repository.dart';

class PetProvider extends BaseProvider {
  final PetRepository _petRepo = locator<PetRepository>();

  List<PetDto> _pets = [];
  List<PetDto> get pets => _pets;

  PetDto? _selectedPet;
  PetDto? get selectedPet => _selectedPet;

  /// 会话代数：每次 reset() 递增，隔离退出/强退前发出的在途宠物请求回写
  int _sessionEpoch = 0;

  /// 清空宠物列表与选中态（退出登录 / 注销账号 / 401 强退时调用）
  void reset() {
    _sessionEpoch++;
    _pets = [];
    _selectedPet = null;
    clearError();
    setLoading(false);
    notifyListeners();
  }

  void selectPet(PetDto pet) {
    _selectedPet = pet;
    notifyListeners();
  }

  /// 刷新宠物列表
  Future<void> fetchPets({String? locale}) async {
    final int epoch = _sessionEpoch;
    setLoading(true);
    clearError();
    try {
      final list = await _petRepo.getPetList(locale: locale);
      if (isDisposed || epoch != _sessionEpoch) return;
      _pets = list;
      if (_selectedPet != null) {
        final idx = _pets.indexWhere((p) => p.id == _selectedPet!.id);
        _selectedPet = idx != -1 ? _pets[idx] : (_pets.isNotEmpty ? _pets.first : null);
      } else if (_pets.isNotEmpty) {
        _selectedPet = _pets.first;
      }
    } catch (e) {
      if (isDisposed || epoch != _sessionEpoch) return;
      setError(ApiException.from(e).message);
    } finally {
      if (!isDisposed && epoch == _sessionEpoch) {
        setLoading(false);
        notifyListeners();
      }
    }
  }

  /// 上传头像 / 照片
  Future<PetAvatarDto?> uploadAvatar(ImageSource source) async {
    final int epoch = _sessionEpoch;
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source, imageQuality: 80, maxWidth: 800);
      if (image == null || isDisposed || epoch != _sessionEpoch) return null;

      setLoading(true);
      clearError();
      final result = await _petRepo.uploadPetAvatar(image);
      if (isDisposed || epoch != _sessionEpoch) return null;
      return result;
    } catch (e) {
      if (!isDisposed && epoch == _sessionEpoch) {
        setError(ApiException.from(e).message);
      }
      return null;
    } finally {
      if (!isDisposed && epoch == _sessionEpoch) {
        setLoading(false);
      }
    }
  }

  /// 新增宠物（支持多设备绑定，空头像/空设备列表不传字段；photos 与 avatar 严格隔离，无照片时传 []）
  Future<bool> savePet({
    required String petType,
    required String name,
    required String avatarPath,
    List<String>? photoKeys,
    required int sex,
    required int activeness,
    required int? birth,
    required int weight,
    required String breedCode,
    String extInfo = '',
    List<String>? deviceIds,
  }) async {
    final int epoch = _sessionEpoch;
    setLoading(true);
    clearError();
    try {
      // 严守 avatar 与 photos 隔离契约：不再使用 avatarPath 兜底写入 photos，允许按 [] 提交
      final keys = photoKeys ?? const <String>[];
      final photosList = [
        for (final k in keys)
          if (k.trim().isNotEmpty) {'key': k.trim()},
      ];
      final validDeviceIds = (deviceIds ?? const <String>[])
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();

      final payload = <String, dynamic>{
        'petType': petType,
        'name': name,
        if (avatarPath.isNotEmpty) 'avatar': avatarPath,
        'photos': photosList,
        'sex': sex,
        'activeness': activeness,
        if (birth != null) 'birth': birth,
        'weight': weight,
        'breedCode': breedCode,
        'extInfo': extInfo,
        if (validDeviceIds.isNotEmpty) 'deviceIds': validDeviceIds,
      };

      final createdPet = await _petRepo.createPet(payload);
      if (isDisposed || epoch != _sessionEpoch) return false;
      _pets.insert(0, createdPet);
      _selectedPet = createdPet;
      notifyListeners();
      return true;
    } catch (e) {
      if (!isDisposed && epoch == _sessionEpoch) {
        setError(ApiException.from(e).message, showToast: false);
      }
      return false;
    } finally {
      if (!isDisposed && epoch == _sessionEpoch) {
        setLoading(false);
      }
    }
  }

  /// 更新宠物（支持多设备改绑/多绑，空头像/未变更或空设备列表不传字段）
  Future<bool> updatePet({
    required String petId,
    required String petType,
    required String name,
    required String avatarPath,
    required List<String> photoKeys,
    required int sex,
    required int activeness,
    required int? birth,
    required int weight,
    required String breedCode,
    String extInfo = '',
    List<String>? deviceIds,
  }) async {
    final int epoch = _sessionEpoch;
    setLoading(true);
    clearError();
    try {
      final validDeviceIds = (deviceIds ?? const <String>[])
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();

      final payload = <String, dynamic>{
        'petType': petType,
        'name': name,
        if (avatarPath.isNotEmpty) 'avatar': avatarPath,
        'photos': [
          for (final k in photoKeys)
            if (k.trim().isNotEmpty) {'key': k.trim()},
        ],
        'sex': sex,
        'activeness': activeness,
        if (birth != null) 'birth': birth,
        'weight': weight,
        'breedCode': breedCode,
        'extInfo': extInfo,
        if (deviceIds != null) 'deviceIds': validDeviceIds,
      };

      final updatedPet = await _petRepo.updatePet(petId, payload);
      if (isDisposed || epoch != _sessionEpoch) return false;
      final index = _pets.indexWhere((p) => p.id == petId);
      if (index != -1) {
        _pets[index] = updatedPet;
        if (_selectedPet?.id == petId) {
          _selectedPet = updatedPet;
        }
        notifyListeners();
      }
      return true;
    } catch (e) {
      if (!isDisposed && epoch == _sessionEpoch) {
        setError(ApiException.from(e).message, showToast: false);
      }
      return false;
    } finally {
      if (!isDisposed && epoch == _sessionEpoch) {
        setLoading(false);
      }
    }
  }

  /// 删除宠物
  Future<bool> deletePet(String petId) async {
    final int epoch = _sessionEpoch;
    setLoading(true);
    clearError();
    try {
      await _petRepo.deletePet(petId);
      if (isDisposed || epoch != _sessionEpoch) return false;
      _pets.removeWhere((p) => p.id == petId);
      if (_selectedPet?.id == petId) {
        _selectedPet = _pets.isNotEmpty ? _pets.first : null;
      }
      notifyListeners();
      return true;
    } catch (e) {
      if (!isDisposed && epoch == _sessionEpoch) {
        setError(ApiException.from(e).message);
      }
      return false;
    } finally {
      if (!isDisposed && epoch == _sessionEpoch) {
        setLoading(false);
      }
    }
  }
}
