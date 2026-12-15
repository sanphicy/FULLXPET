import 'package:flutter/material.dart';
import 'package:fullxpet/features/pet/models/pet_dto.dart';
import 'package:fullxpet/features/pet/pages/pet_edit_page.dart';
import 'package:fullxpet/features/pet/pages/pet_list_page.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:fullxpet/common/config/app_constants.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/pages/web_view_page.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/core/services/nav_service.dart';

// Splash
import 'package:fullxpet/features/splash/pages/splash_page.dart';
import 'package:fullxpet/features/splash/pages/welcome_page.dart';

// Auth
import 'package:fullxpet/features/auth/pages/forgot_password_page.dart';
import 'package:fullxpet/features/auth/pages/login_page.dart';
import 'package:fullxpet/features/auth/pages/register_page.dart';
import 'package:fullxpet/features/auth/viewmodels/forgot_password_view_model.dart';
import 'package:fullxpet/features/auth/viewmodels/login_view_model.dart';
import 'package:fullxpet/features/auth/viewmodels/register_view_model.dart';

// Home Shell & Tabs
import 'package:fullxpet/features/home/home_shell_page.dart';
import 'package:fullxpet/features/device/device_list/device_list_page.dart';
import 'package:fullxpet/features/user/pages/user_page.dart';

// Device
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/device_add/device_add_provider.dart';
import 'package:fullxpet/features/device/device_add/pages/device_add_search_page.dart';
import 'package:fullxpet/features/device/products/litter_box/viewmodels/litter_box_viewmodel.dart';
import 'package:fullxpet/features/device/products/litter_box/pages/litter_box_manager_page.dart';
import 'package:fullxpet/features/device/products/litter_box/pages/litter_box_setting_page.dart';
import 'package:fullxpet/features/device/products/litter_box/pages/time_zone_search_page.dart';
import 'package:fullxpet/features/device/products/litter_box/pages/timer_mode_page.dart';
import 'package:fullxpet/features/device/products/litter_box/pages/weighing_calibration_page.dart';
import 'package:fullxpet/features/device/products/litter_box/pages/wifi_info_page.dart';
import 'package:fullxpet/features/device/products/feeder/viewmodels/feeder_viewmodel.dart';
import 'package:fullxpet/features/device/products/feeder/pages/feeder_manager_page.dart';
import 'package:fullxpet/features/device/products/feeder/pages/feeder_setting_page.dart';
import 'package:fullxpet/features/device/products/feeder/viewmodels/feeder_audio_viewmodel.dart';
import 'package:fullxpet/features/device/products/feeder/pages/feeder_audio_page.dart';

// User
import 'package:fullxpet/features/user/pages/about_us_page.dart';
import 'package:fullxpet/features/user/pages/personal_info_page.dart';

// Feedback
import 'package:fullxpet/features/feedback/pages/feedback_detail_page.dart';
import 'package:fullxpet/features/feedback/pages/feedback_list_page.dart';
import 'package:fullxpet/features/feedback/pages/feedback_page.dart';

// 统计
import 'package:fullxpet/features/health/pages/health_stats_page.dart';
import 'package:fullxpet/features/health/viewmodels/health_stats_provider.dart';

class AppRoutes {
  // Splash & Auth
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot_password';

  // Shell Tabs
  static const home = '/home';
  static const tabDevice = '/home/device';
  static const tabUsage = '/home/usage';
  static const tabUser = '/home/user';

  // Device - LitterBox 域
  static const litterBoxManager = '/device/litter_box/:id';
  static const litterBoxSetting = 'setting';
  static const litterBoxTimezone = 'timezone';
  static const litterBoxTimer = 'timer';
  static const litterBoxWifi = 'wifi';
  static const litterBoxWeighing = 'weighing';

  // Device - Feeder 域
  static const feederManager = '/device/feeder/:id';
  static const feederSetting = 'setting';
  static const feederAudio = 'audio';
  static String feederAudioPath(String id) => '/device/feeder/$id/setting/audio';

  // Device - 未登记品类拦截页
  static const deviceUnsupported = '/device/unsupported';

  // Device - Add
  static const deviceAddSearch = '/device_add_search';

  /// 外部入口（设备列表、配网成功弹窗等）统一按 productId 映射外壳路径
  static String deviceManagerPath(String id, {required String productId}) {
    switch (ProductConstants.resolveCategory(productId)) {
      case DeviceCategory.litterBox:
        return '/device/litter_box/$id';
      case DeviceCategory.feeder:
        return '/device/feeder/$id';
      case DeviceCategory.unknown:
        return deviceUnsupported;
    }
  }

  // 猫砂盆内部跳转路径
  static String litterBoxSettingPath(String id) => '/device/litter_box/$id/setting';
  static String timezonePath(String id) => '/device/litter_box/$id/setting/timezone';
  static String deviceTimerPath(String id) => '/device/litter_box/$id/setting/timer';
  static String deviceWifiPath(String id) => '/device/litter_box/$id/setting/wifi';
  static String deviceWeighingPath(String id) => '/device/litter_box/$id/setting/weighing';

  // 喂食器内部跳转路径
  static String feederSettingPath(String id) => '/device/feeder/$id/setting';

  // User & Common
  static const personalInfo = '/personal_info';
  static const aboutUs = '/about_us';
  static const feedback = '/feedback';
  static const webView = '/web_view';
  static const feedbackList = '/feedback_list';
  static const feedbackDetail = '/feedback_detail/:id';
  static String feedbackDetailPath(String id) => '/feedback_detail/$id';

  // Pet
  static const petList = '/pet_list';
  static const petEdit = '/pet_edit';
}

class AppRouter {
  /// 喂食器会话外壳专用路由观察者（仅监听 PageRoute，不响应弹窗/底窗）
  static final RouteObserver<PageRoute<dynamic>> feederRouteObserver = RouteObserver<PageRoute<dynamic>>();

  static final GoRouter router = GoRouter(
    navigatorKey: NavService.rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [..._splashRoutes, ..._authRoutes, _homeShellRoute, ..._deviceRoutes, ..._userRoutes, ..._commonRoutes],
  );

  static final List<GoRoute> _splashRoutes = [
    GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashPage()),
    GoRoute(path: AppRoutes.welcome, builder: (context, state) => const WelcomePage()),
  ];

  static final List<GoRoute> _authRoutes = [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => ChangeNotifierProvider(create: (_) => LoginViewModel(), child: const LoginPage()),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) =>
          ChangeNotifierProvider(create: (_) => RegisterViewModel(), child: const RegisterPage()),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) =>
          ChangeNotifierProvider(create: (_) => ForgotPasswordViewModel(), child: const ForgotPasswordPage()),
    ),
  ];

  static final StatefulShellRoute _homeShellRoute = StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) {
      return HomeShellPage(navigationShell: navigationShell);
    },
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(path: AppRoutes.home, redirect: (_, __) => AppRoutes.tabDevice),
          GoRoute(path: AppRoutes.tabDevice, builder: (context, state) => const DeviceListPage()),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.tabUsage,
            builder: (context, state) => ChangeNotifierProvider(
              create: (ctx) => HealthStatsProvider(deviceProvider: ctx.read<DeviceProvider>()),
              child: const HealthStatsPage(),
            ),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [GoRoute(path: AppRoutes.tabUser, builder: (context, state) => const UserPage())],
      ),
    ],
  );

  static final List<RouteBase> _deviceRoutes = [
    // 1. 猫砂盆独立会话外壳：管理页 -> 设置页 -> 4 个工具子页共享同一个 LitterBoxViewModel
    ShellRoute(
      builder: (context, state, child) {
        final id = state.pathParameters['id'] ?? '';
        return ChangeNotifierProvider<LitterBoxViewModel>(
          key: ValueKey('litter_box_session_$id'),
          create: (_) => LitterBoxViewModel()..initDevice(id),
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: AppRoutes.litterBoxManager,
          builder: (context, state) => LitterBoxManagerPage(deviceId: state.pathParameters['id'] ?? ''),
          routes: [
            GoRoute(
              path: AppRoutes.litterBoxSetting,
              builder: (context, state) => LitterBoxSettingPage(deviceId: state.pathParameters['id'] ?? ''),
              routes: [
                GoRoute(path: AppRoutes.litterBoxTimezone, builder: (context, state) => const TimeZoneSearchPage()),
                GoRoute(path: AppRoutes.litterBoxTimer, builder: (context, state) => const TimerModePage()),
                GoRoute(path: AppRoutes.litterBoxWifi, builder: (context, state) => const WifiInfoPage()),
                GoRoute(
                  path: AppRoutes.litterBoxWeighing,
                  builder: (context, state) => const WeighingCalibrationPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // 2. 喂食器独立会话外壳：管理页 -> 设置页共享同一个 FeederViewModel
    ShellRoute(
      observers: [feederRouteObserver],
      builder: (context, state, child) {
        final id = state.pathParameters['id'] ?? '';
        return ChangeNotifierProvider<FeederViewModel>(
          key: ValueKey('feeder_session_$id'),
          create: (_) => FeederViewModel()..initDevice(id),
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: AppRoutes.feederManager,
          builder: (context, state) => FeederManagerPage(deviceId: state.pathParameters['id'] ?? ''),
          routes: [
            GoRoute(
              path: AppRoutes.feederSetting,
              builder: (context, state) => FeederSettingPage(deviceId: state.pathParameters['id'] ?? ''),
              routes: [
                GoRoute(
                  path: AppRoutes.feederAudio,
                  builder: (context, state) {
                    final id = state.pathParameters['id'] ?? '';
                    return ChangeNotifierProvider<FeederAudioViewModel>(
                      create: (_) => FeederAudioViewModel(deviceId: id)..loadAudios(),
                      child: const FeederAudioPage(),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // 3. 未登记品类显式拦截页
    GoRoute(
      path: AppRoutes.deviceUnsupported,
      builder: (context, state) {
        final s = S.of(context)!;
        return Scaffold(
          appBar: AppCommonAppBar(title: s.deviceUnsupportedTitle, fallbackRoute: AppRoutes.tabDevice),
          body: Center(child: Text(s.deviceUnsupportedDesc)),
        );
      },
    ),

    // 4. 配网独立会话：单页发现 + 底部半屏弹窗三态切换
    GoRoute(
      path: AppRoutes.deviceAddSearch,
      builder: (context, state) => ChangeNotifierProvider<DeviceAddProvider>(
        create: (_) => DeviceAddProvider(),
        child: const DeviceAddSearchPage(),
      ),
    ),
  ];

  static final List<GoRoute> _userRoutes = [
    GoRoute(path: AppRoutes.personalInfo, builder: (context, state) => const PersonalInfoPage()),
    GoRoute(path: AppRoutes.aboutUs, builder: (context, state) => const AboutUsPage()),
    GoRoute(path: AppRoutes.feedback, builder: (context, state) => const FeedbackPage()),
    GoRoute(path: AppRoutes.petList, builder: (context, state) => const PetListPage()),
    GoRoute(
      path: AppRoutes.petEdit,
      builder: (context, state) {
        final pet = state.extra as PetDto?;
        return PetEditPage(initialPet: pet);
      },
    ),
    GoRoute(path: AppRoutes.feedbackList, builder: (context, state) => const FeedbackListPage()),
    GoRoute(
      path: AppRoutes.feedbackDetail,
      builder: (context, state) => FeedbackDetailPage(feedbackId: state.pathParameters['id'] ?? ''),
    ),
  ];

  static final List<GoRoute> _commonRoutes = [
    GoRoute(
      path: AppRoutes.webView,
      builder: (context, state) {
        final s = S.of(context)!;
        final args = state.extra as Map<String, dynamic>? ?? {};
        final title = args['title']?.toString() ?? s.webViewDefaultTitle;
        final rawUrl = args['url']?.toString().trim() ?? '';
        final url = rawUrl.isNotEmpty ? rawUrl : AppConstants.officialWebsite;
        return WebViewPage(title: title, url: url);
      },
    ),
  ];
}
