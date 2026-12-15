import 'package:dio/dio.dart';
import 'package:fullxpet/common/models/user_dto.dart';
import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/core/network/api_endpoints.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/core/services/session_manager.dart';
import 'package:fullxpet/locator.dart';

class UserProvider extends BaseProvider {
  UserDto _user = const UserDto();
  UserDto get user => _user;

  /// 会话代数：每次 reset() 递增，拦截退出/强退前发出的在途用户信息响应回写
  int _sessionEpoch = 0;

  final Dio _dio = locator<ApiClient>().dio;
  final SessionManager _sessionManager = locator<SessionManager>();

  /// 手动更新全局用户数据
  void updateUser(UserDto newUser) {
    _user = newUser;
    notifyListeners();
  }

  /// 重置自身用户态（由 SessionManager 在登出 / 注销 / 401 强退时回调）
  void reset() {
    _sessionEpoch++;
    _user = const UserDto();
    clearError();
    setLoading(false);
    notifyListeners();
  }

  /// 获取或静默拉取全局用户信息
  Future<void> fetchUserInfo({bool isSilent = false}) async {
    final int epoch = _sessionEpoch;
    if (!isSilent && _user.userId.isEmpty) {
      setLoading(true);
    }
    try {
      final res = await _dio.get(ApiEndpoints.userInfo);
      if (isDisposed || epoch != _sessionEpoch) return;
      if (res.data is Map<String, dynamic>) {
        _user = UserDto.fromJson(res.data as Map<String, dynamic>);
        notifyListeners();
      }
    } catch (e) {
      if (isDisposed || epoch != _sessionEpoch) return;
      final err = ApiException.from(e);
      final isUnauthorized =
          err.code != null && err.code.toString().startsWith('401');
      // 401 会话过期已由 ApiClient 拦截器统一触发 SessionManager.clearSession()，此处不重复清理也不重复弹窗
      if (!isUnauthorized && !isSilent) {
        setError(err.message);
      }
    } finally {
      if (!isDisposed && epoch == _sessionEpoch && isLoading) {
        setLoading(false);
      }
    }
  }

  /// 委托 SessionManager 统一清空本地会话与各模块缓存并跳转登录页
  Future<void> clearSession() => _sessionManager.clearSession();

  /// 全局退出登录并清理状态
  Future<void> logout() async {
    final int epoch = _sessionEpoch;
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (_) {
    } finally {
      // 若登出接口返回 401 且拦截器已完成一次会话清理（_sessionEpoch 已递增），则不重复执行
      if (epoch == _sessionEpoch) {
        await clearSession();
      }
    }
  }
}
