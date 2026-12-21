import 'package:get_it/get_it.dart';

import 'package:fullxpet/common/config/app_config.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/common/providers/user_provider.dart';
import 'package:fullxpet/common/repositories/home_repository.dart';
import 'package:fullxpet/common/services/region_service.dart';
import 'package:fullxpet/core/hardware/bluetooth_manager.dart';
import 'package:fullxpet/core/hardware/mqtt_manager.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/core/services/nav_service.dart';
import 'package:fullxpet/core/services/session_manager.dart';
import 'package:fullxpet/core/storage/token_manager.dart';
import 'package:fullxpet/features/auth/repositories/auth_repository.dart';
import 'package:fullxpet/features/device/device_add/repositories/device_add_repository.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/products/feeder/repositories/feeder_audio_repository.dart';
import 'package:fullxpet/features/device/products/feeder/repositories/feeder_event_repository.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/features/feedback/repositories/feedback_repository.dart';
import 'package:fullxpet/features/health/repositories/health_repository.dart';
import 'package:fullxpet/features/pet/pet_provider.dart';
import 'package:fullxpet/features/pet/repositories/pet_repository.dart';
import 'package:fullxpet/features/user/repositories/user_repository.dart';
import 'package:fullxpet/routes/app_router.dart';

final locator = GetIt.instance;

void setupLocator({AppConfig? config}) {
  final appConfig = config ?? AppConfig.prod();
  TokenManager.init(accessKey: appConfig.accessTokenKey);

  // ==================== 1. 配置与基础服务 ====================
  locator.registerSingleton<AppConfig>(appConfig);
  locator.registerLazySingleton<LocaleProvider>(() => LocaleProvider());

  // 统一会话管理器：集中注册各模块登出清理钩子，彻底解除 UserProvider 对业务模块的反向依赖
  locator.registerLazySingleton<SessionManager>(() {
    final manager = SessionManager(onSessionCleared: () => NavService.go(AppRoutes.login));
    manager.registerCleanup(() => locator<HomeRepository>().clearCache());
    manager.registerCleanup(() => locator<DeviceRepository>().clearPool());
    manager.registerCleanup(() => locator<DeviceProvider>().reset());
    manager.registerCleanup(() => locator<PetRepository>().clearCache());
    manager.registerCleanup(() => locator<PetProvider>().reset());
    manager.registerCleanup(() => locator<UserProvider>().reset());
    return manager;
  });

  // 网络客户端：通过回调注入 401 处理与兜底多语言文案，解除 core 对 common 的反向依赖
  locator.registerLazySingleton<ApiClient>(
    () => ApiClient(
      baseUrl: appConfig.baseUrl,
      onUnauthorized: () => locator<SessionManager>().clearSession(),
      fallbackErrorMessage: () => locator<LocaleProvider>().l10n.requestFailed,
    ),
  );

  // 硬件通信服务
  locator.registerLazySingleton<BluetoothManager>(() => BluetoothManager()..init());
  locator.registerLazySingleton<MqttManager>(() => MqttManager());

  // 区域与数据中心服务
  locator.registerLazySingleton<RegionService>(() => RegionService());

  // ==================== 2. 数据仓库层 ====================
  locator.registerLazySingleton<HomeRepository>(() => HomeRepository());
  locator.registerLazySingleton<AuthRepository>(() => AuthRepository());
  locator.registerLazySingleton<DeviceRepository>(() => DeviceRepository());
  locator.registerLazySingleton<DeviceAddRepository>(() => DeviceAddRepository());
  locator.registerLazySingleton<FeederAudioRepository>(() => FeederAudioRepository());
  locator.registerLazySingleton<FeederEventRepository>(() => FeederEventRepository());
  locator.registerLazySingleton<UserRepository>(() => UserRepository());
  locator.registerLazySingleton<FeedbackRepository>(() => FeedbackRepository());
  locator.registerLazySingleton<PetRepository>(() => PetRepository());
  locator.registerLazySingleton<HealthRepository>(() => HealthRepository());

  // ==================== 3. 全局状态层 ====================
  locator.registerLazySingleton<UserProvider>(() => UserProvider());
  locator.registerLazySingleton<DeviceProvider>(() => DeviceProvider());
  locator.registerLazySingleton<PetProvider>(() => PetProvider());
}
