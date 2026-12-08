import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S? of(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @login.
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get login;

  /// No description provided for @register.
  ///
  /// In zh, this message translates to:
  /// **'去注册'**
  String get register;

  /// No description provided for @createAccount.
  ///
  /// In zh, this message translates to:
  /// **'创建账号'**
  String get createAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In zh, this message translates to:
  /// **'忘记密码'**
  String get forgotPassword;

  /// No description provided for @phoneLogin.
  ///
  /// In zh, this message translates to:
  /// **'手机号'**
  String get phoneLogin;

  /// No description provided for @emailLogin.
  ///
  /// In zh, this message translates to:
  /// **'邮箱'**
  String get emailLogin;

  /// No description provided for @emailHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入账号/邮箱/手机号'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入密码'**
  String get passwordHint;

  /// No description provided for @newPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'设置新密码'**
  String get newPasswordHint;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'确认密码'**
  String get confirmPasswordHint;

  /// No description provided for @enterCode.
  ///
  /// In zh, this message translates to:
  /// **'请输入验证码'**
  String get enterCode;

  /// No description provided for @sendCode.
  ///
  /// In zh, this message translates to:
  /// **'获取验证码'**
  String get sendCode;

  /// No description provided for @emptyAccountOrPassword.
  ///
  /// In zh, this message translates to:
  /// **'请填写完整信息'**
  String get emptyAccountOrPassword;

  /// No description provided for @invalidAccountFormat.
  ///
  /// In zh, this message translates to:
  /// **'账号格式不正确'**
  String get invalidAccountFormat;

  /// No description provided for @passwordMismatch.
  ///
  /// In zh, this message translates to:
  /// **'两次输入的密码不一致'**
  String get passwordMismatch;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In zh, this message translates to:
  /// **'密码重置成功，请重新登录'**
  String get resetPasswordSuccess;

  /// No description provided for @hasAccountGoLogin.
  ///
  /// In zh, this message translates to:
  /// **'已有账号？去登录'**
  String get hasAccountGoLogin;

  /// No description provided for @rememberPasswordGoLogin.
  ///
  /// In zh, this message translates to:
  /// **'想起密码？去登录'**
  String get rememberPasswordGoLogin;

  /// No description provided for @tokenParseError.
  ///
  /// In zh, this message translates to:
  /// **'登录凭证解析失败，请重试'**
  String get tokenParseError;

  /// No description provided for @confirm.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @selectCountry.
  ///
  /// In zh, this message translates to:
  /// **'选择国家/地区'**
  String get selectCountry;

  /// No description provided for @agreePrefix.
  ///
  /// In zh, this message translates to:
  /// **'我已阅读并同意'**
  String get agreePrefix;

  /// No description provided for @userAgreement.
  ///
  /// In zh, this message translates to:
  /// **'《用户协议》'**
  String get userAgreement;

  /// No description provided for @andText.
  ///
  /// In zh, this message translates to:
  /// **'和'**
  String get andText;

  /// No description provided for @privacyPolicy.
  ///
  /// In zh, this message translates to:
  /// **'《隐私政策》'**
  String get privacyPolicy;

  /// No description provided for @timesUnit.
  ///
  /// In zh, this message translates to:
  /// **'次'**
  String get timesUnit;

  /// No description provided for @secondsUnit.
  ///
  /// In zh, this message translates to:
  /// **'秒'**
  String get secondsUnit;

  /// No description provided for @minutesUnit.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get minutesUnit;

  /// No description provided for @tabDevice.
  ///
  /// In zh, this message translates to:
  /// **'设备'**
  String get tabDevice;

  /// No description provided for @tabUsage.
  ///
  /// In zh, this message translates to:
  /// **'概况'**
  String get tabUsage;

  /// No description provided for @tabUser.
  ///
  /// In zh, this message translates to:
  /// **'用户'**
  String get tabUser;

  /// No description provided for @actionIdle.
  ///
  /// In zh, this message translates to:
  /// **'空闲中'**
  String get actionIdle;

  /// No description provided for @actionAddLitter.
  ///
  /// In zh, this message translates to:
  /// **'加砂'**
  String get actionAddLitter;

  /// No description provided for @actionEmptyLitter.
  ///
  /// In zh, this message translates to:
  /// **'清砂'**
  String get actionEmptyLitter;

  /// No description provided for @actionResetting.
  ///
  /// In zh, this message translates to:
  /// **'复位中'**
  String get actionResetting;

  /// No description provided for @networkError.
  ///
  /// In zh, this message translates to:
  /// **'网络连接失败，请检查网络设置'**
  String get networkError;

  /// No description provided for @petDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除宠物'**
  String get petDeleted;

  /// No description provided for @savingPleaseWait.
  ///
  /// In zh, this message translates to:
  /// **'正在保存，请稍候'**
  String get savingPleaseWait;

  /// No description provided for @webViewDefaultTitle.
  ///
  /// In zh, this message translates to:
  /// **'网页链接'**
  String get webViewDefaultTitle;

  /// No description provided for @wifiConfigTitle.
  ///
  /// In zh, this message translates to:
  /// **'配置设备网络'**
  String get wifiConfigTitle;

  /// No description provided for @selectWifiTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择设备的 Wi-Fi'**
  String get selectWifiTitle;

  /// No description provided for @wifiConfigDesc.
  ///
  /// In zh, this message translates to:
  /// **'请选择 Wi-Fi 网络并输入密码。'**
  String get wifiConfigDesc;

  /// No description provided for @wifiPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入 Wi-Fi 密码'**
  String get wifiPasswordHint;

  /// No description provided for @searchingLabel.
  ///
  /// In zh, this message translates to:
  /// **'搜索设备'**
  String get searchingLabel;

  /// No description provided for @startConfig.
  ///
  /// In zh, this message translates to:
  /// **'开始配网'**
  String get startConfig;

  /// No description provided for @configProgress.
  ///
  /// In zh, this message translates to:
  /// **'正在配网中...'**
  String get configProgress;

  /// No description provided for @configStep1.
  ///
  /// In zh, this message translates to:
  /// **'正在向设备下发网络信息'**
  String get configStep1;

  /// No description provided for @configStep2.
  ///
  /// In zh, this message translates to:
  /// **'设备正在连接路由器'**
  String get configStep2;

  /// No description provided for @configStep3.
  ///
  /// In zh, this message translates to:
  /// **'正在向云端注册设备'**
  String get configStep3;

  /// No description provided for @configSuccess.
  ///
  /// In zh, this message translates to:
  /// **'设备添加成功！'**
  String get configSuccess;

  /// No description provided for @autoSearching.
  ///
  /// In zh, this message translates to:
  /// **'正在自动搜索可用设备...'**
  String get autoSearching;

  /// No description provided for @noDeviceFoundDesc.
  ///
  /// In zh, this message translates to:
  /// **'当前未连接设备，请点击下方进行连接。'**
  String get noDeviceFoundDesc;

  /// No description provided for @searchingAvailable.
  ///
  /// In zh, this message translates to:
  /// **'正在搜索可用设备'**
  String get searchingAvailable;

  /// No description provided for @myDevices.
  ///
  /// In zh, this message translates to:
  /// **'我的设备'**
  String get myDevices;

  /// No description provided for @addDevice.
  ///
  /// In zh, this message translates to:
  /// **'添加设备'**
  String get addDevice;

  /// No description provided for @online.
  ///
  /// In zh, this message translates to:
  /// **'在线'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In zh, this message translates to:
  /// **'离线'**
  String get offline;

  /// No description provided for @rename.
  ///
  /// In zh, this message translates to:
  /// **'重命名'**
  String get rename;

  /// No description provided for @delete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get delete;

  /// No description provided for @renameDevice.
  ///
  /// In zh, this message translates to:
  /// **'修改设备名称'**
  String get renameDevice;

  /// No description provided for @deleteDevice.
  ///
  /// In zh, this message translates to:
  /// **'删除设备'**
  String get deleteDevice;

  /// No description provided for @deleteDeviceConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除设备 \"{name}\" 吗？解绑后设备将无法在 App 中操控。'**
  String deleteDeviceConfirm(Object name);

  /// No description provided for @deleteSuccess.
  ///
  /// In zh, this message translates to:
  /// **'设备已成功解绑与删除'**
  String get deleteSuccess;

  /// No description provided for @deleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除失败，请稍后重试'**
  String get deleteFailed;

  /// No description provided for @deleting.
  ///
  /// In zh, this message translates to:
  /// **'正在删除...'**
  String get deleting;

  /// No description provided for @enterNewDeviceName.
  ///
  /// In zh, this message translates to:
  /// **'请输入新的设备名称'**
  String get enterNewDeviceName;

  /// No description provided for @nameUpdated.
  ///
  /// In zh, this message translates to:
  /// **'设备名称修改成功'**
  String get nameUpdated;

  /// No description provided for @todayToilet.
  ///
  /// In zh, this message translates to:
  /// **'今日如厕'**
  String get todayToilet;

  /// No description provided for @averageDuration.
  ///
  /// In zh, this message translates to:
  /// **'上次时长'**
  String get averageDuration;

  /// No description provided for @autoMode.
  ///
  /// In zh, this message translates to:
  /// **'自动\n模式'**
  String get autoMode;

  /// No description provided for @dndMode.
  ///
  /// In zh, this message translates to:
  /// **'勿扰\n模式'**
  String get dndMode;

  /// No description provided for @timerMode.
  ///
  /// In zh, this message translates to:
  /// **'定时\n模式'**
  String get timerMode;

  /// No description provided for @manualMode.
  ///
  /// In zh, this message translates to:
  /// **'手动\n模式'**
  String get manualMode;

  /// No description provided for @actionClean.
  ///
  /// In zh, this message translates to:
  /// **'清理'**
  String get actionClean;

  /// No description provided for @actionSmooth.
  ///
  /// In zh, this message translates to:
  /// **'抚平'**
  String get actionSmooth;

  /// No description provided for @actionDeodorize.
  ///
  /// In zh, this message translates to:
  /// **'除臭'**
  String get actionDeodorize;

  /// No description provided for @actionChildLock.
  ///
  /// In zh, this message translates to:
  /// **'童锁'**
  String get actionChildLock;

  /// No description provided for @todayLogs.
  ///
  /// In zh, this message translates to:
  /// **'今日运行动态'**
  String get todayLogs;

  /// No description provided for @noLogs.
  ///
  /// In zh, this message translates to:
  /// **'暂无相关动态'**
  String get noLogs;

  /// No description provided for @deviceSetting.
  ///
  /// In zh, this message translates to:
  /// **'设备设置'**
  String get deviceSetting;

  /// No description provided for @firmwareVersion.
  ///
  /// In zh, this message translates to:
  /// **'固件版本'**
  String get firmwareVersion;

  /// No description provided for @serialNumber.
  ///
  /// In zh, this message translates to:
  /// **'设备序列号'**
  String get serialNumber;

  /// No description provided for @timezoneSetting.
  ///
  /// In zh, this message translates to:
  /// **'时区设置'**
  String get timezoneSetting;

  /// No description provided for @modeAndParams.
  ///
  /// In zh, this message translates to:
  /// **'模式与参数配置'**
  String get modeAndParams;

  /// No description provided for @autoModeDelay.
  ///
  /// In zh, this message translates to:
  /// **'自动模式延时'**
  String get autoModeDelay;

  /// No description provided for @dndTimeRange.
  ///
  /// In zh, this message translates to:
  /// **'勿扰时间段'**
  String get dndTimeRange;

  /// No description provided for @timerSchedule.
  ///
  /// In zh, this message translates to:
  /// **'定时模式计划'**
  String get timerSchedule;

  /// No description provided for @moreTools.
  ///
  /// In zh, this message translates to:
  /// **'更多工具与辅助'**
  String get moreTools;

  /// No description provided for @firmwareUpgrade.
  ///
  /// In zh, this message translates to:
  /// **'固件升级'**
  String get firmwareUpgrade;

  /// No description provided for @firmwareUpgrading.
  ///
  /// In zh, this message translates to:
  /// **'固件升级中...'**
  String get firmwareUpgrading;

  /// No description provided for @upgrading.
  ///
  /// In zh, this message translates to:
  /// **'升级中'**
  String get upgrading;

  /// No description provided for @wifiInfo.
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 信息'**
  String get wifiInfo;

  /// No description provided for @weighingCalibration.
  ///
  /// In zh, this message translates to:
  /// **'称重校准'**
  String get weighingCalibration;

  /// No description provided for @helpAndSupport.
  ///
  /// In zh, this message translates to:
  /// **'使用帮助与支持'**
  String get helpAndSupport;

  /// No description provided for @newFirmwareFound.
  ///
  /// In zh, this message translates to:
  /// **'检测到新版本 ({version})，是否立即升级？升级过程约需要 1~2 分钟。'**
  String newFirmwareFound(Object version);

  /// No description provided for @confirmUpgrade.
  ///
  /// In zh, this message translates to:
  /// **'确认升级'**
  String get confirmUpgrade;

  /// No description provided for @upgradeDispatched.
  ///
  /// In zh, this message translates to:
  /// **'升级指令已下发，正在检测升级状态...'**
  String get upgradeDispatched;

  /// No description provided for @upgradeSuccess.
  ///
  /// In zh, this message translates to:
  /// **'固件升级完成！'**
  String get upgradeSuccess;

  /// No description provided for @upgradeTimeout.
  ///
  /// In zh, this message translates to:
  /// **'OTA 升级超时，请检查设备状态'**
  String get upgradeTimeout;

  /// No description provided for @deviceOfflineError.
  ///
  /// In zh, this message translates to:
  /// **'设备离线无法操作'**
  String get deviceOfflineError;

  /// No description provided for @deviceOperatingError.
  ///
  /// In zh, this message translates to:
  /// **'设备正在运行中，请稍后操作'**
  String get deviceOperatingError;

  /// No description provided for @operationSuccess.
  ///
  /// In zh, this message translates to:
  /// **'操作成功'**
  String get operationSuccess;

  /// No description provided for @operationFailed.
  ///
  /// In zh, this message translates to:
  /// **'操作失败'**
  String get operationFailed;

  /// No description provided for @useGuide.
  ///
  /// In zh, this message translates to:
  /// **'使用指南'**
  String get useGuide;

  /// No description provided for @guideStep1.
  ///
  /// In zh, this message translates to:
  /// **'1. 确保设备已开启并连接网络'**
  String get guideStep1;

  /// No description provided for @guideStep2.
  ///
  /// In zh, this message translates to:
  /// **'2. 点击右上角 + 按钮添加新设备'**
  String get guideStep2;

  /// No description provided for @guideStep3.
  ///
  /// In zh, this message translates to:
  /// **'3. 向左滑动设备卡片可重命名或删除'**
  String get guideStep3;

  /// No description provided for @guideStep4.
  ///
  /// In zh, this message translates to:
  /// **'4. 下拉列表可手动刷新设备状态'**
  String get guideStep4;

  /// No description provided for @iUnderstand.
  ///
  /// In zh, this message translates to:
  /// **'我知道了'**
  String get iUnderstand;

  /// No description provided for @catToiletLog.
  ///
  /// In zh, this message translates to:
  /// **'猫咪本次如厕: {seconds}秒'**
  String catToiletLog(Object seconds);

  /// No description provided for @scaleCalibrationTitle.
  ///
  /// In zh, this message translates to:
  /// **'称重校准'**
  String get scaleCalibrationTitle;

  /// No description provided for @scaleStep1Title.
  ///
  /// In zh, this message translates to:
  /// **'称重校准准备'**
  String get scaleStep1Title;

  /// No description provided for @scaleStep1Desc.
  ///
  /// In zh, this message translates to:
  /// **'· 确保猫砂盆四周无任何遮挡与碰撞物\n· 确保猫砂盆平稳放置在坚硬平整的地面上'**
  String get scaleStep1Desc;

  /// No description provided for @scaleStep2Title.
  ///
  /// In zh, this message translates to:
  /// **'选择校准参考物'**
  String get scaleStep2Title;

  /// No description provided for @scaleStep2Desc.
  ///
  /// In zh, this message translates to:
  /// **'· 请确保参考物体重量在 1000g - 5000g 之间'**
  String get scaleStep2Desc;

  /// No description provided for @enterWeightInGrams.
  ///
  /// In zh, this message translates to:
  /// **'请输入参考物重量 (单位: 克)'**
  String get enterWeightInGrams;

  /// No description provided for @selectObjectFromList.
  ///
  /// In zh, this message translates to:
  /// **'请将参考物平稳放入盆内中央'**
  String get selectObjectFromList;

  /// No description provided for @scaleStep3Title.
  ///
  /// In zh, this message translates to:
  /// **'放入参考物'**
  String get scaleStep3Title;

  /// No description provided for @scaleStep3Desc.
  ///
  /// In zh, this message translates to:
  /// **'请将已知重量的参考物放入设备桶仓中央'**
  String get scaleStep3Desc;

  /// No description provided for @scaleStep4Title.
  ///
  /// In zh, this message translates to:
  /// **'校准完成'**
  String get scaleStep4Title;

  /// No description provided for @scaleStep4Desc.
  ///
  /// In zh, this message translates to:
  /// **'设备已成功完成称重传感器标定'**
  String get scaleStep4Desc;

  /// No description provided for @nextStep.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get nextStep;

  /// No description provided for @done.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get done;

  /// No description provided for @invalidWeightError.
  ///
  /// In zh, this message translates to:
  /// **'请输入合法的重量数值 (大于 0g)'**
  String get invalidWeightError;

  /// No description provided for @timeZoneTitle.
  ///
  /// In zh, this message translates to:
  /// **'设备时区'**
  String get timeZoneTitle;

  /// No description provided for @searchTimezoneHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索时区 (例如: Asia/Shanghai)...'**
  String get searchTimezoneHint;

  /// No description provided for @useSystemTimezone.
  ///
  /// In zh, this message translates to:
  /// **'使用手机当前系统时区 ({timezone})'**
  String useSystemTimezone(Object timezone);

  /// No description provided for @noTimerRecord.
  ///
  /// In zh, this message translates to:
  /// **'暂无定时任务记录'**
  String get noTimerRecord;

  /// No description provided for @addTimer.
  ///
  /// In zh, this message translates to:
  /// **'添加定时'**
  String get addTimer;

  /// No description provided for @selectExecutionTime.
  ///
  /// In zh, this message translates to:
  /// **'选择执行时间'**
  String get selectExecutionTime;

  /// No description provided for @saveTimersSuccess.
  ///
  /// In zh, this message translates to:
  /// **'定时任务已成功保存并同步至设备'**
  String get saveTimersSuccess;

  /// No description provided for @saveTimersFailed.
  ///
  /// In zh, this message translates to:
  /// **'定时任务保存失败，请检查设备状态'**
  String get saveTimersFailed;

  /// No description provided for @wifiInfoTitle.
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 信息'**
  String get wifiInfoTitle;

  /// No description provided for @networkGood.
  ///
  /// In zh, this message translates to:
  /// **'设备当前 Wi-Fi 网络连接良好'**
  String get networkGood;

  /// No description provided for @networkUnstable.
  ///
  /// In zh, this message translates to:
  /// **'设备当前 Wi-Fi 信号较弱或网络不稳定'**
  String get networkUnstable;

  /// No description provided for @wlanName.
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 名称 (SSID)'**
  String get wlanName;

  /// No description provided for @wlanStrength.
  ///
  /// In zh, this message translates to:
  /// **'信号强度 (RSSI)'**
  String get wlanStrength;

  /// No description provided for @ipAddress.
  ///
  /// In zh, this message translates to:
  /// **'IP 地址'**
  String get ipAddress;

  /// No description provided for @macAddress.
  ///
  /// In zh, this message translates to:
  /// **'MAC 地址'**
  String get macAddress;

  /// No description provided for @resetWifi.
  ///
  /// In zh, this message translates to:
  /// **'重置 Wi-Fi'**
  String get resetWifi;

  /// No description provided for @resetWifiSuccess.
  ///
  /// In zh, this message translates to:
  /// **'重置 Wi-Fi 指令已发送，设备即将重启配网模式'**
  String get resetWifiSuccess;

  /// No description provided for @latestVersion.
  ///
  /// In zh, this message translates to:
  /// **'最新'**
  String get latestVersion;

  /// No description provided for @timezoneSetSuccess.
  ///
  /// In zh, this message translates to:
  /// **'时区设置成功'**
  String get timezoneSetSuccess;

  /// No description provided for @renameRecording.
  ///
  /// In zh, this message translates to:
  /// **'修改录音名称'**
  String get renameRecording;

  /// No description provided for @enterNewRecordingName.
  ///
  /// In zh, this message translates to:
  /// **'请输入新名称'**
  String get enterNewRecordingName;

  /// No description provided for @recordingRenamed.
  ///
  /// In zh, this message translates to:
  /// **'名称已更新'**
  String get recordingRenamed;

  /// No description provided for @deviceUnsupportedTitle.
  ///
  /// In zh, this message translates to:
  /// **'暂不支持该设备'**
  String get deviceUnsupportedTitle;

  /// No description provided for @deviceUnsupportedDesc.
  ///
  /// In zh, this message translates to:
  /// **'当前版本暂不支持该型号设备，请升级 App 后重试'**
  String get deviceUnsupportedDesc;

  /// No description provided for @dataStatistics.
  ///
  /// In zh, this message translates to:
  /// **'数据统计'**
  String get dataStatistics;

  /// No description provided for @toiletTimes.
  ///
  /// In zh, this message translates to:
  /// **'如厕次数'**
  String get toiletTimes;

  /// No description provided for @toiletDuration.
  ///
  /// In zh, this message translates to:
  /// **'如厕时长'**
  String get toiletDuration;

  /// No description provided for @timesTrend.
  ///
  /// In zh, this message translates to:
  /// **'如厕次数趋势'**
  String get timesTrend;

  /// No description provided for @durationTrend.
  ///
  /// In zh, this message translates to:
  /// **'如厕时长趋势'**
  String get durationTrend;

  /// No description provided for @mon.
  ///
  /// In zh, this message translates to:
  /// **'周一'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In zh, this message translates to:
  /// **'周二'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In zh, this message translates to:
  /// **'周三'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In zh, this message translates to:
  /// **'周四'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In zh, this message translates to:
  /// **'周五'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In zh, this message translates to:
  /// **'周六'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In zh, this message translates to:
  /// **'周日'**
  String get sun;

  /// No description provided for @user.
  ///
  /// In zh, this message translates to:
  /// **'用户'**
  String get user;

  /// No description provided for @personalInfo.
  ///
  /// In zh, this message translates to:
  /// **'个人信息'**
  String get personalInfo;

  /// No description provided for @avatar.
  ///
  /// In zh, this message translates to:
  /// **'头像'**
  String get avatar;

  /// No description provided for @chooseFromGallery.
  ///
  /// In zh, this message translates to:
  /// **'从相册选择'**
  String get chooseFromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In zh, this message translates to:
  /// **'拍照'**
  String get takePhoto;

  /// No description provided for @nickname.
  ///
  /// In zh, this message translates to:
  /// **'昵称'**
  String get nickname;

  /// No description provided for @editNickname.
  ///
  /// In zh, this message translates to:
  /// **'修改昵称'**
  String get editNickname;

  /// No description provided for @enterNewNickname.
  ///
  /// In zh, this message translates to:
  /// **'请输入新昵称'**
  String get enterNewNickname;

  /// No description provided for @nicknameUpdated.
  ///
  /// In zh, this message translates to:
  /// **'昵称已修改'**
  String get nicknameUpdated;

  /// No description provided for @accountLabel.
  ///
  /// In zh, this message translates to:
  /// **'账号'**
  String get accountLabel;

  /// No description provided for @emailLabel.
  ///
  /// In zh, this message translates to:
  /// **'邮箱'**
  String get emailLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In zh, this message translates to:
  /// **'手机号'**
  String get phoneLabel;

  /// No description provided for @notBound.
  ///
  /// In zh, this message translates to:
  /// **'未绑定'**
  String get notBound;

  /// No description provided for @deleteAccount.
  ///
  /// In zh, this message translates to:
  /// **'注销账号'**
  String get deleteAccount;

  /// No description provided for @logout.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get logout;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get language;

  /// No description provided for @followSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get followSystem;

  /// No description provided for @appVersion.
  ///
  /// In zh, this message translates to:
  /// **'软件版本'**
  String get appVersion;

  /// No description provided for @feedback.
  ///
  /// In zh, this message translates to:
  /// **'意见反馈'**
  String get feedback;

  /// No description provided for @aboutUs.
  ///
  /// In zh, this message translates to:
  /// **'关于我们'**
  String get aboutUs;

  /// 【通用】隐私合规弹窗标题
  ///
  /// In zh, this message translates to:
  /// **'服务协议与隐私政策'**
  String get privacySheetTitle;

  /// 【通用】隐私弹窗正文开头
  ///
  /// In zh, this message translates to:
  /// **'欢迎来到 FULLX PET！\n\n在使用我们的服务前，请仔细阅读并同意'**
  String get privacyWelcome;

  /// 【通用】隐私弹窗正文结尾
  ///
  /// In zh, this message translates to:
  /// **'。我们将严格保护您的个人信息安全。'**
  String get privacySuffix;

  /// 【通用】用户协议标题（webview）
  ///
  /// In zh, this message translates to:
  /// **'用户协议'**
  String get userAgreementTitle;

  /// 【通用】隐私政策标题（webview）
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get privacyPolicyTitle;

  /// 【通用】隐私弹窗-不同意
  ///
  /// In zh, this message translates to:
  /// **'不同意'**
  String get disagree;

  /// 【通用】隐私弹窗-同意并继续
  ///
  /// In zh, this message translates to:
  /// **'同意并继续'**
  String get agreeAndContinue;

  /// 【通用】网页加载失败
  ///
  /// In zh, this message translates to:
  /// **'页面加载失败，请检查网络'**
  String get webViewLoadFailed;

  /// 【通用】重新加载
  ///
  /// In zh, this message translates to:
  /// **'重新加载'**
  String get reload;

  /// 【通用】账号或密码不能为空
  ///
  /// In zh, this message translates to:
  /// **'账号或密码不能为空'**
  String get accountPasswordNotEmpty;

  /// 【通用】账号不能为空
  ///
  /// In zh, this message translates to:
  /// **'账号不能为空'**
  String get accountNotEmpty;

  /// 【通用】网络超时
  ///
  /// In zh, this message translates to:
  /// **'网络连接超时，请稍后重试'**
  String get networkTimeout;

  /// 【通用】登录过期
  ///
  /// In zh, this message translates to:
  /// **'登录已过期，请重新登录'**
  String get sessionExpired;

  /// 【通用】无权限
  ///
  /// In zh, this message translates to:
  /// **'暂无权限访问'**
  String get noPermission;

  /// 【通用】服务器错误（code 占位）
  ///
  /// In zh, this message translates to:
  /// **'服务器开小差了 ({code})'**
  String serverError(Object code);

  /// 【通用】网络未连接
  ///
  /// In zh, this message translates to:
  /// **'网络未连接，请检查网络设置'**
  String get networkUnavailable;

  /// 【通用】请求已取消
  ///
  /// In zh, this message translates to:
  /// **'请求已取消'**
  String get requestCancelled;

  /// 【通用】网络请求异常
  ///
  /// In zh, this message translates to:
  /// **'网络请求异常，请稍后重试'**
  String get networkRequestFailed;

  /// 【通用】数据解析异常
  ///
  /// In zh, this message translates to:
  /// **'数据解析异常'**
  String get dataParseError;

  /// 【通用】未知错误
  ///
  /// In zh, this message translates to:
  /// **'未知错误'**
  String get unknownError;

  /// 【通用】请求失败
  ///
  /// In zh, this message translates to:
  /// **'请求失败'**
  String get requestFailed;

  /// 【通用】问候语-早上
  ///
  /// In zh, this message translates to:
  /// **'早上好'**
  String get greetingMorning;

  /// 【通用】问候语-中午
  ///
  /// In zh, this message translates to:
  /// **'中午好'**
  String get greetingNoon;

  /// 【通用】问候语-下午
  ///
  /// In zh, this message translates to:
  /// **'下午好'**
  String get greetingAfternoon;

  /// 【通用】问候语-晚上
  ///
  /// In zh, this message translates to:
  /// **'晚上好'**
  String get greetingEvening;

  /// 【通用】健康统计标题
  ///
  /// In zh, this message translates to:
  /// **'健康统计'**
  String get healthStats;

  /// 【通用】无统计设备
  ///
  /// In zh, this message translates to:
  /// **'暂无可统计的智能设备'**
  String get noStatsDevice;

  /// 【通用】无统计设备副标题
  ///
  /// In zh, this message translates to:
  /// **'绑定猫砂盆或喂食器后，即可查看日/周/月/年使用趋势'**
  String get noStatsDeviceSubtitle;

  /// 【通用】去添加设备
  ///
  /// In zh, this message translates to:
  /// **'去添加设备'**
  String get goAddDevice;

  /// 【通用】最新体重
  ///
  /// In zh, this message translates to:
  /// **'最新体重'**
  String get latestWeight;

  /// 【通用】单位 kg
  ///
  /// In zh, this message translates to:
  /// **'kg'**
  String get kgUnit;

  /// 【通用】进食总量
  ///
  /// In zh, this message translates to:
  /// **'进食总量'**
  String get totalFeedAmount;

  /// 【通用】进食次数
  ///
  /// In zh, this message translates to:
  /// **'进食次数'**
  String get feedCount;

  /// 【通用】已归属宠物重量
  ///
  /// In zh, this message translates to:
  /// **'已归属宠物 {grams}g'**
  String attributedFeed(Object grams);

  /// 【通用】未归属重量
  ///
  /// In zh, this message translates to:
  /// **'未归属 {grams}g'**
  String unattributedFeed(Object grams);

  /// 【通用】今日分时段分布
  ///
  /// In zh, this message translates to:
  /// **'今日分时段分布'**
  String get todayHourlyDistribution;

  /// 【通用】周期趋势统计
  ///
  /// In zh, this message translates to:
  /// **'{period}趋势统计'**
  String periodTrend(Object period);

  /// 【通用】进食量
  ///
  /// In zh, this message translates to:
  /// **'进食量'**
  String get feedAmount;

  /// 【通用】次数
  ///
  /// In zh, this message translates to:
  /// **'次数'**
  String get countLabel;

  /// 【通用】仅今日分时段说明
  ///
  /// In zh, this message translates to:
  /// **'仅支持查看今日 24 小时分布，历史日期展示当日汇总'**
  String get hourlyOnlyToday;

  /// 【通用】对比持平
  ///
  /// In zh, this message translates to:
  /// **'持平'**
  String get flat;

  /// 【通用】无趋势数据
  ///
  /// In zh, this message translates to:
  /// **'当前周期暂无趋势数据'**
  String get noTrendData;

  /// 【通用】周期-日
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get periodDay;

  /// 【通用】周期-周
  ///
  /// In zh, this message translates to:
  /// **'周'**
  String get periodWeek;

  /// 【通用】周期-月
  ///
  /// In zh, this message translates to:
  /// **'月'**
  String get periodMonth;

  /// 【通用】周期-年
  ///
  /// In zh, this message translates to:
  /// **'年'**
  String get periodYear;

  /// 【通用】对比基准-较昨日
  ///
  /// In zh, this message translates to:
  /// **'较昨日'**
  String get baselinePrevDay;

  /// 【通用】对比基准-较上周日均
  ///
  /// In zh, this message translates to:
  /// **'较上周日均'**
  String get baselinePrevWeekAvg;

  /// 【通用】对比基准-较上周
  ///
  /// In zh, this message translates to:
  /// **'较上周'**
  String get baselinePrevWeek;

  /// 【通用】对比基准-较上月日均
  ///
  /// In zh, this message translates to:
  /// **'较上月日均'**
  String get baselinePrevMonthAvg;

  /// 【通用】对比基准-较上月
  ///
  /// In zh, this message translates to:
  /// **'较上月'**
  String get baselinePrevMonth;

  /// 【通用】对比基准-较去年
  ///
  /// In zh, this message translates to:
  /// **'较去年'**
  String get baselinePrevYear;

  /// 【通用】对比基准-较上期
  ///
  /// In zh, this message translates to:
  /// **'较上期'**
  String get baselinePrevPeriod;

  /// 【通用】年份格式
  ///
  /// In zh, this message translates to:
  /// **'{year} 年'**
  String yearFormat(Object year);

  /// 【通用】年月格式
  ///
  /// In zh, this message translates to:
  /// **'{year}年{month}月'**
  String yearMonthFormat(Object month, Object year);

  /// 【通用】月份格式
  ///
  /// In zh, this message translates to:
  /// **'{month}月'**
  String monthFormat(Object month);

  /// 【通用】选择日期
  ///
  /// In zh, this message translates to:
  /// **'选择日期'**
  String get selectDate;

  /// 【通用】选择自然周
  ///
  /// In zh, this message translates to:
  /// **'选择自然周'**
  String get selectWeek;

  /// 【通用】选择月份
  ///
  /// In zh, this message translates to:
  /// **'选择月份'**
  String get selectMonth;

  /// 【通用】选择年份
  ///
  /// In zh, this message translates to:
  /// **'选择年份'**
  String get selectYear;

  /// 【通用】今年
  ///
  /// In zh, this message translates to:
  /// **'今年'**
  String get thisYear;

  /// 【通用】本月
  ///
  /// In zh, this message translates to:
  /// **'本月'**
  String get thisMonth;

  /// 【通用】今天
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get today;

  /// 【通用】周日
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get weekdaySun;

  /// 【通用】周一
  ///
  /// In zh, this message translates to:
  /// **'一'**
  String get weekdayMon;

  /// 【通用】周二
  ///
  /// In zh, this message translates to:
  /// **'二'**
  String get weekdayTue;

  /// 【通用】周三
  ///
  /// In zh, this message translates to:
  /// **'三'**
  String get weekdayWed;

  /// 【通用】周四
  ///
  /// In zh, this message translates to:
  /// **'四'**
  String get weekdayThu;

  /// 【通用】周五
  ///
  /// In zh, this message translates to:
  /// **'五'**
  String get weekdayFri;

  /// 【通用】周六
  ///
  /// In zh, this message translates to:
  /// **'六'**
  String get weekdaySat;

  /// 【通用】切换设备
  ///
  /// In zh, this message translates to:
  /// **'切换设备'**
  String get switchDevice;

  /// 【通用】设备总数
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 台'**
  String totalDevices(Object count);

  /// 【通用】全部设备计数
  ///
  /// In zh, this message translates to:
  /// **'全部 ({count})'**
  String allDevicesCount(Object count);

  /// 【通用】猫砂盆筛选
  ///
  /// In zh, this message translates to:
  /// **'猫砂盆 ({count})'**
  String litterBoxFilter(Object count);

  /// 【通用】喂食器筛选
  ///
  /// In zh, this message translates to:
  /// **'喂食器 ({count})'**
  String feederFilter(Object count);

  /// 【通用】智能设备
  ///
  /// In zh, this message translates to:
  /// **'智能设备'**
  String get smartDevice;

  /// 【通用】智能喂食器
  ///
  /// In zh, this message translates to:
  /// **'智能喂食器'**
  String get smartFeeder;

  /// 【通用】智能猫砂盆
  ///
  /// In zh, this message translates to:
  /// **'智能猫砂盆'**
  String get smartLitterBox;

  /// 【通用】当前
  ///
  /// In zh, this message translates to:
  /// **'当前'**
  String get current;

  /// 【通用】家庭信息无效
  ///
  /// In zh, this message translates to:
  /// **'未找到有效的家庭信息'**
  String get homeInfoFailed;

  /// 【通用】图片上传失败
  ///
  /// In zh, this message translates to:
  /// **'图片上传失败，请稍后重试'**
  String get imageUploadFailed;

  /// 【用户】反馈详情获取失败
  ///
  /// In zh, this message translates to:
  /// **'未获取到反馈详情'**
  String get feedbackDetailFailed;

  /// 【通用】服务端格式异常
  ///
  /// In zh, this message translates to:
  /// **'服务端返回格式异常，请稍后重试'**
  String get serverFormatError;

  /// 【设备】音频上传失败
  ///
  /// In zh, this message translates to:
  /// **'音频上传失败，未返回有效的素材编号'**
  String get audioUploadFailed;

  /// 【设备】分类-全部
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get categoryAll;

  /// 【设备】子型号-全部
  ///
  /// In zh, this message translates to:
  /// **'全部型号'**
  String get subProductAll;

  /// 【设备】今日进食次数
  ///
  /// In zh, this message translates to:
  /// **'今日进食 {times} 次'**
  String todayFeedTimes(Object times);

  /// 【设备】喂食器-猫脸识别
  ///
  /// In zh, this message translates to:
  /// **'猫脸识别'**
  String get feederModeFaceAi;

  /// 【设备】喂食器-红外模式
  ///
  /// In zh, this message translates to:
  /// **'红外模式'**
  String get feederModeInfrared;

  /// 【设备】喂食器-定时+敞开
  ///
  /// In zh, this message translates to:
  /// **'定时+敞开'**
  String get feederModeTimerOpen;

  /// 【设备】喂食器-敞开模式
  ///
  /// In zh, this message translates to:
  /// **'敞开模式'**
  String get feederModeOpen;

  /// 【设备】今日次数
  ///
  /// In zh, this message translates to:
  /// **'今日 {times} 次'**
  String todayTimesCount(Object times);

  /// 【设备】余砂
  ///
  /// In zh, this message translates to:
  /// **'余砂 {weight}'**
  String remainingLitter(Object weight);

  /// 【设备】便仓重量
  ///
  /// In zh, this message translates to:
  /// **'便仓 {grams}g'**
  String wasteBinGrams(Object grams);

  /// 【设备】定时模式标签
  ///
  /// In zh, this message translates to:
  /// **'定时模式'**
  String get modeTimerLabel;

  /// 【设备】手动模式标签
  ///
  /// In zh, this message translates to:
  /// **'手动模式'**
  String get modeManualLabel;

  /// 【设备】自动模式标签
  ///
  /// In zh, this message translates to:
  /// **'自动模式'**
  String get modeAutoLabel;

  /// 【设备】快速筛选标题
  ///
  /// In zh, this message translates to:
  /// **'快速筛选设备分类'**
  String get quickFilterTitle;

  /// 【设备】快速筛选副标题
  ///
  /// In zh, this message translates to:
  /// **'选择下方类目直达对应设备'**
  String get quickFilterSubtitle;

  /// 【设备】设备计数单位
  ///
  /// In zh, this message translates to:
  /// **'{count}台'**
  String deviceUnit(Object count);

  /// 【设备】设备列表空态
  ///
  /// In zh, this message translates to:
  /// **'暂未绑定智能设备，点击右上角 \"+\" 添加'**
  String get noDeviceBoundEmpty;

  /// 【设备】复制成功
  ///
  /// In zh, this message translates to:
  /// **'复制成功'**
  String get copySuccess;

  /// 【设备】基础与网络配置
  ///
  /// In zh, this message translates to:
  /// **'基础与网络配置'**
  String get basicNetworkConfig;

  /// 【设备】MCU 固件
  ///
  /// In zh, this message translates to:
  /// **'MCU 固件'**
  String get mcuFirmware;

  /// 【设备】模组固件
  ///
  /// In zh, this message translates to:
  /// **'模组固件'**
  String get moduleFirmware;

  /// 【设备】设备固件
  ///
  /// In zh, this message translates to:
  /// **'设备固件'**
  String get deviceFirmware;

  /// 【设备】发现新版本
  ///
  /// In zh, this message translates to:
  /// **'发现新版本 {version}'**
  String newVersionFound(Object version);

  /// 【设备】OTA 说明兜底
  ///
  /// In zh, this message translates to:
  /// **'修复已知问题并优化设备运行稳定性。'**
  String get otaReleaseNoteFallback;

  /// 【设备】更新内容标签
  ///
  /// In zh, this message translates to:
  /// **'更新内容：'**
  String get updateContentLabel;

  /// 【设备】蓝牙断开
  ///
  /// In zh, this message translates to:
  /// **'蓝牙断开，请返回列表重新配对'**
  String get bleDisconnected;

  /// 【设备】蓝牙已关闭
  ///
  /// In zh, this message translates to:
  /// **'手机蓝牙已关闭，请开启蓝牙后重试'**
  String get bleTurnedOff;

  /// 【设备】重连失败
  ///
  /// In zh, this message translates to:
  /// **'重连失败，请确认设备已开机并靠近手机'**
  String get reconnectFailed;

  /// 【设备】蓝牙权限被拒
  ///
  /// In zh, this message translates to:
  /// **'未获取蓝牙权限'**
  String get bluetoothPermissionDenied;

  /// 【设备】请开启蓝牙
  ///
  /// In zh, this message translates to:
  /// **'请确保已开启蓝牙'**
  String get enableBluetooth;

  /// 【设备】扫描失败
  ///
  /// In zh, this message translates to:
  /// **'扫描失败'**
  String get scanFailed;

  /// 【设备】Wi-Fi 或密码为空
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 或密码不能为空'**
  String get wifiOrPasswordEmpty;

  /// 【设备】云端配置失败
  ///
  /// In zh, this message translates to:
  /// **'获取云端配置失败'**
  String get cloudConfigFailed;

  /// 【设备】绑定超时
  ///
  /// In zh, this message translates to:
  /// **'绑定设备超时或失败，请重试'**
  String get bindTimeout;

  /// 【设备】未匹配产品ID
  ///
  /// In zh, this message translates to:
  /// **'未匹配到有效的产品ID，无法绑定设备'**
  String get bindNoProductId;

  /// 【设备】绑定失败
  ///
  /// In zh, this message translates to:
  /// **'绑定设备失败，请重试'**
  String get bindFailed;

  /// 【设备】Wi-Fi 密码错误
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 密码错误或信号极弱'**
  String get wifiPasswordError;

  /// 【设备】网络中断
  ///
  /// In zh, this message translates to:
  /// **'网络连接中断'**
  String get networkInterrupted;

  /// 【设备】配网异常或超时
  ///
  /// In zh, this message translates to:
  /// **'配网异常或超时'**
  String get provisionErrorOrTimeout;

  /// 【设备】帮助步骤1
  ///
  /// In zh, this message translates to:
  /// **'确认设备已接通电源并处于开机状态'**
  String get deviceHelpStep1;

  /// 【设备】帮助步骤2
  ///
  /// In zh, this message translates to:
  /// **'按设备说明书操作，确认设备已进入配网模式'**
  String get deviceHelpStep2;

  /// 【设备】帮助步骤3
  ///
  /// In zh, this message translates to:
  /// **'确认手机蓝牙已开启，并将手机靠近设备 1 米内'**
  String get deviceHelpStep3;

  /// 【设备】找不到设备
  ///
  /// In zh, this message translates to:
  /// **'找不到设备？'**
  String get cantFindDevice;

  /// 【设备】重新扫描
  ///
  /// In zh, this message translates to:
  /// **'重新扫描'**
  String get rescan;

  /// 【设备】发现附近设备
  ///
  /// In zh, this message translates to:
  /// **'已发现 {count} 台附近设备，点击添加'**
  String discoveredNearbyDevices(Object count);

  /// 【设备】发现设备重新扫描
  ///
  /// In zh, this message translates to:
  /// **'已发现 {count} 台设备，点击上方重新扫描'**
  String discoveredDevicesRescan(Object count);

  /// 【设备】扫描停止
  ///
  /// In zh, this message translates to:
  /// **'扫描已停止，点击上方重新扫描'**
  String get scanStoppedRescan;

  /// 【设备】开启蓝牙与权限
  ///
  /// In zh, this message translates to:
  /// **'请开启手机蓝牙并授予蓝牙权限后重试'**
  String get enableBluetoothPermission;

  /// 【设备】设备通电靠近
  ///
  /// In zh, this message translates to:
  /// **'请将设备通电并靠近手机'**
  String get powerOnDeviceNearby;

  /// 【设备】无附近设备
  ///
  /// In zh, this message translates to:
  /// **'暂未发现附近设备'**
  String get noNearbyDevice;

  /// 【设备】重新检测
  ///
  /// In zh, this message translates to:
  /// **'重新检测'**
  String get redetect;

  /// 【设备】搜索与配网设置
  ///
  /// In zh, this message translates to:
  /// **'搜索与配网设置'**
  String get searchProvisionSettings;

  /// 【设备】过滤未知设备
  ///
  /// In zh, this message translates to:
  /// **'过滤未知设备'**
  String get filterUnknownDevices;

  /// 【设备】过滤未知设备说明
  ///
  /// In zh, this message translates to:
  /// **'隐藏没有名称的蓝牙设备'**
  String get filterUnknownSubtitle;

  /// 【设备】自动获取 Wi-Fi
  ///
  /// In zh, this message translates to:
  /// **'自动获取周围 Wi-Fi'**
  String get autoFetchWifi;

  /// 【设备】自动获取 Wi-Fi 说明
  ///
  /// In zh, this message translates to:
  /// **'关闭后不向设备下发扫描指令，配网时将自动读取手机当前连接的 Wi-Fi'**
  String get autoFetchWifiSubtitle;

  /// 【设备】精确过滤
  ///
  /// In zh, this message translates to:
  /// **'精确过滤'**
  String get preciseFilter;

  /// 【设备】过滤提示
  ///
  /// In zh, this message translates to:
  /// **'多个名称用逗号隔开，如: FULLXPET, junvine'**
  String get filterHint;

  /// 【设备】保存并重新搜索
  ///
  /// In zh, this message translates to:
  /// **'保存并重新搜索'**
  String get saveAndRescan;

  /// 【设备】中断配网标题
  ///
  /// In zh, this message translates to:
  /// **'中断配网？'**
  String get abortProvisionTitle;

  /// 【设备】中断配网内容
  ///
  /// In zh, this message translates to:
  /// **'正在为设备配置网络，现在退出将中断本次配网流程。'**
  String get abortProvisionContent;

  /// 【设备】继续配网
  ///
  /// In zh, this message translates to:
  /// **'继续配网'**
  String get continueProvision;

  /// 【设备】确定退出
  ///
  /// In zh, this message translates to:
  /// **'确定退出'**
  String get confirmExit;

  /// 【设备】返回重新选择
  ///
  /// In zh, this message translates to:
  /// **'返回重新选择'**
  String get backToReselect;

  /// 【设备】正在重连
  ///
  /// In zh, this message translates to:
  /// **'正在重连设备...'**
  String get reconnectingDevice;

  /// 【设备】正在连接
  ///
  /// In zh, this message translates to:
  /// **'正在连接设备...'**
  String get connectingDevice;

  /// 【设备】点击重连
  ///
  /// In zh, this message translates to:
  /// **'点击重连设备'**
  String get tapToReconnect;

  /// 【设备】重新配置
  ///
  /// In zh, this message translates to:
  /// **'重新配置'**
  String get reconfigure;

  /// 【设备】选择并输入 Wi-Fi 密码
  ///
  /// In zh, this message translates to:
  /// **'选择并输入家庭 Wi-Fi 密码'**
  String get selectEnterWifiPassword;

  /// 【设备】切换 Wi-Fi
  ///
  /// In zh, this message translates to:
  /// **'切换'**
  String get switchWifi;

  /// 【设备】自动填充密码
  ///
  /// In zh, this message translates to:
  /// **'已自动填充上次保存的密码'**
  String get autoFilledPassword;

  /// 【设备】记住 Wi-Fi 密码
  ///
  /// In zh, this message translates to:
  /// **'记住此 Wi-Fi 密码'**
  String get rememberWifiPassword;

  /// 【设备】请输入 Wi-Fi 名称和密码
  ///
  /// In zh, this message translates to:
  /// **'请输入 Wi-Fi 名称和密码'**
  String get enterWifiNamePassword;

  /// 【设备】保持手机靠近设备
  ///
  /// In zh, this message translates to:
  /// **'请保持手机靠近设备'**
  String get keepPhoneNearDevice;

  /// 【设备】添加成功
  ///
  /// In zh, this message translates to:
  /// **'添加成功'**
  String get addSuccess;

  /// 【设备】进入设备
  ///
  /// In zh, this message translates to:
  /// **'进入设备'**
  String get enterDevice;

  /// 【设备】配网日志标题
  ///
  /// In zh, this message translates to:
  /// **'配网原始日志（{count}）'**
  String provisionLogTitle(Object count);

  /// 【设备】日志已复制
  ///
  /// In zh, this message translates to:
  /// **'已复制全部原始日志'**
  String get logCopied;

  /// 【通用】复制
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get copy;

  /// 【通用】清空
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get clear;

  /// 【设备】暂无日志
  ///
  /// In zh, this message translates to:
  /// **'暂无日志'**
  String get emptyLogs;

  /// 【设备】选择附近 Wi-Fi
  ///
  /// In zh, this message translates to:
  /// **'选择附近 Wi-Fi'**
  String get selectNearbyWifi;

  /// 【设备】已暂停
  ///
  /// In zh, this message translates to:
  /// **'已暂停'**
  String get paused;

  /// 【设备】运行中
  ///
  /// In zh, this message translates to:
  /// **'运行中'**
  String get running;

  /// 【设备】勿扰时段
  ///
  /// In zh, this message translates to:
  /// **'勿扰时段: {range}'**
  String dndPeriod(Object range);

  /// 【设备】自动延迟
  ///
  /// In zh, this message translates to:
  /// **'自动延迟: {minutes}分钟'**
  String autoDelayMinutesText(Object minutes);

  /// 【设备】定时清理组数
  ///
  /// In zh, this message translates to:
  /// **'定时清理: 已设{count}组'**
  String timerCleanGroups(Object count);

  /// 【设备】仅手动清理
  ///
  /// In zh, this message translates to:
  /// **'仅手动触发清理'**
  String get manualOnlyClean;

  /// 【设备】猫咪进入日志
  ///
  /// In zh, this message translates to:
  /// **'猫咪进入'**
  String get catEntryLog;

  /// 【设备】卡扣已扣紧
  ///
  /// In zh, this message translates to:
  /// **'卡扣已扣紧'**
  String get buckleFastened;

  /// 【设备】卡扣未扣紧
  ///
  /// In zh, this message translates to:
  /// **'卡扣未扣紧'**
  String get buckleLoose;

  /// 【通用】加载更多
  ///
  /// In zh, this message translates to:
  /// **'加载更多'**
  String get loadMore;

  /// 【设备】今日动态全部显示
  ///
  /// In zh, this message translates to:
  /// **'已显示今日全部动态'**
  String get allLogsShown;

  /// 【通用】上午
  ///
  /// In zh, this message translates to:
  /// **'上午'**
  String get am;

  /// 【通用】下午
  ///
  /// In zh, this message translates to:
  /// **'下午'**
  String get pm;

  /// 【设备】净味中
  ///
  /// In zh, this message translates to:
  /// **'净味中'**
  String get deodorizing;

  /// 【设备】卡扣状态
  ///
  /// In zh, this message translates to:
  /// **'卡扣状态'**
  String get buckleStatus;

  /// 【设备】工作模式
  ///
  /// In zh, this message translates to:
  /// **'工作模式'**
  String get workMode;

  /// 【设备】净味开
  ///
  /// In zh, this message translates to:
  /// **'净味开'**
  String get deodorizeOn;

  /// 【设备】已锁定
  ///
  /// In zh, this message translates to:
  /// **'已锁定'**
  String get locked;

  /// 【设备】等离子除臭模式
  ///
  /// In zh, this message translates to:
  /// **'等离子除臭模式'**
  String get plasmaDeodorizeMode;

  /// 【设备】常开模式
  ///
  /// In zh, this message translates to:
  /// **'常开模式'**
  String get alwaysOnMode;

  /// 【设备】循环模式
  ///
  /// In zh, this message translates to:
  /// **'循环模式'**
  String get cycleMode;

  /// 【设备】已设定时组数
  ///
  /// In zh, this message translates to:
  /// **'已设 {count} 组'**
  String timerGroupsSet(Object count);

  /// 【设备】猫砂偏少
  ///
  /// In zh, this message translates to:
  /// **'偏少'**
  String get litterLow;

  /// 【设备】猫砂偏多
  ///
  /// In zh, this message translates to:
  /// **'偏多'**
  String get litterHigh;

  /// 【设备】猫砂适宜
  ///
  /// In zh, this message translates to:
  /// **'适宜'**
  String get litterNormal;

  /// 【设备】设备重量
  ///
  /// In zh, this message translates to:
  /// **'设备重量'**
  String get deviceWeight;

  /// 【设备】盆内余砂
  ///
  /// In zh, this message translates to:
  /// **'盆内余砂'**
  String get litterRemaining;

  /// 【设备】集便仓
  ///
  /// In zh, this message translates to:
  /// **'集便仓'**
  String get wasteBin;

  /// 【通用】单位 g
  ///
  /// In zh, this message translates to:
  /// **'g'**
  String get gramUnit;

  /// 【设备】等离子工作模式
  ///
  /// In zh, this message translates to:
  /// **'等离子工作模式'**
  String get plasmaWorkMode;

  /// 【设备】常开模式说明
  ///
  /// In zh, this message translates to:
  /// **'开启后持续工作，直到手动关闭'**
  String get alwaysOnSubtitle;

  /// 【设备】循环模式说明
  ///
  /// In zh, this message translates to:
  /// **'运行指定时间后自动休眠，循环往复'**
  String get cycleSubtitle;

  /// 【设备】精细调节
  ///
  /// In zh, this message translates to:
  /// **'精细调节 (精确到秒)'**
  String get fineTuneSeconds;

  /// 【设备】运行工作
  ///
  /// In zh, this message translates to:
  /// **'运行工作'**
  String get runTime;

  /// 【设备】停歇休眠
  ///
  /// In zh, this message translates to:
  /// **'停歇休眠'**
  String get restTime;

  /// 【设备】短周期告警
  ///
  /// In zh, this message translates to:
  /// **'单次启闭低于30秒可能会加速除臭模块损耗'**
  String get shortCycleWarning;

  /// 【通用】单位分
  ///
  /// In zh, this message translates to:
  /// **'分'**
  String get minuteUnit;

  /// 【设备】推拉杆
  ///
  /// In zh, this message translates to:
  /// **'推拉杆'**
  String get pushRod;

  /// 【设备】已推出
  ///
  /// In zh, this message translates to:
  /// **'已推出'**
  String get pushedOut;

  /// 【设备】已收回
  ///
  /// In zh, this message translates to:
  /// **'已收回'**
  String get retracted;

  /// 【设备】仅敞开模式可手动推拉
  ///
  /// In zh, this message translates to:
  /// **'仅敞开模式下支持手动推拉'**
  String get manualPushOnlyInOpenMode;

  /// 【设备】童锁保护
  ///
  /// In zh, this message translates to:
  /// **'童锁保护'**
  String get childLockProtection;

  /// 【设备】童锁保护说明
  ///
  /// In zh, this message translates to:
  /// **'开启后物理按键锁定，防止误触'**
  String get childLockSubtitle;

  /// 【设备】定时模式提示
  ///
  /// In zh, this message translates to:
  /// **'定时模式提示'**
  String get timerModeNoticeTitle;

  /// 【设备】定时模式提示内容
  ///
  /// In zh, this message translates to:
  /// **'定时仅在敞开模式下生效，开启定时将同时为您开启敞开模式，是否继续？'**
  String get timerModeNoticeContent;

  /// 【设备】同意并开启
  ///
  /// In zh, this message translates to:
  /// **'同意并开启'**
  String get agreeAndEnable;

  /// 【设备】已开启定时与敞开模式
  ///
  /// In zh, this message translates to:
  /// **'已开启定时与敞开模式'**
  String get timerOpenModeEnabled;

  /// 【设备】画面设置
  ///
  /// In zh, this message translates to:
  /// **'画面设置'**
  String get videoSettings;

  /// 【设备】画面翻转
  ///
  /// In zh, this message translates to:
  /// **'画面翻转'**
  String get videoFlip;

  /// 【设备】时间水印
  ///
  /// In zh, this message translates to:
  /// **'时间水印'**
  String get timeWatermark;

  /// 【设备】定时模式（标签）
  ///
  /// In zh, this message translates to:
  /// **'定时模式'**
  String get timerModeLabel;

  /// 【设备】定时已开启提示
  ///
  /// In zh, this message translates to:
  /// **'已开启 · 点击配置时间段'**
  String get timerEnabledHint;

  /// 【设备】仅敞开模式生效
  ///
  /// In zh, this message translates to:
  /// **'仅在敞开模式下生效'**
  String get timerOnlyOpenMode;

  /// 【设备】定时出粮时间段
  ///
  /// In zh, this message translates to:
  /// **'定时出粮时间段'**
  String get feedingTimerRange;

  /// 【通用】未设置
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get notSet;

  /// 【设备】呼唤录音
  ///
  /// In zh, this message translates to:
  /// **'呼唤录音'**
  String get callRecording;

  /// 【设备】删除录音
  ///
  /// In zh, this message translates to:
  /// **'删除录音'**
  String get deleteRecording;

  /// 【设备】删除录音确认
  ///
  /// In zh, this message translates to:
  /// **'确定要删除「{name}」吗？删除指令将同步下发至喂食器。'**
  String deleteRecordingConfirm(Object name);

  /// 【设备】删除已提交同步中
  ///
  /// In zh, this message translates to:
  /// **'已提交删除，正在同步设备'**
  String get deleteSubmittedSyncing;

  /// 【设备】录制新录音
  ///
  /// In zh, this message translates to:
  /// **'录制新录音'**
  String get recordNewAudio;

  /// 【设备】暂无录音
  ///
  /// In zh, this message translates to:
  /// **'暂无呼唤录音'**
  String get noRecording;

  /// 【设备】暂无录音说明
  ///
  /// In zh, this message translates to:
  /// **'录制 1-30 秒语音并同步到喂食器，出粮时呼唤爱宠'**
  String get noRecordingSubtitle;

  /// 【设备】未命名录音
  ///
  /// In zh, this message translates to:
  /// **'未命名录音'**
  String get unnamedRecording;

  /// 【设备】同步中
  ///
  /// In zh, this message translates to:
  /// **'同步中'**
  String get syncing;

  /// 【设备】已同步
  ///
  /// In zh, this message translates to:
  /// **'已同步'**
  String get synced;

  /// 【设备】同步失败
  ///
  /// In zh, this message translates to:
  /// **'同步失败'**
  String get syncFailed;

  /// 【设备】切换模式失败
  ///
  /// In zh, this message translates to:
  /// **'切换模式失败，请检查设备在线状态'**
  String get switchModeFailed;

  /// 【设备】开启定时失败
  ///
  /// In zh, this message translates to:
  /// **'开启定时模式失败，请检查设备在线状态'**
  String get enableTimerFailed;

  /// 【设备】关闭定时失败
  ///
  /// In zh, this message translates to:
  /// **'关闭定时模式失败'**
  String get disableTimerFailed;

  /// 【设备】控制推杆失败
  ///
  /// In zh, this message translates to:
  /// **'控制推杆失败'**
  String get controlRodFailed;

  /// 【设备】设置童锁失败
  ///
  /// In zh, this message translates to:
  /// **'设置童锁失败'**
  String get setChildLockFailed;

  /// 【设备】设置时间水印失败
  ///
  /// In zh, this message translates to:
  /// **'设置时间水印失败'**
  String get setWatermarkFailed;

  /// 【设备】设置画面翻转失败
  ///
  /// In zh, this message translates to:
  /// **'设置画面翻转失败'**
  String get setFlipFailed;

  /// 【设备】设置定时时间段失败
  ///
  /// In zh, this message translates to:
  /// **'设置定时时间段失败'**
  String get setTimerRangeFailed;

  /// 【设备】清空定时失败
  ///
  /// In zh, this message translates to:
  /// **'清空定时失败'**
  String get clearTimerFailed;

  /// 【设备】重置网络失败
  ///
  /// In zh, this message translates to:
  /// **'重置网络指令发送失败'**
  String get resetWifiFailed;

  /// 【设备】获取直播参数失败
  ///
  /// In zh, this message translates to:
  /// **'获取直播参数失败'**
  String get liveParamFailed;

  /// 【设备】无固件可升级
  ///
  /// In zh, this message translates to:
  /// **'没有要升级的固件'**
  String get noFirmwareToUpgrade;

  /// 【设备】下发固件升级失败
  ///
  /// In zh, this message translates to:
  /// **'下发固件升级失败'**
  String get firmwareDispatchFailed;

  /// 【设备】重命名失败
  ///
  /// In zh, this message translates to:
  /// **'重命名失败'**
  String get renameFailed;

  /// 【设备】音频播放失败
  ///
  /// In zh, this message translates to:
  /// **'音频播放失败，请稍后重试'**
  String get audioPlayFailed;

  /// 【设备】工作模式说明
  ///
  /// In zh, this message translates to:
  /// **'工作模式说明'**
  String get workModeHelpTitle;

  /// 【设备】敞开模式说明
  ///
  /// In zh, this message translates to:
  /// **'仅该模式下支持在控制页手动切换推拉杆的推出与收回。'**
  String get openModeHelp;

  /// 【设备】红外模式说明
  ///
  /// In zh, this message translates to:
  /// **'红外感应到宠物靠近时自动推出，离开后自动收回；该模式下不支持手动推拉。'**
  String get infraredModeHelp;

  /// 【设备】猫脸识别说明
  ///
  /// In zh, this message translates to:
  /// **'摄像头识别到目标猫咪靠近时自动推出，离开后自动收回；该模式下不支持手动推拉。'**
  String get faceAiModeHelp;

  /// 【设备】定时模式帮助
  ///
  /// In zh, this message translates to:
  /// **'定时模式（设置页配置）'**
  String get timerModeHelp;

  /// 【设备】定时模式帮助说明
  ///
  /// In zh, this message translates to:
  /// **'需在敞开模式下执行；到达设定时间段自动推出，结束时自动收回。'**
  String get timerModeHelpDesc;

  /// 【设备】定时徽标
  ///
  /// In zh, this message translates to:
  /// **'定时 {range}'**
  String timerBadge(Object range);

  /// 【设备】定时已开
  ///
  /// In zh, this message translates to:
  /// **'定时已开'**
  String get timerEnabled;

  /// 【设备】无定时计划
  ///
  /// In zh, this message translates to:
  /// **'暂无定时计划，点击右上角图标添加'**
  String get noTimerPlan;

  /// 【设备】定时说明
  ///
  /// In zh, this message translates to:
  /// **'到达时间推出推杆，结束时自动收回'**
  String get timerDesc;

  /// 【设备】选择出粮开始时间
  ///
  /// In zh, this message translates to:
  /// **'选择出粮开始时间'**
  String get selectFeedStartTime;

  /// 【设备】选择出粮闭合时间
  ///
  /// In zh, this message translates to:
  /// **'选择出粮闭合时间'**
  String get selectFeedEndTime;

  /// 【设备】网络参数与重置
  ///
  /// In zh, this message translates to:
  /// **'网络参数与重置'**
  String get networkParamsReset;

  /// 【设备】Wi-Fi 名称
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 名称'**
  String get wifiName;

  /// 【设备】信号强度
  ///
  /// In zh, this message translates to:
  /// **'信号强度'**
  String get signalStrength;

  /// 【设备】网络信道
  ///
  /// In zh, this message translates to:
  /// **'网络信道'**
  String get networkChannel;

  /// 【设备】硬件地址
  ///
  /// In zh, this message translates to:
  /// **'硬件地址'**
  String get hardwareAddress;

  /// 【设备】重置设备网络
  ///
  /// In zh, this message translates to:
  /// **'重置设备网络'**
  String get resetDeviceNetwork;

  /// 【设备】重置网络确认
  ///
  /// In zh, this message translates to:
  /// **'重置后设备将断开当前 Wi-Fi 并进入重新配网状态，确认继续？'**
  String get resetNetworkConfirm;

  /// 【设备】确认重置
  ///
  /// In zh, this message translates to:
  /// **'确认重置'**
  String get confirmReset;

  /// 【设备】录音默认名
  ///
  /// In zh, this message translates to:
  /// **'呼唤录音{index}'**
  String recordingNameAuto(Object index);

  /// 【设备】授予麦克风权限
  ///
  /// In zh, this message translates to:
  /// **'请先授予麦克风权限'**
  String get grantMicPermission;

  /// 【设备】录音过短
  ///
  /// In zh, this message translates to:
  /// **'录音时长不能少于 1 秒'**
  String get recordingTooShort;

  /// 【设备】录音达到上限
  ///
  /// In zh, this message translates to:
  /// **'已达到最长 30 秒，自动停止录音'**
  String get recordingReachedLimit;

  /// 【设备】试听失败
  ///
  /// In zh, this message translates to:
  /// **'本地试听失败'**
  String get previewFailed;

  /// 【设备】请先录制
  ///
  /// In zh, this message translates to:
  /// **'请先录制 1-30 秒的语音'**
  String get recordFirst;

  /// 【设备】请输入录音名称
  ///
  /// In zh, this message translates to:
  /// **'请输入录音名称'**
  String get enterRecordingName;

  /// 【设备】已上传同步中
  ///
  /// In zh, this message translates to:
  /// **'已上传，正在同步至设备'**
  String get uploadedSyncing;

  /// 【设备】录制呼唤语音
  ///
  /// In zh, this message translates to:
  /// **'录制呼唤语音'**
  String get recordCallVoice;

  /// 【设备】正在录音
  ///
  /// In zh, this message translates to:
  /// **'正在录音，点击下方按钮结束'**
  String get recordingInProgress;

  /// 【设备】录制完成
  ///
  /// In zh, this message translates to:
  /// **'录制完成，可试听或重新录制'**
  String get recordingDone;

  /// 【设备】录音提示
  ///
  /// In zh, this message translates to:
  /// **'支持 1-30 秒语音，点击麦克风开始'**
  String get recordingHint;

  /// 【通用】停止
  ///
  /// In zh, this message translates to:
  /// **'停止'**
  String get stop;

  /// 【通用】试听
  ///
  /// In zh, this message translates to:
  /// **'试听'**
  String get preview;

  /// 【设备】结束录音
  ///
  /// In zh, this message translates to:
  /// **'结束录音'**
  String get stopRecording;

  /// 【设备】重新录制
  ///
  /// In zh, this message translates to:
  /// **'重新录制'**
  String get rerecord;

  /// 【设备】开始录音
  ///
  /// In zh, this message translates to:
  /// **'开始录音'**
  String get startRecording;

  /// 【设备】录音名称
  ///
  /// In zh, this message translates to:
  /// **'录音名称'**
  String get recordingName;

  /// 【设备】上传并同步
  ///
  /// In zh, this message translates to:
  /// **'上传并同步到设备'**
  String get uploadAndSync;

  /// 【设备】视频连接失败
  ///
  /// In zh, this message translates to:
  /// **'视频连接失败'**
  String get videoConnectFailed;

  /// 【设备】设备离线
  ///
  /// In zh, this message translates to:
  /// **'设备离线'**
  String get deviceOffline;

  /// 【设备】获取直播失败
  ///
  /// In zh, this message translates to:
  /// **'获取直播失败'**
  String get liveFetchFailed;

  /// 【设备】点击重试
  ///
  /// In zh, this message translates to:
  /// **'{tip}，点击重试'**
  String tapRetry(Object tip);

  /// 【设备】等待推流
  ///
  /// In zh, this message translates to:
  /// **'等待设备端推流...'**
  String get waitingForStream;

  /// 【设备】已静音
  ///
  /// In zh, this message translates to:
  /// **'已静音'**
  String get muted;

  /// 【设备】声音
  ///
  /// In zh, this message translates to:
  /// **'声音'**
  String get sound;

  /// 【设备】截图
  ///
  /// In zh, this message translates to:
  /// **'截图'**
  String get screenshot;

  /// 【设备】授予相册权限
  ///
  /// In zh, this message translates to:
  /// **'请先授予相册权限以保存截图'**
  String get grantAlbumPermission;

  /// 【设备】截图超时
  ///
  /// In zh, this message translates to:
  /// **'截图超时，请重试'**
  String get screenshotTimeout;

  /// 【设备】截图失败
  ///
  /// In zh, this message translates to:
  /// **'截图失败，请稍后重试'**
  String get screenshotFailed;

  /// 【设备】截图失败带码
  ///
  /// In zh, this message translates to:
  /// **'截图失败 ({code})'**
  String screenshotFailedCode(Object code);

  /// 【设备】截图已保存
  ///
  /// In zh, this message translates to:
  /// **'截图已保存到系统相册'**
  String get screenshotSaved;

  /// 【设备】保存相册失败
  ///
  /// In zh, this message translates to:
  /// **'保存相册失败，请检查权限'**
  String get saveAlbumFailed;

  /// 【宠物】性别-雌性
  ///
  /// In zh, this message translates to:
  /// **'雌性'**
  String get petSexFemale;

  /// 【宠物】性别-雄性
  ///
  /// In zh, this message translates to:
  /// **'雄性'**
  String get petSexMale;

  /// 【宠物】性别-已绝育雌性
  ///
  /// In zh, this message translates to:
  /// **'已绝育雌性'**
  String get petSexNeuteredFemale;

  /// 【宠物】性别-已绝育雄性
  ///
  /// In zh, this message translates to:
  /// **'已绝育雄性'**
  String get petSexNeuteredMale;

  /// 【宠物】活跃度-不活跃
  ///
  /// In zh, this message translates to:
  /// **'不活跃'**
  String get activenessLow;

  /// 【宠物】活跃度-正常
  ///
  /// In zh, this message translates to:
  /// **'正常'**
  String get activenessNormal;

  /// 【宠物】活跃度-非常活跃
  ///
  /// In zh, this message translates to:
  /// **'非常活跃'**
  String get activenessHigh;

  /// 【通用】未知
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get unknown;

  /// 【宠物】年龄-不足一月
  ///
  /// In zh, this message translates to:
  /// **'不到1个月'**
  String get ageUnderMonth;

  /// 【宠物】年龄-月
  ///
  /// In zh, this message translates to:
  /// **'{months} 个月'**
  String ageMonths(Object months);

  /// 【宠物】年龄-岁月
  ///
  /// In zh, this message translates to:
  /// **'{years} 岁 {months} 个月'**
  String ageYearsMonths(Object months, Object years);

  /// 【宠物】年龄-岁
  ///
  /// In zh, this message translates to:
  /// **'{years} 岁'**
  String ageYears(Object years);

  /// 【宠物】删除宠物
  ///
  /// In zh, this message translates to:
  /// **'删除宠物'**
  String get deletePet;

  /// 【宠物】删除宠物确认
  ///
  /// In zh, this message translates to:
  /// **'确定要删除“{name}”的资料吗？此操作无法撤销。'**
  String deletePetConfirm(Object name);

  /// 【宠物】爱宠档案
  ///
  /// In zh, this message translates to:
  /// **'爱宠档案'**
  String get petArchive;

  /// 【宠物】宠物空态
  ///
  /// In zh, this message translates to:
  /// **'暂无宠物资料，点击右上角添加'**
  String get noPetEmpty;

  /// 【宠物】添加宠物
  ///
  /// In zh, this message translates to:
  /// **'添加宠物'**
  String get addPet;

  /// 【宠物】品种体重
  ///
  /// In zh, this message translates to:
  /// **'品种: {breed} · 体重: {weight}kg'**
  String petBreedWeight(Object breed, Object weight);

  /// 【宠物】年龄活跃度
  ///
  /// In zh, this message translates to:
  /// **'年龄: {age} · 活跃度: {activeness}'**
  String petAgeActiveness(Object activeness, Object age);

  /// 【宠物】照片过多提示
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，建议保留 {count} 张清晰侧身照以保证识别速度'**
  String aiPhotosTooManyHint(Object count);

  /// 【宠物】最多照片提示
  ///
  /// In zh, this message translates to:
  /// **'最多只能上传 {count} 张宠物照片'**
  String maxPhotosHint(Object count);

  /// 【宠物】编辑宠物
  ///
  /// In zh, this message translates to:
  /// **'编辑宠物'**
  String get editPet;

  /// 【宠物】头像提示-AI
  ///
  /// In zh, this message translates to:
  /// **'建议上传清晰正面照（含头和前肢），便于识别'**
  String get aiAvatarHint;

  /// 【宠物】头像提示
  ///
  /// In zh, this message translates to:
  /// **'建议上传爱宠清晰正面照（含头和前肢）'**
  String get avatarHint;

  /// 【宠物】猫咪
  ///
  /// In zh, this message translates to:
  /// **'猫咪'**
  String get cat;

  /// 【宠物】狗狗
  ///
  /// In zh, this message translates to:
  /// **'狗狗'**
  String get dog;

  /// 【宠物】名字
  ///
  /// In zh, this message translates to:
  /// **'名字'**
  String get nameLabel;

  /// 【宠物】请输入宠物名字
  ///
  /// In zh, this message translates to:
  /// **'请输入宠物名字'**
  String get enterPetName;

  /// 【宠物】品种
  ///
  /// In zh, this message translates to:
  /// **'品种'**
  String get breed;

  /// 【宠物】请选择品种
  ///
  /// In zh, this message translates to:
  /// **'请选择品种'**
  String get selectBreed;

  /// 【宠物】体重标签
  ///
  /// In zh, this message translates to:
  /// **'体重 (kg)'**
  String get weightKgLabel;

  /// 【宠物】体重示例
  ///
  /// In zh, this message translates to:
  /// **'例如：4.5'**
  String get weightExample;

  /// 【宠物】生日
  ///
  /// In zh, this message translates to:
  /// **'生日'**
  String get birthday;

  /// 【宠物】请选择生日
  ///
  /// In zh, this message translates to:
  /// **'请选择生日'**
  String get selectBirthday;

  /// 【宠物】选择出生日期
  ///
  /// In zh, this message translates to:
  /// **'选择宠物出生日期'**
  String get selectBirthDate;

  /// 【宠物】性别
  ///
  /// In zh, this message translates to:
  /// **'性别'**
  String get gender;

  /// 【宠物】活跃程度
  ///
  /// In zh, this message translates to:
  /// **'活跃程度'**
  String get activenessLabel;

  /// 【宠物】备注信息
  ///
  /// In zh, this message translates to:
  /// **'备注信息'**
  String get remarkInfo;

  /// 【宠物】备注提示
  ///
  /// In zh, this message translates to:
  /// **'选填，如饮食习惯、过敏史等'**
  String get remarkHint;

  /// 【宠物】绑定设备
  ///
  /// In zh, this message translates to:
  /// **'绑定设备'**
  String get boundDevices;

  /// 【宠物】选择设备
  ///
  /// In zh, this message translates to:
  /// **'选择设备'**
  String get selectDevice;

  /// 【宠物】修改绑定
  ///
  /// In zh, this message translates to:
  /// **'修改绑定'**
  String get modifyBinding;

  /// 【宠物】未绑定设备
  ///
  /// In zh, this message translates to:
  /// **'暂未绑定智能设备，点击选择'**
  String get noBoundDevice;

  /// 【宠物】待保存
  ///
  /// In zh, this message translates to:
  /// **'待保存'**
  String get pendingSave;

  /// 【宠物】主设备
  ///
  /// In zh, this message translates to:
  /// **'主设备'**
  String get primaryDevice;

  /// 【宠物】默认宠物
  ///
  /// In zh, this message translates to:
  /// **'默认宠物'**
  String get defaultPet;

  /// 【宠物】绑定时间
  ///
  /// In zh, this message translates to:
  /// **'绑定于 {date}'**
  String boundOn(Object date);

  /// 【宠物】已复制设备ID
  ///
  /// In zh, this message translates to:
  /// **'已复制设备 ID'**
  String get deviceIdCopied;

  /// 【宠物】选择绑定设备
  ///
  /// In zh, this message translates to:
  /// **'选择绑定设备（可多选）'**
  String get selectBoundDevices;

  /// 【宠物】多设备说明
  ///
  /// In zh, this message translates to:
  /// **'可同时关联多台智能设备'**
  String get multiDeviceSubtitle;

  /// 【宠物】无可绑定设备
  ///
  /// In zh, this message translates to:
  /// **'暂无可绑定的智能设备'**
  String get noBindableDevice;

  /// 【宠物】确定不绑定
  ///
  /// In zh, this message translates to:
  /// **'确定（暂不绑定）'**
  String get confirmNoBind;

  /// 【宠物】确定已选设备
  ///
  /// In zh, this message translates to:
  /// **'确定（已选 {count} 台）'**
  String confirmSelectedDevices(Object count);

  /// 【宠物】精简照片提示
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，建议将下方照片精简至 2 张以提升识别速度'**
  String get aiTrimPhotosHint;

  /// 【宠物】补齐照片提示
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，建议补齐正面头像与 2 张侧身全身照'**
  String get aiCompletePhotosHint;

  /// 【宠物】照片数量提示
  ///
  /// In zh, this message translates to:
  /// **'照片数量提示'**
  String get photoCountNotice;

  /// 【宠物】照片超量内容
  ///
  /// In zh, this message translates to:
  /// **'当前已绑定喂食器，宠物照片超过 2 张可能增加设备识别耗时。建议精简为 2 张清晰的左、右侧身全身照，是否先去调整？'**
  String get photoOverLimitContent;

  /// 【宠物】仍要保存
  ///
  /// In zh, this message translates to:
  /// **'仍要保存'**
  String get saveAnyway;

  /// 【宠物】去精简
  ///
  /// In zh, this message translates to:
  /// **'去精简'**
  String get goTrim;

  /// 【宠物】照片补充提示
  ///
  /// In zh, this message translates to:
  /// **'照片补充提示'**
  String get photoSupplementNotice;

  /// 【宠物】缺失头像与照片提示
  ///
  /// In zh, this message translates to:
  /// **'当前已绑定喂食器，未上传正面头像和侧身照片将影响设备识别效果，是否先去补充？'**
  String get missingBothHint;

  /// 【宠物】缺失头像提示
  ///
  /// In zh, this message translates to:
  /// **'当前已绑定喂食器，未上传清晰正面头像将影响设备识别效果，是否先去补充？'**
  String get missingAvatarHint;

  /// 【宠物】缺失侧身照提示
  ///
  /// In zh, this message translates to:
  /// **'当前已绑定喂食器，未上传侧身全身照将影响设备识别效果，是否先去补充？'**
  String get missingPhotoHint;

  /// 【宠物】稍后再传
  ///
  /// In zh, this message translates to:
  /// **'稍后再传'**
  String get uploadLater;

  /// 【宠物】去上传
  ///
  /// In zh, this message translates to:
  /// **'去上传'**
  String get goUpload;

  /// 【宠物】图片上传中
  ///
  /// In zh, this message translates to:
  /// **'图片正在上传，请稍候'**
  String get uploadingImage;

  /// 【宠物】请输入昵称
  ///
  /// In zh, this message translates to:
  /// **'请输入宠物昵称'**
  String get enterPetNickname;

  /// 【宠物】请选择品种
  ///
  /// In zh, this message translates to:
  /// **'请选择宠物品种'**
  String get selectPetBreed;

  /// 【宠物】保存失败
  ///
  /// In zh, this message translates to:
  /// **'保存失败'**
  String get saveFailed;

  /// 【宠物】选择狗狗品种
  ///
  /// In zh, this message translates to:
  /// **'选择狗狗品种'**
  String get selectDogBreed;

  /// 【宠物】选择猫咪品种
  ///
  /// In zh, this message translates to:
  /// **'选择猫咪品种'**
  String get selectCatBreed;

  /// 【宠物】搜索品种
  ///
  /// In zh, this message translates to:
  /// **'搜索品种名称或首字母'**
  String get searchBreed;

  /// 【通用】重试
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retry;

  /// 【宠物】无匹配品种
  ///
  /// In zh, this message translates to:
  /// **'未找到匹配品种'**
  String get noBreedFound;

  /// 【宠物】宠物头像
  ///
  /// In zh, this message translates to:
  /// **'宠物头像'**
  String get petAvatar;

  /// 【宠物】删除照片
  ///
  /// In zh, this message translates to:
  /// **'删除照片'**
  String get deletePhoto;

  /// 【通用】关闭
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// 【宠物】更换头像
  ///
  /// In zh, this message translates to:
  /// **'更换头像'**
  String get replaceAvatar;

  /// 【通用】图片加载失败
  ///
  /// In zh, this message translates to:
  /// **'图片加载失败'**
  String get imageLoadFailed;

  /// 【宠物】上传正面头像
  ///
  /// In zh, this message translates to:
  /// **'上传{pet}正面头像'**
  String uploadFrontAvatar(Object pet);

  /// 【宠物】上传侧身/全身照
  ///
  /// In zh, this message translates to:
  /// **'上传{pet}侧身 / 全身照'**
  String uploadSidePhoto(Object pet);

  /// 【宠物】头像副标题-AI
  ///
  /// In zh, this message translates to:
  /// **'清晰的正面照（含头和前肢）有助于喂食器更准确地识别爱宠'**
  String get aiAvatarSubtitle;

  /// 【宠物】头像副标题
  ///
  /// In zh, this message translates to:
  /// **'建议使用清晰的正面照（含头和前肢），方便展示与区分爱宠档案'**
  String get avatarSubtitle;

  /// 【宠物】照片副标题-AI
  ///
  /// In zh, this message translates to:
  /// **'建议上传左、右侧身全身照（最多 2 张），完整清晰识别更快'**
  String get aiPhotoSubtitle;

  /// 【宠物】照片副标题
  ///
  /// In zh, this message translates to:
  /// **'建议补充左、右侧身等清晰全身照，完整记录毛色花纹与体型'**
  String get photoSubtitle;

  /// 【宠物】引导-正面
  ///
  /// In zh, this message translates to:
  /// **'正面平视，完整拍出头部与前肢'**
  String get guideTipFront;

  /// 【宠物】引导-光线
  ///
  /// In zh, this message translates to:
  /// **'光线充足自然，单只宠物入镜'**
  String get guideTipLight;

  /// 【宠物】引导-距离
  ///
  /// In zh, this message translates to:
  /// **'适当拉开距离，完整拍出侧身与全身'**
  String get guideTipDistance;

  /// 【宠物】引导-侧身站姿
  ///
  /// In zh, this message translates to:
  /// **'推荐左、右侧身清晰站姿，主体居中'**
  String get guideTipSidePose;

  /// 【宠物】避免-逆光
  ///
  /// In zh, this message translates to:
  /// **'逆光过暗、画面模糊或背影遮挡'**
  String get guideTipBadBacklight;

  /// 【宠物】避免-多宠
  ///
  /// In zh, this message translates to:
  /// **'多只宠物同框，主体不够突出'**
  String get guideTipBadMulti;

  /// 【宠物】避免-局部特写
  ///
  /// In zh, this message translates to:
  /// **'仅拍局部特写或身体被遮挡'**
  String get guideTipBadCloseup;

  /// 【宠物】避免-模糊反光
  ///
  /// In zh, this message translates to:
  /// **'多只宠物同框、画面模糊或反光'**
  String get guideTipBadMultiBlur;

  /// 【宠物】建议构图
  ///
  /// In zh, this message translates to:
  /// **'建议构图'**
  String get suggestComposition;

  /// 【宠物】尽量避免
  ///
  /// In zh, this message translates to:
  /// **'尽量避免'**
  String get avoidTips;

  /// 【宠物】左侧身照
  ///
  /// In zh, this message translates to:
  /// **'左侧身照'**
  String get leftSidePhoto;

  /// 【宠物】右侧身照
  ///
  /// In zh, this message translates to:
  /// **'右侧身照'**
  String get rightSidePhoto;

  /// 【宠物】补充照片
  ///
  /// In zh, this message translates to:
  /// **'补充照片'**
  String get addMorePhoto;

  /// 【宠物】宠物照片
  ///
  /// In zh, this message translates to:
  /// **'宠物照片'**
  String get petPhotos;

  /// 【宠物】拍摄建议
  ///
  /// In zh, this message translates to:
  /// **'拍摄建议'**
  String get shootingGuide;

  /// 【宠物】左侧身全身
  ///
  /// In zh, this message translates to:
  /// **'左侧身全身'**
  String get leftSideFull;

  /// 【宠物】右侧身全身
  ///
  /// In zh, this message translates to:
  /// **'右侧身全身'**
  String get rightSideFull;

  /// 【宠物】正面全身
  ///
  /// In zh, this message translates to:
  /// **'正面全身'**
  String get frontFull;

  /// 【宠物】AI 超量提示
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，当前照片超过 {count} 张可能影响识别速度，建议点击右上角 × 精简至 {count} 张清晰侧身全身照'**
  String aiOverLimitHint(Object count);

  /// 【宠物】AI 照片提示
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，建议上传 {count} 张左右侧身清晰全身照（单宠入镜，避免模糊与遮挡）：'**
  String aiPhotoHint(Object count);

  /// 【宠物】默认照片提示
  ///
  /// In zh, this message translates to:
  /// **'建议上传清晰侧身或全身照，完整记录爱宠毛色与体型（最多 {count} 张）：'**
  String defaultPhotoHint(Object count);

  /// 【宠物】照片已满
  ///
  /// In zh, this message translates to:
  /// **'已传满 {count} 张，点击照片可放大预览或删除'**
  String photoFull(Object count);

  /// 【用户】反馈类型-使用反馈
  ///
  /// In zh, this message translates to:
  /// **'使用反馈'**
  String get feedbackKindGeneral;

  /// 【用户】反馈类型-设备问题
  ///
  /// In zh, this message translates to:
  /// **'设备问题'**
  String get feedbackKindDevice;

  /// 【用户】反馈状态-待处理
  ///
  /// In zh, this message translates to:
  /// **'待处理'**
  String get feedbackStatusPending;

  /// 【用户】反馈状态-处理中
  ///
  /// In zh, this message translates to:
  /// **'处理中'**
  String get feedbackStatusProcessing;

  /// 【用户】反馈状态-已解决
  ///
  /// In zh, this message translates to:
  /// **'已解决'**
  String get feedbackStatusResolved;

  /// 【用户】反馈状态-已关闭
  ///
  /// In zh, this message translates to:
  /// **'已关闭'**
  String get feedbackStatusClosed;

  /// 【用户】宠物数量
  ///
  /// In zh, this message translates to:
  /// **'{count} 只宠物'**
  String petCountLabel(Object count);

  /// 【用户】未添加
  ///
  /// In zh, this message translates to:
  /// **'未添加'**
  String get notAdded;

  /// 【用户】简体中文
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get simplifiedChinese;

  /// 【用户】英文语言名
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get english;

  /// 【用户】未获取到账号
  ///
  /// In zh, this message translates to:
  /// **'未获取到当前账号'**
  String get accountNotAvailable;

  /// 【用户】退出确认
  ///
  /// In zh, this message translates to:
  /// **'确定要退出当前账号吗？'**
  String get logoutConfirm;

  /// 【用户】选择问题设备
  ///
  /// In zh, this message translates to:
  /// **'选择问题设备'**
  String get selectProblemDevice;

  /// 【用户】暂不选择
  ///
  /// In zh, this message translates to:
  /// **'暂不选择'**
  String get notSelect;

  /// 【用户】无已绑定设备
  ///
  /// In zh, this message translates to:
  /// **'当前暂无已绑定设备'**
  String get noDeviceAvailable;

  /// 【用户】请输入标题
  ///
  /// In zh, this message translates to:
  /// **'请输入问题标题'**
  String get enterFeedbackTitle;

  /// 【用户】请填写描述
  ///
  /// In zh, this message translates to:
  /// **'请填写详细描述'**
  String get enterFeedbackDesc;

  /// 【用户】提交成功
  ///
  /// In zh, this message translates to:
  /// **'提交成功，感谢您的反馈'**
  String get feedbackSubmitted;

  /// 【用户】设备反馈提示
  ///
  /// In zh, this message translates to:
  /// **'请描述设备出现的异常现象、发生时间或操作步骤，便于我们快速排查'**
  String get deviceFeedbackHint;

  /// 【用户】通用反馈提示
  ///
  /// In zh, this message translates to:
  /// **'请详细描述您遇到的问题或改进建议，帮助我们不断优化体验'**
  String get generalFeedbackHint;

  /// 【用户】反馈记录
  ///
  /// In zh, this message translates to:
  /// **'反馈记录'**
  String get feedbackRecords;

  /// 【用户】反馈类型
  ///
  /// In zh, this message translates to:
  /// **'反馈类型'**
  String get feedbackType;

  /// 【用户】关联设备
  ///
  /// In zh, this message translates to:
  /// **'关联设备'**
  String get relatedDevice;

  /// 【用户】反馈内容
  ///
  /// In zh, this message translates to:
  /// **'反馈内容'**
  String get feedbackContent;

  /// 【用户】标题占位
  ///
  /// In zh, this message translates to:
  /// **'一句话概括您的问题或建议'**
  String get feedbackTitleHint;

  /// 【用户】问题截图
  ///
  /// In zh, this message translates to:
  /// **'问题截图 / 照片'**
  String get feedbackImages;

  /// 【用户】添加图片
  ///
  /// In zh, this message translates to:
  /// **'添加图片'**
  String get addImage;

  /// 【用户】选填
  ///
  /// In zh, this message translates to:
  /// **'选填'**
  String get optional;

  /// 【用户】提交反馈
  ///
  /// In zh, this message translates to:
  /// **'提交反馈'**
  String get submitFeedback;

  /// 【用户】无反馈记录
  ///
  /// In zh, this message translates to:
  /// **'暂无反馈记录'**
  String get noFeedback;

  /// 【用户】无反馈说明
  ///
  /// In zh, this message translates to:
  /// **'使用过程中有任何问题或建议，欢迎随时告诉我们'**
  String get noFeedbackSubtitle;

  /// 【用户】去提交反馈
  ///
  /// In zh, this message translates to:
  /// **'去提交反馈'**
  String get goSubmitFeedback;

  /// 【用户】全部
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get all;

  /// 【用户】无状态反馈
  ///
  /// In zh, this message translates to:
  /// **'当前暂无“{status}”状态的反馈'**
  String noFeedbackStatus(Object status);

  /// 【通用】加载中
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get loading;

  /// 【用户】继续加载更多
  ///
  /// In zh, this message translates to:
  /// **'继续加载更多'**
  String get continueLoadMore;

  /// 【用户】查看全部
  ///
  /// In zh, this message translates to:
  /// **'查看全部'**
  String get viewAll;

  /// 【用户】已显示全部记录
  ///
  /// In zh, this message translates to:
  /// **'已显示全部记录'**
  String get allRecordsShown;

  /// 【用户】无标题反馈
  ///
  /// In zh, this message translates to:
  /// **'无标题反馈'**
  String get untitledFeedback;

  /// 【用户】已回复
  ///
  /// In zh, this message translates to:
  /// **'已回复'**
  String get replied;

  /// 【用户】反馈详情
  ///
  /// In zh, this message translates to:
  /// **'反馈详情'**
  String get feedbackDetail;

  /// 【用户】反馈不存在
  ///
  /// In zh, this message translates to:
  /// **'未找到该反馈记录'**
  String get feedbackNotFound;

  /// 【用户】反馈回复
  ///
  /// In zh, this message translates to:
  /// **'反馈回复'**
  String get feedbackReply;

  /// 【用户】空回复-已解决
  ///
  /// In zh, this message translates to:
  /// **'该反馈已处理完成。'**
  String get emptyReplyResolved;

  /// 【用户】空回复-已关闭
  ///
  /// In zh, this message translates to:
  /// **'该反馈已关闭。'**
  String get emptyReplyClosed;

  /// 【用户】空回复-处理中
  ///
  /// In zh, this message translates to:
  /// **'工作人员正在跟进处理中，请耐心等待。'**
  String get emptyReplyProcessing;

  /// 【用户】空回复-待处理
  ///
  /// In zh, this message translates to:
  /// **'我们已收到您的反馈，将尽快为您核实处理。'**
  String get emptyReplyPending;

  /// 【用户】头像上传异常
  ///
  /// In zh, this message translates to:
  /// **'头像上传返回数据异常'**
  String get avatarUploadError;

  /// 【用户】发送验证码失败
  ///
  /// In zh, this message translates to:
  /// **'发送验证码失败'**
  String get sendCodeFailed;

  /// 【用户】注销确认
  ///
  /// In zh, this message translates to:
  /// **'注销后账号数据将永久删除且无法恢复。我们将向 {account} 发送验证码以确认操作。'**
  String deleteAccountConfirm(Object account);

  /// 【用户】确认注销
  ///
  /// In zh, this message translates to:
  /// **'确认注销'**
  String get confirmDeleteAccount;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SEn();
    case 'zh':
      return SZh();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
