import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/common/services/region_service.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/core/storage/token_manager.dart';
import 'package:fullxpet/locator.dart';

enum BootstrapResult { authenticated, unauthenticated, error }

class SplashViewModel extends BaseProvider {
  final RegionService _regionService = locator<RegionService>();

  Future<BootstrapResult> bootstrapApp() async {
    final startTime = DateTime.now();
    bool loggedIn = false;

    try {
      // 检查登录态
      loggedIn = await TokenManager.isLoggedIn();

      // 初始化数据中心与区域引导
      await _regionService.initBootstrap(isLoggedIn: loggedIn);
    } catch (e) {
      setError(ApiException.from(e).message);
      // 弱网等异常下，若本地仍持有 Token，优先允许进入首页而非跳转欢迎页
      return loggedIn ? BootstrapResult.authenticated : BootstrapResult.error;
    }

    // 保证 Logo 至少展示 1 秒防跳闪
    final elapsed = DateTime.now().difference(startTime).inMilliseconds;
    if (elapsed < 1000) {
      await Future.delayed(Duration(milliseconds: 1000 - elapsed));
    }

    return loggedIn
        ? BootstrapResult.authenticated
        : BootstrapResult.unauthenticated;
  }
}
