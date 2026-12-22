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

  /// No description provided for @selectCountry.
  ///
  /// In zh, this message translates to:
  /// **'选择国家/地区'**
  String get selectCountry;

  /// No description provided for @accountPasswordNotEmpty.
  ///
  /// In zh, this message translates to:
  /// **'账号或密码不能为空'**
  String get accountPasswordNotEmpty;

  /// No description provided for @accountNotEmpty.
  ///
  /// In zh, this message translates to:
  /// **'账号不能为空'**
  String get accountNotEmpty;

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

  /// No description provided for @privacySheetTitle.
  ///
  /// In zh, this message translates to:
  /// **'服务协议与隐私政策'**
  String get privacySheetTitle;

  /// No description provided for @privacyWelcome.
  ///
  /// In zh, this message translates to:
  /// **'欢迎来到 FULLX PET！\n\n在使用我们的服务前，请仔细阅读并同意'**
  String get privacyWelcome;

  /// No description provided for @privacySuffix.
  ///
  /// In zh, this message translates to:
  /// **'。我们将严格保护您的个人信息安全。'**
  String get privacySuffix;

  /// No description provided for @userAgreementTitle.
  ///
  /// In zh, this message translates to:
  /// **'用户协议'**
  String get userAgreementTitle;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get privacyPolicyTitle;

  /// No description provided for @disagree.
  ///
  /// In zh, this message translates to:
  /// **'不同意'**
  String get disagree;

  /// No description provided for @agreeAndContinue.
  ///
  /// In zh, this message translates to:
  /// **'同意并继续'**
  String get agreeAndContinue;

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

  /// No description provided for @done.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get done;

  /// No description provided for @nextStep.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get nextStep;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retry;

  /// No description provided for @reload.
  ///
  /// In zh, this message translates to:
  /// **'重新加载'**
  String get reload;

  /// No description provided for @copy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get copy;

  /// No description provided for @copySuccess.
  ///
  /// In zh, this message translates to:
  /// **'复制成功'**
  String get copySuccess;

  /// No description provided for @clear.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get clear;

  /// No description provided for @stop.
  ///
  /// In zh, this message translates to:
  /// **'停止'**
  String get stop;

  /// No description provided for @preview.
  ///
  /// In zh, this message translates to:
  /// **'试听'**
  String get preview;

  /// No description provided for @loadMore.
  ///
  /// In zh, this message translates to:
  /// **'加载更多'**
  String get loadMore;

  /// No description provided for @loading.
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get loading;

  /// No description provided for @notSet.
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get notSet;

  /// No description provided for @unknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get unknown;

  /// No description provided for @all.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get all;

  /// No description provided for @optional.
  ///
  /// In zh, this message translates to:
  /// **'选填'**
  String get optional;

  /// No description provided for @iUnderstand.
  ///
  /// In zh, this message translates to:
  /// **'我知道了'**
  String get iUnderstand;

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

  /// No description provided for @webViewLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'页面加载失败，请检查网络'**
  String get webViewLoadFailed;

  /// No description provided for @imageLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'图片加载失败'**
  String get imageLoadFailed;

  /// No description provided for @imageUploadFailed.
  ///
  /// In zh, this message translates to:
  /// **'图片上传失败，请稍后重试'**
  String get imageUploadFailed;

  /// No description provided for @homeInfoFailed.
  ///
  /// In zh, this message translates to:
  /// **'未找到有效的家庭信息'**
  String get homeInfoFailed;

  /// No description provided for @serverFormatError.
  ///
  /// In zh, this message translates to:
  /// **'服务端返回格式异常，请稍后重试'**
  String get serverFormatError;

  /// No description provided for @networkError.
  ///
  /// In zh, this message translates to:
  /// **'网络连接失败，请检查网络设置'**
  String get networkError;

  /// No description provided for @networkTimeout.
  ///
  /// In zh, this message translates to:
  /// **'网络连接超时，请稍后重试'**
  String get networkTimeout;

  /// No description provided for @sessionExpired.
  ///
  /// In zh, this message translates to:
  /// **'登录已过期，请重新登录'**
  String get sessionExpired;

  /// No description provided for @noPermission.
  ///
  /// In zh, this message translates to:
  /// **'暂无权限访问'**
  String get noPermission;

  /// No description provided for @serverError.
  ///
  /// In zh, this message translates to:
  /// **'服务器开小差了 ({code})'**
  String serverError(Object code);

  /// No description provided for @networkUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'网络未连接，请检查网络设置'**
  String get networkUnavailable;

  /// No description provided for @requestCancelled.
  ///
  /// In zh, this message translates to:
  /// **'请求已取消'**
  String get requestCancelled;

  /// No description provided for @networkRequestFailed.
  ///
  /// In zh, this message translates to:
  /// **'网络请求异常，请稍后重试'**
  String get networkRequestFailed;

  /// No description provided for @dataParseError.
  ///
  /// In zh, this message translates to:
  /// **'数据解析异常'**
  String get dataParseError;

  /// No description provided for @unknownError.
  ///
  /// In zh, this message translates to:
  /// **'未知错误'**
  String get unknownError;

  /// No description provided for @requestFailed.
  ///
  /// In zh, this message translates to:
  /// **'请求失败'**
  String get requestFailed;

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

  /// No description provided for @minuteUnit.
  ///
  /// In zh, this message translates to:
  /// **'分'**
  String get minuteUnit;

  /// No description provided for @gramUnit.
  ///
  /// In zh, this message translates to:
  /// **'g'**
  String get gramUnit;

  /// No description provided for @kgUnit.
  ///
  /// In zh, this message translates to:
  /// **'kg'**
  String get kgUnit;

  /// No description provided for @am.
  ///
  /// In zh, this message translates to:
  /// **'上午'**
  String get am;

  /// No description provided for @pm.
  ///
  /// In zh, this message translates to:
  /// **'下午'**
  String get pm;

  /// No description provided for @tabDevice.
  ///
  /// In zh, this message translates to:
  /// **'设备'**
  String get tabDevice;

  /// No description provided for @tabUsage.
  ///
  /// In zh, this message translates to:
  /// **'统计'**
  String get tabUsage;

  /// No description provided for @tabUser.
  ///
  /// In zh, this message translates to:
  /// **'用户'**
  String get tabUser;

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

  /// No description provided for @basicNetworkConfig.
  ///
  /// In zh, this message translates to:
  /// **'基础与网络配置'**
  String get basicNetworkConfig;

  /// No description provided for @wifiInfo.
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 信息'**
  String get wifiInfo;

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

  /// No description provided for @resetWifiFailed.
  ///
  /// In zh, this message translates to:
  /// **'重置网络指令发送失败'**
  String get resetWifiFailed;

  /// No description provided for @networkParamsReset.
  ///
  /// In zh, this message translates to:
  /// **'网络参数与重置'**
  String get networkParamsReset;

  /// No description provided for @wifiName.
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 名称'**
  String get wifiName;

  /// No description provided for @signalStrength.
  ///
  /// In zh, this message translates to:
  /// **'信号强度'**
  String get signalStrength;

  /// No description provided for @networkChannel.
  ///
  /// In zh, this message translates to:
  /// **'网络信道'**
  String get networkChannel;

  /// No description provided for @hardwareAddress.
  ///
  /// In zh, this message translates to:
  /// **'硬件地址'**
  String get hardwareAddress;

  /// No description provided for @resetDeviceNetwork.
  ///
  /// In zh, this message translates to:
  /// **'重置设备网络'**
  String get resetDeviceNetwork;

  /// No description provided for @resetNetworkConfirm.
  ///
  /// In zh, this message translates to:
  /// **'重置后设备将断开当前 Wi-Fi 并进入重新配网状态，确认继续？'**
  String get resetNetworkConfirm;

  /// No description provided for @confirmReset.
  ///
  /// In zh, this message translates to:
  /// **'确认重置'**
  String get confirmReset;

  /// No description provided for @bleDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'设备蓝牙连接已断开，请确认设备已通电并靠近手机'**
  String get bleDisconnected;

  /// No description provided for @bleTurnedOff.
  ///
  /// In zh, this message translates to:
  /// **'手机蓝牙已关闭，请开启蓝牙后重试'**
  String get bleTurnedOff;

  /// No description provided for @reconnectFailed.
  ///
  /// In zh, this message translates to:
  /// **'重连失败，请确认设备已开机并靠近手机'**
  String get reconnectFailed;

  /// No description provided for @bluetoothPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'未获取蓝牙权限'**
  String get bluetoothPermissionDenied;

  /// No description provided for @enableBluetooth.
  ///
  /// In zh, this message translates to:
  /// **'请确保已开启蓝牙'**
  String get enableBluetooth;

  /// No description provided for @scanFailed.
  ///
  /// In zh, this message translates to:
  /// **'扫描失败'**
  String get scanFailed;

  /// No description provided for @wifiOrPasswordEmpty.
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 或密码不能为空'**
  String get wifiOrPasswordEmpty;

  /// No description provided for @cloudConfigFailed.
  ///
  /// In zh, this message translates to:
  /// **'获取云端配置失败'**
  String get cloudConfigFailed;

  /// No description provided for @bindTimeout.
  ///
  /// In zh, this message translates to:
  /// **'绑定设备超时或失败，请重试'**
  String get bindTimeout;

  /// No description provided for @bindNoProductId.
  ///
  /// In zh, this message translates to:
  /// **'未匹配到有效的产品ID，无法绑定设备'**
  String get bindNoProductId;

  /// No description provided for @bindFailed.
  ///
  /// In zh, this message translates to:
  /// **'绑定设备失败，请重试'**
  String get bindFailed;

  /// No description provided for @wifiPasswordError.
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi 密码错误，请核对后重新输入'**
  String get wifiPasswordError;

  /// No description provided for @networkInterrupted.
  ///
  /// In zh, this message translates to:
  /// **'网络连接中断'**
  String get networkInterrupted;

  /// No description provided for @provisionErrorOrTimeout.
  ///
  /// In zh, this message translates to:
  /// **'配网异常或超时'**
  String get provisionErrorOrTimeout;

  /// No description provided for @deviceHelpStep1.
  ///
  /// In zh, this message translates to:
  /// **'确认设备已接通电源并处于开机状态'**
  String get deviceHelpStep1;

  /// No description provided for @deviceHelpStep2.
  ///
  /// In zh, this message translates to:
  /// **'按设备说明书操作，确认设备已进入配网模式'**
  String get deviceHelpStep2;

  /// No description provided for @deviceHelpStep3.
  ///
  /// In zh, this message translates to:
  /// **'确认手机蓝牙已开启，并将手机靠近设备 1 米内'**
  String get deviceHelpStep3;

  /// No description provided for @wifiApNotFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到该 Wi-Fi，请检查网络名称或确认路由器已开启'**
  String get wifiApNotFound;

  /// No description provided for @wifiWeakSignal.
  ///
  /// In zh, this message translates to:
  /// **'当前 Wi-Fi 信号过弱，请将设备移近路由器后重试'**
  String get wifiWeakSignal;

  /// No description provided for @wifiConnectFailed.
  ///
  /// In zh, this message translates to:
  /// **'设备连接路由器失败，请检查路由器网络或 DHCP 设置'**
  String get wifiConnectFailed;

  /// No description provided for @deviceNoResponse.
  ///
  /// In zh, this message translates to:
  /// **'设备未响应，请确认设备已通电并处于配网模式'**
  String get deviceNoResponse;

  /// No description provided for @routerConnectTimeout.
  ///
  /// In zh, this message translates to:
  /// **'设备连接路由器超时，请检查 Wi-Fi 信号及密码后重试'**
  String get routerConnectTimeout;

  /// No description provided for @refreshWifi.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get refreshWifi;

  /// No description provided for @scanningNearbyWifi.
  ///
  /// In zh, this message translates to:
  /// **'获取中...'**
  String get scanningNearbyWifi;

  /// No description provided for @bleDisconnectedHint.
  ///
  /// In zh, this message translates to:
  /// **'连接已断开，点击下方按钮将自动重连'**
  String get bleDisconnectedHint;

  /// No description provided for @cantFindDevice.
  ///
  /// In zh, this message translates to:
  /// **'找不到设备？'**
  String get cantFindDevice;

  /// No description provided for @rescan.
  ///
  /// In zh, this message translates to:
  /// **'重新扫描'**
  String get rescan;

  /// No description provided for @discoveredNearbyDevices.
  ///
  /// In zh, this message translates to:
  /// **'已发现 {count} 台附近设备，点击添加'**
  String discoveredNearbyDevices(Object count);

  /// No description provided for @discoveredDevicesRescan.
  ///
  /// In zh, this message translates to:
  /// **'已发现 {count} 台设备，点击上方重新扫描'**
  String discoveredDevicesRescan(Object count);

  /// No description provided for @scanStoppedRescan.
  ///
  /// In zh, this message translates to:
  /// **'扫描已停止，点击上方重新扫描'**
  String get scanStoppedRescan;

  /// No description provided for @enableBluetoothPermission.
  ///
  /// In zh, this message translates to:
  /// **'请开启手机蓝牙并授予蓝牙权限后重试'**
  String get enableBluetoothPermission;

  /// No description provided for @powerOnDeviceNearby.
  ///
  /// In zh, this message translates to:
  /// **'请将设备通电并靠近手机'**
  String get powerOnDeviceNearby;

  /// No description provided for @noNearbyDevice.
  ///
  /// In zh, this message translates to:
  /// **'暂未发现附近设备'**
  String get noNearbyDevice;

  /// No description provided for @redetect.
  ///
  /// In zh, this message translates to:
  /// **'重新检测'**
  String get redetect;

  /// No description provided for @searchProvisionSettings.
  ///
  /// In zh, this message translates to:
  /// **'搜索与配网设置'**
  String get searchProvisionSettings;

  /// No description provided for @filterUnknownDevices.
  ///
  /// In zh, this message translates to:
  /// **'过滤未知设备'**
  String get filterUnknownDevices;

  /// No description provided for @filterUnknownSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'隐藏没有名称的蓝牙设备'**
  String get filterUnknownSubtitle;

  /// No description provided for @autoFetchWifi.
  ///
  /// In zh, this message translates to:
  /// **'自动获取周围 Wi-Fi'**
  String get autoFetchWifi;

  /// No description provided for @autoFetchWifiSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'关闭后不向设备下发扫描指令，配网时将自动读取手机当前连接的 Wi-Fi'**
  String get autoFetchWifiSubtitle;

  /// No description provided for @preciseFilter.
  ///
  /// In zh, this message translates to:
  /// **'精确过滤'**
  String get preciseFilter;

  /// No description provided for @filterHint.
  ///
  /// In zh, this message translates to:
  /// **'多个名称用逗号隔开，如: FULLXPET, junvine'**
  String get filterHint;

  /// No description provided for @saveAndRescan.
  ///
  /// In zh, this message translates to:
  /// **'保存并重新搜索'**
  String get saveAndRescan;

  /// No description provided for @abortProvisionTitle.
  ///
  /// In zh, this message translates to:
  /// **'中断配网？'**
  String get abortProvisionTitle;

  /// No description provided for @abortProvisionContent.
  ///
  /// In zh, this message translates to:
  /// **'正在为设备配置网络，现在退出将中断本次配网流程。'**
  String get abortProvisionContent;

  /// No description provided for @continueProvision.
  ///
  /// In zh, this message translates to:
  /// **'继续配网'**
  String get continueProvision;

  /// No description provided for @confirmExit.
  ///
  /// In zh, this message translates to:
  /// **'确定退出'**
  String get confirmExit;

  /// No description provided for @backToReselect.
  ///
  /// In zh, this message translates to:
  /// **'返回重新选择'**
  String get backToReselect;

  /// No description provided for @reconnectingDevice.
  ///
  /// In zh, this message translates to:
  /// **'正在重连设备...'**
  String get reconnectingDevice;

  /// No description provided for @connectingDevice.
  ///
  /// In zh, this message translates to:
  /// **'正在连接设备...'**
  String get connectingDevice;

  /// No description provided for @tapToReconnect.
  ///
  /// In zh, this message translates to:
  /// **'点击重连设备'**
  String get tapToReconnect;

  /// No description provided for @reconfigure.
  ///
  /// In zh, this message translates to:
  /// **'重新配置'**
  String get reconfigure;

  /// No description provided for @selectEnterWifiPassword.
  ///
  /// In zh, this message translates to:
  /// **'选择并输入家庭 Wi-Fi 密码'**
  String get selectEnterWifiPassword;

  /// No description provided for @switchWifi.
  ///
  /// In zh, this message translates to:
  /// **'切换'**
  String get switchWifi;

  /// No description provided for @autoFilledPassword.
  ///
  /// In zh, this message translates to:
  /// **'已自动填充上次保存的密码'**
  String get autoFilledPassword;

  /// No description provided for @rememberWifiPassword.
  ///
  /// In zh, this message translates to:
  /// **'记住此 Wi-Fi 密码'**
  String get rememberWifiPassword;

  /// No description provided for @enterWifiNamePassword.
  ///
  /// In zh, this message translates to:
  /// **'请输入 Wi-Fi 名称和密码'**
  String get enterWifiNamePassword;

  /// No description provided for @keepPhoneNearDevice.
  ///
  /// In zh, this message translates to:
  /// **'请保持手机靠近设备'**
  String get keepPhoneNearDevice;

  /// No description provided for @addSuccess.
  ///
  /// In zh, this message translates to:
  /// **'添加成功'**
  String get addSuccess;

  /// No description provided for @enterDevice.
  ///
  /// In zh, this message translates to:
  /// **'进入设备'**
  String get enterDevice;

  /// No description provided for @provisionLogTitle.
  ///
  /// In zh, this message translates to:
  /// **'配网原始日志（{count}）'**
  String provisionLogTitle(Object count);

  /// No description provided for @bleCharacteristicNotFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到设备蓝牙通信通道，请重新配对'**
  String get bleCharacteristicNotFound;

  /// No description provided for @blePayloadTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'配网数据过长，超出蓝牙协议限制'**
  String get blePayloadTooLarge;

  /// No description provided for @logCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制全部原始日志'**
  String get logCopied;

  /// No description provided for @emptyLogs.
  ///
  /// In zh, this message translates to:
  /// **'暂无日志'**
  String get emptyLogs;

  /// No description provided for @selectNearbyWifi.
  ///
  /// In zh, this message translates to:
  /// **'选择附近 Wi-Fi'**
  String get selectNearbyWifi;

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

  /// No description provided for @renameFailed.
  ///
  /// In zh, this message translates to:
  /// **'重命名失败'**
  String get renameFailed;

  /// No description provided for @categoryAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get categoryAll;

  /// No description provided for @subProductAll.
  ///
  /// In zh, this message translates to:
  /// **'全部型号'**
  String get subProductAll;

  /// No description provided for @quickFilterTitle.
  ///
  /// In zh, this message translates to:
  /// **'快速筛选设备分类'**
  String get quickFilterTitle;

  /// No description provided for @quickFilterSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选择下方类目直达对应设备'**
  String get quickFilterSubtitle;

  /// No description provided for @deviceUnit.
  ///
  /// In zh, this message translates to:
  /// **'{count}台'**
  String deviceUnit(Object count);

  /// No description provided for @noDeviceBoundEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂未绑定智能设备，点击右上角 \"+\" 添加'**
  String get noDeviceBoundEmpty;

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
  /// **'3. 点击设备卡片进入详情，可在设置中重命名或删除'**
  String get guideStep3;

  /// No description provided for @guideStep4.
  ///
  /// In zh, this message translates to:
  /// **'4. 下拉列表可手动刷新设备状态'**
  String get guideStep4;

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

  /// No description provided for @timezoneSetSuccess.
  ///
  /// In zh, this message translates to:
  /// **'时区设置成功'**
  String get timezoneSetSuccess;

  /// No description provided for @modeAndParams.
  ///
  /// In zh, this message translates to:
  /// **'模式与参数配置'**
  String get modeAndParams;

  /// No description provided for @moreTools.
  ///
  /// In zh, this message translates to:
  /// **'更多工具与辅助'**
  String get moreTools;

  /// No description provided for @helpAndSupport.
  ///
  /// In zh, this message translates to:
  /// **'使用帮助与支持'**
  String get helpAndSupport;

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

  /// No description provided for @latestVersion.
  ///
  /// In zh, this message translates to:
  /// **'最新'**
  String get latestVersion;

  /// No description provided for @mcuFirmware.
  ///
  /// In zh, this message translates to:
  /// **'MCU 固件'**
  String get mcuFirmware;

  /// No description provided for @moduleFirmware.
  ///
  /// In zh, this message translates to:
  /// **'模组固件'**
  String get moduleFirmware;

  /// No description provided for @deviceFirmware.
  ///
  /// In zh, this message translates to:
  /// **'设备固件'**
  String get deviceFirmware;

  /// No description provided for @newVersionFound.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本 {version}'**
  String newVersionFound(Object version);

  /// No description provided for @newFirmwareFound.
  ///
  /// In zh, this message translates to:
  /// **'检测到新版本 ({version})，是否立即升级？升级过程约需要 1~2 分钟。'**
  String newFirmwareFound(Object version);

  /// No description provided for @otaReleaseNoteFallback.
  ///
  /// In zh, this message translates to:
  /// **'修复已知问题并优化设备运行稳定性。'**
  String get otaReleaseNoteFallback;

  /// No description provided for @updateContentLabel.
  ///
  /// In zh, this message translates to:
  /// **'更新内容：'**
  String get updateContentLabel;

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

  /// No description provided for @noFirmwareToUpgrade.
  ///
  /// In zh, this message translates to:
  /// **'没有要升级的固件'**
  String get noFirmwareToUpgrade;

  /// No description provided for @firmwareDispatchFailed.
  ///
  /// In zh, this message translates to:
  /// **'下发固件升级失败'**
  String get firmwareDispatchFailed;

  /// No description provided for @deviceOfflineError.
  ///
  /// In zh, this message translates to:
  /// **'设备离线无法操作'**
  String get deviceOfflineError;

  /// No description provided for @deviceOffline.
  ///
  /// In zh, this message translates to:
  /// **'设备离线'**
  String get deviceOffline;

  /// No description provided for @deviceOperatingError.
  ///
  /// In zh, this message translates to:
  /// **'设备正在运行中，请稍后操作'**
  String get deviceOperatingError;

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

  /// No description provided for @modeTimerLabel.
  ///
  /// In zh, this message translates to:
  /// **'定时模式'**
  String get modeTimerLabel;

  /// No description provided for @modeManualLabel.
  ///
  /// In zh, this message translates to:
  /// **'手动模式'**
  String get modeManualLabel;

  /// No description provided for @modeAutoLabel.
  ///
  /// In zh, this message translates to:
  /// **'自动模式'**
  String get modeAutoLabel;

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

  /// No description provided for @timerAlreadyExists.
  ///
  /// In zh, this message translates to:
  /// **'该定时时间已存在'**
  String get timerAlreadyExists;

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

  /// No description provided for @allLogsShown.
  ///
  /// In zh, this message translates to:
  /// **'已显示今日全部动态'**
  String get allLogsShown;

  /// No description provided for @catToiletLog.
  ///
  /// In zh, this message translates to:
  /// **'猫咪本次如厕: {seconds}秒'**
  String catToiletLog(Object seconds);

  /// No description provided for @catEntryLog.
  ///
  /// In zh, this message translates to:
  /// **'猫咪进入'**
  String get catEntryLog;

  /// No description provided for @todayTimesCount.
  ///
  /// In zh, this message translates to:
  /// **'今日 {times} 次'**
  String todayTimesCount(Object times);

  /// No description provided for @remainingLitter.
  ///
  /// In zh, this message translates to:
  /// **'余砂 {weight}'**
  String remainingLitter(Object weight);

  /// No description provided for @wasteBinGrams.
  ///
  /// In zh, this message translates to:
  /// **'便仓 {grams}g'**
  String wasteBinGrams(Object grams);

  /// No description provided for @paused.
  ///
  /// In zh, this message translates to:
  /// **'已暂停'**
  String get paused;

  /// No description provided for @running.
  ///
  /// In zh, this message translates to:
  /// **'运行中'**
  String get running;

  /// No description provided for @dndPeriod.
  ///
  /// In zh, this message translates to:
  /// **'勿扰时段: {range}'**
  String dndPeriod(Object range);

  /// No description provided for @autoDelayMinutesText.
  ///
  /// In zh, this message translates to:
  /// **'自动延迟: {minutes}分钟'**
  String autoDelayMinutesText(Object minutes);

  /// No description provided for @timerCleanGroups.
  ///
  /// In zh, this message translates to:
  /// **'定时清理: 已设{count}组'**
  String timerCleanGroups(Object count);

  /// No description provided for @manualOnlyClean.
  ///
  /// In zh, this message translates to:
  /// **'仅手动触发清理'**
  String get manualOnlyClean;

  /// No description provided for @buckleFastened.
  ///
  /// In zh, this message translates to:
  /// **'卡扣已扣紧'**
  String get buckleFastened;

  /// No description provided for @buckleLoose.
  ///
  /// In zh, this message translates to:
  /// **'卡扣未扣紧'**
  String get buckleLoose;

  /// No description provided for @buckleStatus.
  ///
  /// In zh, this message translates to:
  /// **'卡扣状态'**
  String get buckleStatus;

  /// No description provided for @deodorizing.
  ///
  /// In zh, this message translates to:
  /// **'净味中'**
  String get deodorizing;

  /// No description provided for @workMode.
  ///
  /// In zh, this message translates to:
  /// **'工作模式'**
  String get workMode;

  /// No description provided for @deodorizeOn.
  ///
  /// In zh, this message translates to:
  /// **'净味开'**
  String get deodorizeOn;

  /// No description provided for @locked.
  ///
  /// In zh, this message translates to:
  /// **'已锁定'**
  String get locked;

  /// No description provided for @plasmaDeodorizeMode.
  ///
  /// In zh, this message translates to:
  /// **'等离子除臭模式'**
  String get plasmaDeodorizeMode;

  /// No description provided for @alwaysOnMode.
  ///
  /// In zh, this message translates to:
  /// **'常开模式'**
  String get alwaysOnMode;

  /// No description provided for @cycleMode.
  ///
  /// In zh, this message translates to:
  /// **'循环模式'**
  String get cycleMode;

  /// No description provided for @timerGroupsSet.
  ///
  /// In zh, this message translates to:
  /// **'已设 {count} 组'**
  String timerGroupsSet(Object count);

  /// No description provided for @litterLow.
  ///
  /// In zh, this message translates to:
  /// **'偏少'**
  String get litterLow;

  /// No description provided for @litterHigh.
  ///
  /// In zh, this message translates to:
  /// **'偏多'**
  String get litterHigh;

  /// No description provided for @litterNormal.
  ///
  /// In zh, this message translates to:
  /// **'适宜'**
  String get litterNormal;

  /// No description provided for @deviceWeight.
  ///
  /// In zh, this message translates to:
  /// **'设备重量'**
  String get deviceWeight;

  /// No description provided for @litterRemaining.
  ///
  /// In zh, this message translates to:
  /// **'盆内余砂'**
  String get litterRemaining;

  /// No description provided for @wasteBin.
  ///
  /// In zh, this message translates to:
  /// **'集便仓'**
  String get wasteBin;

  /// No description provided for @plasmaWorkMode.
  ///
  /// In zh, this message translates to:
  /// **'等离子工作模式'**
  String get plasmaWorkMode;

  /// No description provided for @alwaysOnSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'开启后持续工作，直到手动关闭'**
  String get alwaysOnSubtitle;

  /// No description provided for @cycleSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'运行指定时间后自动休眠，循环往复'**
  String get cycleSubtitle;

  /// No description provided for @fineTuneSeconds.
  ///
  /// In zh, this message translates to:
  /// **'精细调节 (精确到秒)'**
  String get fineTuneSeconds;

  /// No description provided for @runTime.
  ///
  /// In zh, this message translates to:
  /// **'运行工作'**
  String get runTime;

  /// No description provided for @restTime.
  ///
  /// In zh, this message translates to:
  /// **'停歇休眠'**
  String get restTime;

  /// No description provided for @shortCycleWarning.
  ///
  /// In zh, this message translates to:
  /// **'单次启闭低于30秒可能会加速除臭模块损耗'**
  String get shortCycleWarning;

  /// No description provided for @weighingCalibration.
  ///
  /// In zh, this message translates to:
  /// **'称重校准'**
  String get weighingCalibration;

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
  /// **'· 确保猫砂盆四周无任何遮挡与碰撞物\n· 确保猫砂盆平稳放置在坚硬平整的地面上\n· 点击下一步后，设备将进入校准准备状态'**
  String get scaleStep1Desc;

  /// No description provided for @scaleStep2Title.
  ///
  /// In zh, this message translates to:
  /// **'选择校准参考物'**
  String get scaleStep2Title;

  /// No description provided for @scaleStep2Desc.
  ///
  /// In zh, this message translates to:
  /// **'· 建议参考物重量在 1000g - 5000g 之间（仅作建议）\n· 请确保稍后放入的物品与输入重量基本一致，否则可能影响称重准确度'**
  String get scaleStep2Desc;

  /// No description provided for @enterWeightInGrams.
  ///
  /// In zh, this message translates to:
  /// **'请输入参考物重量 (单位: 克)'**
  String get enterWeightInGrams;

  /// No description provided for @scaleStep3Title.
  ///
  /// In zh, this message translates to:
  /// **'放入参考物'**
  String get scaleStep3Title;

  /// No description provided for @scaleStep3Desc.
  ///
  /// In zh, this message translates to:
  /// **'· 请将参考物平稳放入设备桶仓中央，避免触碰周边\n· 请再次确认放入物品与输入重量基本一致，放置稳固后再点击下一步'**
  String get scaleStep3Desc;

  /// No description provided for @scaleStep4Title.
  ///
  /// In zh, this message translates to:
  /// **'校准完成'**
  String get scaleStep4Title;

  /// No description provided for @scaleStep4Desc.
  ///
  /// In zh, this message translates to:
  /// **'标定数据已下发，待设备提示音结束后，请将参考物从桶仓内拿开。'**
  String get scaleStep4Desc;

  /// No description provided for @invalidWeightError.
  ///
  /// In zh, this message translates to:
  /// **'请输入合法的重量数值 (大于 0g)'**
  String get invalidWeightError;

  /// No description provided for @scalePrepareBeepTip.
  ///
  /// In zh, this message translates to:
  /// **'设备进入准备状态后会发出间隔约 1 秒的「滴—滴—」提示音，如未听到可点击重新下发。'**
  String get scalePrepareBeepTip;

  /// No description provided for @scaleFinishBeepTip.
  ///
  /// In zh, this message translates to:
  /// **'设备收到标定数据后会发出间隔约 1 秒的「滴—滴—」提示音，提示音结束后即可拿开参考物。如未听到可点击重新下发。'**
  String get scaleFinishBeepTip;

  /// No description provided for @scaleResendCommand.
  ///
  /// In zh, this message translates to:
  /// **'没听到？重新下发'**
  String get scaleResendCommand;

  /// No description provided for @scaleResendSuccess.
  ///
  /// In zh, this message translates to:
  /// **'指令已重新下发，请留意设备提示音'**
  String get scaleResendSuccess;

  /// No description provided for @scaleCurrentWeightLabel.
  ///
  /// In zh, this message translates to:
  /// **'当前输入参考物重量：{weight}g'**
  String scaleCurrentWeightLabel(Object weight);

  /// No description provided for @scaleRemoveObjectTip.
  ///
  /// In zh, this message translates to:
  /// **'请务必在提示音结束后拿开参考物'**
  String get scaleRemoveObjectTip;

  /// No description provided for @todayFeedTimes.
  ///
  /// In zh, this message translates to:
  /// **'今日进食 {times} 次'**
  String todayFeedTimes(Object times);

  /// No description provided for @feederModeFaceAi.
  ///
  /// In zh, this message translates to:
  /// **'识别模式'**
  String get feederModeFaceAi;

  /// No description provided for @feederModeInfrared.
  ///
  /// In zh, this message translates to:
  /// **'感应模式'**
  String get feederModeInfrared;

  /// No description provided for @feederModeTimerOpen.
  ///
  /// In zh, this message translates to:
  /// **'定时+敞开'**
  String get feederModeTimerOpen;

  /// No description provided for @feederModeOpen.
  ///
  /// In zh, this message translates to:
  /// **'敞开模式'**
  String get feederModeOpen;

  /// No description provided for @pushRod.
  ///
  /// In zh, this message translates to:
  /// **'推拉杆'**
  String get pushRod;

  /// No description provided for @pushedOut.
  ///
  /// In zh, this message translates to:
  /// **'已推出'**
  String get pushedOut;

  /// No description provided for @retracted.
  ///
  /// In zh, this message translates to:
  /// **'已收回'**
  String get retracted;

  /// No description provided for @manualPushOnlyInOpenMode.
  ///
  /// In zh, this message translates to:
  /// **'仅敞开模式下支持手动推拉'**
  String get manualPushOnlyInOpenMode;

  /// No description provided for @childLockProtection.
  ///
  /// In zh, this message translates to:
  /// **'童锁保护'**
  String get childLockProtection;

  /// No description provided for @childLockSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'开启后物理按键锁定，防止误触'**
  String get childLockSubtitle;

  /// No description provided for @timerModeNoticeTitle.
  ///
  /// In zh, this message translates to:
  /// **'定时模式提示'**
  String get timerModeNoticeTitle;

  /// No description provided for @timerModeNoticeContent.
  ///
  /// In zh, this message translates to:
  /// **'定时仅在敞开模式下生效，开启定时将同时为您开启敞开模式，是否继续？'**
  String get timerModeNoticeContent;

  /// No description provided for @agreeAndEnable.
  ///
  /// In zh, this message translates to:
  /// **'同意并开启'**
  String get agreeAndEnable;

  /// No description provided for @timerOpenModeEnabled.
  ///
  /// In zh, this message translates to:
  /// **'已开启定时与敞开模式'**
  String get timerOpenModeEnabled;

  /// No description provided for @videoSettings.
  ///
  /// In zh, this message translates to:
  /// **'画面设置'**
  String get videoSettings;

  /// No description provided for @videoFlip.
  ///
  /// In zh, this message translates to:
  /// **'画面翻转'**
  String get videoFlip;

  /// No description provided for @motionDetection.
  ///
  /// In zh, this message translates to:
  /// **'移动侦测'**
  String get motionDetection;

  /// No description provided for @deviceEvents.
  ///
  /// In zh, this message translates to:
  /// **'设备事件'**
  String get deviceEvents;

  /// No description provided for @eventViewAll.
  ///
  /// In zh, this message translates to:
  /// **'查看全部'**
  String get eventViewAll;

  /// No description provided for @eventLoading.
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get eventLoading;

  /// No description provided for @eventToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get eventToday;

  /// No description provided for @eventFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get eventFilterAll;

  /// No description provided for @eventFilterRecognized.
  ///
  /// In zh, this message translates to:
  /// **'已识别'**
  String get eventFilterRecognized;

  /// No description provided for @eventRecognizedBadge.
  ///
  /// In zh, this message translates to:
  /// **'已识别'**
  String get eventRecognizedBadge;

  /// No description provided for @eventUnrecognizedBadge.
  ///
  /// In zh, this message translates to:
  /// **'未识别'**
  String get eventUnrecognizedBadge;

  /// No description provided for @eventTypeMotion.
  ///
  /// In zh, this message translates to:
  /// **'移动侦测'**
  String get eventTypeMotion;

  /// No description provided for @eventTypeRolling.
  ///
  /// In zh, this message translates to:
  /// **'抓拍事件'**
  String get eventTypeRolling;

  /// No description provided for @eventTypeSnapshot.
  ///
  /// In zh, this message translates to:
  /// **'设备抓拍'**
  String get eventTypeSnapshot;

  /// No description provided for @eventTypeVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频片段'**
  String get eventTypeVideo;

  /// No description provided for @eventEmptyToday.
  ///
  /// In zh, this message translates to:
  /// **'今日暂无设备事件'**
  String get eventEmptyToday;

  /// No description provided for @eventEmptyDate.
  ///
  /// In zh, this message translates to:
  /// **'当日暂无设备事件'**
  String get eventEmptyDate;

  /// No description provided for @eventEmptyRecognized.
  ///
  /// In zh, this message translates to:
  /// **'当日暂无已识别事件'**
  String get eventEmptyRecognized;

  /// No description provided for @eventEmptySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'识别模式下触发抓拍或录制的画面将显示在这里'**
  String get eventEmptySubtitle;

  /// No description provided for @eventAllShown.
  ///
  /// In zh, this message translates to:
  /// **'已显示当日全部事件'**
  String get eventAllShown;

  /// No description provided for @eventRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get eventRetry;

  /// No description provided for @eventPlayFailed.
  ///
  /// In zh, this message translates to:
  /// **'视频播放失败，请重试'**
  String get eventPlayFailed;

  /// No description provided for @eventUrlExpired.
  ///
  /// In zh, this message translates to:
  /// **'画面链接已失效，请下拉刷新后重试'**
  String get eventUrlExpired;

  /// No description provided for @selectEventDate.
  ///
  /// In zh, this message translates to:
  /// **'选择事件日期'**
  String get selectEventDate;

  /// No description provided for @fullscreen.
  ///
  /// In zh, this message translates to:
  /// **'全屏'**
  String get fullscreen;

  /// No description provided for @exitFullscreen.
  ///
  /// In zh, this message translates to:
  /// **'退出全屏'**
  String get exitFullscreen;

  /// No description provided for @setMotionDetectionFailed.
  ///
  /// In zh, this message translates to:
  /// **'设置移动侦测失败'**
  String get setMotionDetectionFailed;

  /// No description provided for @timeWatermark.
  ///
  /// In zh, this message translates to:
  /// **'时间水印'**
  String get timeWatermark;

  /// No description provided for @timerModeLabel.
  ///
  /// In zh, this message translates to:
  /// **'定时模式'**
  String get timerModeLabel;

  /// No description provided for @timerEnabledHint.
  ///
  /// In zh, this message translates to:
  /// **'已开启 · 点击配置时间段'**
  String get timerEnabledHint;

  /// No description provided for @timerOnlyOpenMode.
  ///
  /// In zh, this message translates to:
  /// **'仅在敞开模式下生效'**
  String get timerOnlyOpenMode;

  /// No description provided for @feedingTimerRange.
  ///
  /// In zh, this message translates to:
  /// **'定时出粮时间段'**
  String get feedingTimerRange;

  /// No description provided for @timerRangeDisplay.
  ///
  /// In zh, this message translates to:
  /// **'{start} 至 {end}'**
  String timerRangeDisplay(Object start, Object end);

  /// No description provided for @playOnDevice.
  ///
  /// In zh, this message translates to:
  /// **'设备播放'**
  String get playOnDevice;

  /// No description provided for @pausePlay.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get pausePlay;

  /// No description provided for @resumePlay.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get resumePlay;

  /// No description provided for @devicePlaying.
  ///
  /// In zh, this message translates to:
  /// **'设备播放中'**
  String get devicePlaying;

  /// No description provided for @devicePaused.
  ///
  /// In zh, this message translates to:
  /// **'设备已暂停'**
  String get devicePaused;

  /// No description provided for @audioNotSyncedYet.
  ///
  /// In zh, this message translates to:
  /// **'录音尚未同步至设备，暂无法播放'**
  String get audioNotSyncedYet;

  /// No description provided for @devicePlayFailed.
  ///
  /// In zh, this message translates to:
  /// **'设备播放指令下发失败'**
  String get devicePlayFailed;

  /// No description provided for @devicePlaySent.
  ///
  /// In zh, this message translates to:
  /// **'已下发至设备播放'**
  String get devicePlaySent;

  /// No description provided for @intercom.
  ///
  /// In zh, this message translates to:
  /// **'对讲'**
  String get intercom;

  /// No description provided for @holdToTalk.
  ///
  /// In zh, this message translates to:
  /// **'按住说话'**
  String get holdToTalk;

  /// No description provided for @releaseToEndTalk.
  ///
  /// In zh, this message translates to:
  /// **'正在对讲，松开结束'**
  String get releaseToEndTalk;

  /// No description provided for @holdToTalkHint.
  ///
  /// In zh, this message translates to:
  /// **'请按住按钮说话，松开自动结束'**
  String get holdToTalkHint;

  /// No description provided for @micPermissionGrantedHoldToTalk.
  ///
  /// In zh, this message translates to:
  /// **'麦克风权限已开启，请重新按住说话'**
  String get micPermissionGrantedHoldToTalk;

  /// No description provided for @intercomStartFailed.
  ///
  /// In zh, this message translates to:
  /// **'开启对讲失败，请重试'**
  String get intercomStartFailed;

  /// No description provided for @deviceVolume.
  ///
  /// In zh, this message translates to:
  /// **'设备音量'**
  String get deviceVolume;

  /// No description provided for @setVolumeFailed.
  ///
  /// In zh, this message translates to:
  /// **'设置设备音量失败'**
  String get setVolumeFailed;

  /// No description provided for @callRecording.
  ///
  /// In zh, this message translates to:
  /// **'呼唤录音'**
  String get callRecording;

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

  /// No description provided for @deleteRecording.
  ///
  /// In zh, this message translates to:
  /// **'删除录音'**
  String get deleteRecording;

  /// No description provided for @deleteRecordingConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除「{name}」吗？删除指令将同步下发至喂食器。'**
  String deleteRecordingConfirm(Object name);

  /// No description provided for @deleteSubmittedSyncing.
  ///
  /// In zh, this message translates to:
  /// **'已提交删除，正在同步设备'**
  String get deleteSubmittedSyncing;

  /// No description provided for @recordNewAudio.
  ///
  /// In zh, this message translates to:
  /// **'录制新录音'**
  String get recordNewAudio;

  /// No description provided for @noRecording.
  ///
  /// In zh, this message translates to:
  /// **'暂无呼唤录音'**
  String get noRecording;

  /// No description provided for @noRecordingSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'录制 1-30 秒语音并同步到喂食器，出粮时呼唤宠物'**
  String get noRecordingSubtitle;

  /// No description provided for @unnamedRecording.
  ///
  /// In zh, this message translates to:
  /// **'未命名录音'**
  String get unnamedRecording;

  /// No description provided for @syncing.
  ///
  /// In zh, this message translates to:
  /// **'同步中'**
  String get syncing;

  /// No description provided for @synced.
  ///
  /// In zh, this message translates to:
  /// **'已同步'**
  String get synced;

  /// No description provided for @syncFailed.
  ///
  /// In zh, this message translates to:
  /// **'同步失败'**
  String get syncFailed;

  /// No description provided for @audioUploadFailed.
  ///
  /// In zh, this message translates to:
  /// **'音频上传失败，未返回有效的素材编号'**
  String get audioUploadFailed;

  /// No description provided for @audioPlayFailed.
  ///
  /// In zh, this message translates to:
  /// **'音频播放失败，请稍后重试'**
  String get audioPlayFailed;

  /// No description provided for @switchModeFailed.
  ///
  /// In zh, this message translates to:
  /// **'切换模式失败，请检查设备在线状态'**
  String get switchModeFailed;

  /// No description provided for @enableTimerFailed.
  ///
  /// In zh, this message translates to:
  /// **'开启定时模式失败，请检查设备在线状态'**
  String get enableTimerFailed;

  /// No description provided for @disableTimerFailed.
  ///
  /// In zh, this message translates to:
  /// **'关闭定时模式失败'**
  String get disableTimerFailed;

  /// No description provided for @controlRodFailed.
  ///
  /// In zh, this message translates to:
  /// **'控制推杆失败'**
  String get controlRodFailed;

  /// No description provided for @setChildLockFailed.
  ///
  /// In zh, this message translates to:
  /// **'设置童锁失败'**
  String get setChildLockFailed;

  /// No description provided for @setWatermarkFailed.
  ///
  /// In zh, this message translates to:
  /// **'设置时间水印失败'**
  String get setWatermarkFailed;

  /// No description provided for @setFlipFailed.
  ///
  /// In zh, this message translates to:
  /// **'设置画面翻转失败'**
  String get setFlipFailed;

  /// No description provided for @setTimerRangeFailed.
  ///
  /// In zh, this message translates to:
  /// **'设置定时时间段失败'**
  String get setTimerRangeFailed;

  /// No description provided for @clearTimerFailed.
  ///
  /// In zh, this message translates to:
  /// **'清空定时失败'**
  String get clearTimerFailed;

  /// No description provided for @liveParamFailed.
  ///
  /// In zh, this message translates to:
  /// **'视频加载失败'**
  String get liveParamFailed;

  /// No description provided for @workModeHelpTitle.
  ///
  /// In zh, this message translates to:
  /// **'工作模式说明'**
  String get workModeHelpTitle;

  /// No description provided for @openModeHelp.
  ///
  /// In zh, this message translates to:
  /// **'仅该模式下支持在控制页手动切换推拉杆的推出与收回。'**
  String get openModeHelp;

  /// No description provided for @infraredModeHelp.
  ///
  /// In zh, this message translates to:
  /// **'感应到宠物靠近时自动推出，离开后自动收回；该模式下不支持手动推拉。'**
  String get infraredModeHelp;

  /// No description provided for @faceAiModeHelp.
  ///
  /// In zh, this message translates to:
  /// **'摄像头识别到目标宠物靠近时自动推出，离开后自动收回；该模式下不支持手动推拉。'**
  String get faceAiModeHelp;

  /// No description provided for @timerModeHelp.
  ///
  /// In zh, this message translates to:
  /// **'定时模式（设置页配置）'**
  String get timerModeHelp;

  /// No description provided for @timerModeHelpDesc.
  ///
  /// In zh, this message translates to:
  /// **'需在敞开模式下执行；到达设定时间段自动推出，结束时自动收回。'**
  String get timerModeHelpDesc;

  /// No description provided for @timerBadge.
  ///
  /// In zh, this message translates to:
  /// **'定时 {range}'**
  String timerBadge(Object range);

  /// No description provided for @timerEnabled.
  ///
  /// In zh, this message translates to:
  /// **'定时已开'**
  String get timerEnabled;

  /// No description provided for @noTimerPlan.
  ///
  /// In zh, this message translates to:
  /// **'暂无定时计划，点击右上角图标添加'**
  String get noTimerPlan;

  /// No description provided for @timerDesc.
  ///
  /// In zh, this message translates to:
  /// **'到达时间推出推杆，结束时自动收回'**
  String get timerDesc;

  /// No description provided for @selectFeedStartTime.
  ///
  /// In zh, this message translates to:
  /// **'选择出粮开始时间'**
  String get selectFeedStartTime;

  /// No description provided for @selectFeedEndTime.
  ///
  /// In zh, this message translates to:
  /// **'选择出粮闭合时间'**
  String get selectFeedEndTime;

  /// No description provided for @recordingNameAuto.
  ///
  /// In zh, this message translates to:
  /// **'呼唤录音{index}'**
  String recordingNameAuto(Object index);

  /// No description provided for @grantMicPermission.
  ///
  /// In zh, this message translates to:
  /// **'请先授予麦克风权限'**
  String get grantMicPermission;

  /// No description provided for @recordingTooShort.
  ///
  /// In zh, this message translates to:
  /// **'录音时长不能少于 1 秒'**
  String get recordingTooShort;

  /// No description provided for @recordingReachedLimit.
  ///
  /// In zh, this message translates to:
  /// **'已达到最长 30 秒，自动停止录音'**
  String get recordingReachedLimit;

  /// No description provided for @previewFailed.
  ///
  /// In zh, this message translates to:
  /// **'本地试听失败'**
  String get previewFailed;

  /// No description provided for @recordFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先录制 1-30 秒的语音'**
  String get recordFirst;

  /// No description provided for @enterRecordingName.
  ///
  /// In zh, this message translates to:
  /// **'请输入录音名称'**
  String get enterRecordingName;

  /// No description provided for @uploadedSyncing.
  ///
  /// In zh, this message translates to:
  /// **'已上传，正在同步至设备'**
  String get uploadedSyncing;

  /// No description provided for @recordCallVoice.
  ///
  /// In zh, this message translates to:
  /// **'录制呼唤语音'**
  String get recordCallVoice;

  /// No description provided for @recordingInProgress.
  ///
  /// In zh, this message translates to:
  /// **'正在录音，点击下方按钮结束'**
  String get recordingInProgress;

  /// No description provided for @recordingDone.
  ///
  /// In zh, this message translates to:
  /// **'录制完成，可试听或重新录制'**
  String get recordingDone;

  /// No description provided for @recordingHint.
  ///
  /// In zh, this message translates to:
  /// **'支持 1-30 秒语音，点击麦克风开始'**
  String get recordingHint;

  /// No description provided for @stopRecording.
  ///
  /// In zh, this message translates to:
  /// **'结束录音'**
  String get stopRecording;

  /// No description provided for @rerecord.
  ///
  /// In zh, this message translates to:
  /// **'重新录制'**
  String get rerecord;

  /// No description provided for @startRecording.
  ///
  /// In zh, this message translates to:
  /// **'开始录音'**
  String get startRecording;

  /// No description provided for @recordingName.
  ///
  /// In zh, this message translates to:
  /// **'录音名称'**
  String get recordingName;

  /// No description provided for @uploadAndSync.
  ///
  /// In zh, this message translates to:
  /// **'上传并同步到设备'**
  String get uploadAndSync;

  /// No description provided for @videoConnectFailed.
  ///
  /// In zh, this message translates to:
  /// **'视频连接失败'**
  String get videoConnectFailed;

  /// No description provided for @liveFetchFailed.
  ///
  /// In zh, this message translates to:
  /// **'视频加载失败'**
  String get liveFetchFailed;

  /// No description provided for @tapRetry.
  ///
  /// In zh, this message translates to:
  /// **'{tip}，点击重试'**
  String tapRetry(Object tip);

  /// No description provided for @muted.
  ///
  /// In zh, this message translates to:
  /// **'已静音'**
  String get muted;

  /// No description provided for @sound.
  ///
  /// In zh, this message translates to:
  /// **'声音'**
  String get sound;

  /// No description provided for @screenshot.
  ///
  /// In zh, this message translates to:
  /// **'截图'**
  String get screenshot;

  /// No description provided for @grantAlbumPermission.
  ///
  /// In zh, this message translates to:
  /// **'请先授予相册权限以保存截图'**
  String get grantAlbumPermission;

  /// No description provided for @screenshotTimeout.
  ///
  /// In zh, this message translates to:
  /// **'截图超时，请重试'**
  String get screenshotTimeout;

  /// No description provided for @screenshotFailed.
  ///
  /// In zh, this message translates to:
  /// **'截图失败，请稍后重试'**
  String get screenshotFailed;

  /// No description provided for @screenshotFailedCode.
  ///
  /// In zh, this message translates to:
  /// **'截图失败 ({code})'**
  String screenshotFailedCode(Object code);

  /// No description provided for @screenshotSaved.
  ///
  /// In zh, this message translates to:
  /// **'截图已保存到系统相册'**
  String get screenshotSaved;

  /// No description provided for @saveAlbumFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存相册失败，请检查权限'**
  String get saveAlbumFailed;

  /// No description provided for @petDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除宠物'**
  String get petDeleted;

  /// No description provided for @petSexFemale.
  ///
  /// In zh, this message translates to:
  /// **'雌性'**
  String get petSexFemale;

  /// No description provided for @petSexMale.
  ///
  /// In zh, this message translates to:
  /// **'雄性'**
  String get petSexMale;

  /// No description provided for @petSexNeuteredFemale.
  ///
  /// In zh, this message translates to:
  /// **'已绝育雌性'**
  String get petSexNeuteredFemale;

  /// No description provided for @petSexNeuteredMale.
  ///
  /// In zh, this message translates to:
  /// **'已绝育雄性'**
  String get petSexNeuteredMale;

  /// No description provided for @activenessLow.
  ///
  /// In zh, this message translates to:
  /// **'不活跃'**
  String get activenessLow;

  /// No description provided for @activenessNormal.
  ///
  /// In zh, this message translates to:
  /// **'正常'**
  String get activenessNormal;

  /// No description provided for @activenessHigh.
  ///
  /// In zh, this message translates to:
  /// **'非常活跃'**
  String get activenessHigh;

  /// No description provided for @ageUnderMonth.
  ///
  /// In zh, this message translates to:
  /// **'不到1个月'**
  String get ageUnderMonth;

  /// No description provided for @ageMonths.
  ///
  /// In zh, this message translates to:
  /// **'{months} 个月'**
  String ageMonths(Object months);

  /// No description provided for @ageYearsMonths.
  ///
  /// In zh, this message translates to:
  /// **'{years} 岁 {months} 个月'**
  String ageYearsMonths(Object months, Object years);

  /// No description provided for @ageYears.
  ///
  /// In zh, this message translates to:
  /// **'{years} 岁'**
  String ageYears(Object years);

  /// No description provided for @deletePet.
  ///
  /// In zh, this message translates to:
  /// **'删除宠物'**
  String get deletePet;

  /// No description provided for @deletePetConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除“{name}”的资料吗？此操作无法撤销。'**
  String deletePetConfirm(Object name);

  /// No description provided for @petArchive.
  ///
  /// In zh, this message translates to:
  /// **'宠物档案'**
  String get petArchive;

  /// No description provided for @noPetEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无宠物资料，点击右上角添加'**
  String get noPetEmpty;

  /// No description provided for @addPet.
  ///
  /// In zh, this message translates to:
  /// **'添加宠物'**
  String get addPet;

  /// No description provided for @petBreedWeight.
  ///
  /// In zh, this message translates to:
  /// **'品种: {breed} · 体重: {weight}kg'**
  String petBreedWeight(Object breed, Object weight);

  /// No description provided for @petAgeActiveness.
  ///
  /// In zh, this message translates to:
  /// **'年龄: {age} · 活跃度: {activeness}'**
  String petAgeActiveness(Object activeness, Object age);

  /// No description provided for @aiPhotosTooManyHint.
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，建议保留 {count} 张清晰侧/背面照以保证识别速度'**
  String aiPhotosTooManyHint(Object count);

  /// No description provided for @maxPhotosHint.
  ///
  /// In zh, this message translates to:
  /// **'最多只能上传 {count} 张宠物照片'**
  String maxPhotosHint(Object count);

  /// No description provided for @editPet.
  ///
  /// In zh, this message translates to:
  /// **'编辑宠物'**
  String get editPet;

  /// No description provided for @aiAvatarHint.
  ///
  /// In zh, this message translates to:
  /// **'建议上传清晰正面照（含头和前肢），便于识别'**
  String get aiAvatarHint;

  /// No description provided for @avatarHint.
  ///
  /// In zh, this message translates to:
  /// **'建议上传宠物清晰正面照（含头和前肢）'**
  String get avatarHint;

  /// No description provided for @frontAvatarSlot.
  ///
  /// In zh, this message translates to:
  /// **'正面/头像'**
  String get frontAvatarSlot;

  /// No description provided for @frontAvatarBadge.
  ///
  /// In zh, this message translates to:
  /// **'正面·头像'**
  String get frontAvatarBadge;

  /// No description provided for @frontAvatarTag.
  ///
  /// In zh, this message translates to:
  /// **'正面头像'**
  String get frontAvatarTag;

  /// No description provided for @uploadLeftSidePhoto.
  ///
  /// In zh, this message translates to:
  /// **'上传{pet}左侧身照'**
  String uploadLeftSidePhoto(Object pet);

  /// No description provided for @uploadRightSidePhoto.
  ///
  /// In zh, this message translates to:
  /// **'上传{pet}右侧身照'**
  String uploadRightSidePhoto(Object pet);

  /// No description provided for @uploadBackPhoto.
  ///
  /// In zh, this message translates to:
  /// **'上传{pet}背面全身照'**
  String uploadBackPhoto(Object pet);

  /// No description provided for @guideTipLeftSide.
  ///
  /// In zh, this message translates to:
  /// **'宠物朝左站立，完整拍出左侧全身轮廓'**
  String get guideTipLeftSide;

  /// No description provided for @guideTipRightSide.
  ///
  /// In zh, this message translates to:
  /// **'宠物朝右站立，完整拍出右侧全身轮廓'**
  String get guideTipRightSide;

  /// No description provided for @guideTipBackPose.
  ///
  /// In zh, this message translates to:
  /// **'从正后方略高角度拍摄，完整拍出背部毛色与尾部'**
  String get guideTipBackPose;

  /// No description provided for @cat.
  ///
  /// In zh, this message translates to:
  /// **'猫咪'**
  String get cat;

  /// No description provided for @dog.
  ///
  /// In zh, this message translates to:
  /// **'狗狗'**
  String get dog;

  /// No description provided for @nameLabel.
  ///
  /// In zh, this message translates to:
  /// **'名字'**
  String get nameLabel;

  /// No description provided for @enterPetName.
  ///
  /// In zh, this message translates to:
  /// **'请输入宠物名字'**
  String get enterPetName;

  /// No description provided for @breed.
  ///
  /// In zh, this message translates to:
  /// **'品种'**
  String get breed;

  /// No description provided for @selectBreed.
  ///
  /// In zh, this message translates to:
  /// **'请选择品种'**
  String get selectBreed;

  /// No description provided for @weightKgLabel.
  ///
  /// In zh, this message translates to:
  /// **'体重 (kg)'**
  String get weightKgLabel;

  /// No description provided for @weightExample.
  ///
  /// In zh, this message translates to:
  /// **'例如：4.5'**
  String get weightExample;

  /// No description provided for @birthday.
  ///
  /// In zh, this message translates to:
  /// **'生日'**
  String get birthday;

  /// No description provided for @selectBirthday.
  ///
  /// In zh, this message translates to:
  /// **'请选择生日'**
  String get selectBirthday;

  /// No description provided for @selectBirthDate.
  ///
  /// In zh, this message translates to:
  /// **'选择宠物出生日期'**
  String get selectBirthDate;

  /// No description provided for @gender.
  ///
  /// In zh, this message translates to:
  /// **'性别'**
  String get gender;

  /// No description provided for @activenessLabel.
  ///
  /// In zh, this message translates to:
  /// **'活跃程度'**
  String get activenessLabel;

  /// No description provided for @remarkInfo.
  ///
  /// In zh, this message translates to:
  /// **'备注信息'**
  String get remarkInfo;

  /// No description provided for @remarkHint.
  ///
  /// In zh, this message translates to:
  /// **'选填，如饮食习惯、过敏史等'**
  String get remarkHint;

  /// No description provided for @boundDevices.
  ///
  /// In zh, this message translates to:
  /// **'绑定设备'**
  String get boundDevices;

  /// No description provided for @selectDevice.
  ///
  /// In zh, this message translates to:
  /// **'选择设备'**
  String get selectDevice;

  /// No description provided for @modifyBinding.
  ///
  /// In zh, this message translates to:
  /// **'修改绑定'**
  String get modifyBinding;

  /// No description provided for @noBoundDevice.
  ///
  /// In zh, this message translates to:
  /// **'暂未绑定智能设备，点击选择'**
  String get noBoundDevice;

  /// No description provided for @pendingSave.
  ///
  /// In zh, this message translates to:
  /// **'待保存'**
  String get pendingSave;

  /// No description provided for @primaryDevice.
  ///
  /// In zh, this message translates to:
  /// **'主设备'**
  String get primaryDevice;

  /// No description provided for @defaultPet.
  ///
  /// In zh, this message translates to:
  /// **'默认宠物'**
  String get defaultPet;

  /// No description provided for @boundOn.
  ///
  /// In zh, this message translates to:
  /// **'绑定于 {date}'**
  String boundOn(Object date);

  /// No description provided for @deviceIdCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制设备 ID'**
  String get deviceIdCopied;

  /// No description provided for @selectBoundDevices.
  ///
  /// In zh, this message translates to:
  /// **'选择绑定设备（可多选）'**
  String get selectBoundDevices;

  /// No description provided for @multiDeviceSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'可同时关联多台智能设备'**
  String get multiDeviceSubtitle;

  /// No description provided for @noBindableDevice.
  ///
  /// In zh, this message translates to:
  /// **'暂无可绑定的智能设备'**
  String get noBindableDevice;

  /// No description provided for @confirmNoBind.
  ///
  /// In zh, this message translates to:
  /// **'确定（暂不绑定）'**
  String get confirmNoBind;

  /// No description provided for @confirmSelectedDevices.
  ///
  /// In zh, this message translates to:
  /// **'确定（已选 {count} 台）'**
  String confirmSelectedDevices(Object count);

  /// No description provided for @aiTrimPhotosHint.
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，建议将下方照片精简至 3 张以提升识别速度'**
  String get aiTrimPhotosHint;

  /// No description provided for @aiCompletePhotosHint.
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，建议补齐正面头像与 3 张侧/背面全身照'**
  String get aiCompletePhotosHint;

  /// No description provided for @photoCountNotice.
  ///
  /// In zh, this message translates to:
  /// **'照片数量提示'**
  String get photoCountNotice;

  /// No description provided for @photoOverLimitContent.
  ///
  /// In zh, this message translates to:
  /// **'当前已绑定喂食器，宠物照片超过 3 张可能增加设备识别耗时。建议精简为 3 张清晰的左/右侧身及背面全身照，是否先去调整？'**
  String get photoOverLimitContent;

  /// No description provided for @saveAnyway.
  ///
  /// In zh, this message translates to:
  /// **'仍要保存'**
  String get saveAnyway;

  /// No description provided for @goTrim.
  ///
  /// In zh, this message translates to:
  /// **'去精简'**
  String get goTrim;

  /// No description provided for @photoSupplementNotice.
  ///
  /// In zh, this message translates to:
  /// **'照片补充提示'**
  String get photoSupplementNotice;

  /// No description provided for @missingBothHint.
  ///
  /// In zh, this message translates to:
  /// **'当前已绑定喂食器，未上传正面头像和侧/背面全身照将影响设备识别效果，是否先去补充？'**
  String get missingBothHint;

  /// No description provided for @missingAvatarHint.
  ///
  /// In zh, this message translates to:
  /// **'当前已绑定喂食器，未上传宠物档案头像（建议上传清晰正面照），将影响设备识别效果，是否先去补充？'**
  String get missingAvatarHint;

  /// No description provided for @missingPhotoHint.
  ///
  /// In zh, this message translates to:
  /// **'当前已绑定喂食器，未上传侧/背面全身照将影响设备识别效果，是否先去补充？'**
  String get missingPhotoHint;

  /// No description provided for @uploadLater.
  ///
  /// In zh, this message translates to:
  /// **'稍后再传'**
  String get uploadLater;

  /// No description provided for @goUpload.
  ///
  /// In zh, this message translates to:
  /// **'去上传'**
  String get goUpload;

  /// No description provided for @uploadingImage.
  ///
  /// In zh, this message translates to:
  /// **'图片正在上传，请稍候'**
  String get uploadingImage;

  /// No description provided for @enterPetNickname.
  ///
  /// In zh, this message translates to:
  /// **'请输入宠物昵称'**
  String get enterPetNickname;

  /// No description provided for @selectPetBreed.
  ///
  /// In zh, this message translates to:
  /// **'请选择宠物品种'**
  String get selectPetBreed;

  /// No description provided for @saveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败'**
  String get saveFailed;

  /// No description provided for @selectDogBreed.
  ///
  /// In zh, this message translates to:
  /// **'选择狗狗品种'**
  String get selectDogBreed;

  /// No description provided for @selectCatBreed.
  ///
  /// In zh, this message translates to:
  /// **'选择猫咪品种'**
  String get selectCatBreed;

  /// No description provided for @searchBreed.
  ///
  /// In zh, this message translates to:
  /// **'搜索品种名称或首字母'**
  String get searchBreed;

  /// No description provided for @noBreedFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到匹配品种'**
  String get noBreedFound;

  /// No description provided for @petAvatar.
  ///
  /// In zh, this message translates to:
  /// **'宠物头像'**
  String get petAvatar;

  /// No description provided for @deletePhoto.
  ///
  /// In zh, this message translates to:
  /// **'删除照片'**
  String get deletePhoto;

  /// No description provided for @replaceAvatar.
  ///
  /// In zh, this message translates to:
  /// **'更换头像'**
  String get replaceAvatar;

  /// No description provided for @uploadFrontAvatar.
  ///
  /// In zh, this message translates to:
  /// **'上传{pet}正面头像'**
  String uploadFrontAvatar(Object pet);

  /// No description provided for @uploadSidePhoto.
  ///
  /// In zh, this message translates to:
  /// **'上传{pet}侧身 / 全身照'**
  String uploadSidePhoto(Object pet);

  /// No description provided for @aiAvatarSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'清晰的正面照（含头和前肢）有助于喂食器更准确地识别宠物'**
  String get aiAvatarSubtitle;

  /// No description provided for @avatarSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'建议使用清晰的正面照（含头和前肢），方便展示与区分宠物档案'**
  String get avatarSubtitle;

  /// No description provided for @aiPhotoSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'建议上传左、右侧身及背面全身照（搭配正面头像共 4 张），识别更准确'**
  String get aiPhotoSubtitle;

  /// No description provided for @photoSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'建议补充左、右侧身等清晰全身照，完整记录毛色花纹与体型'**
  String get photoSubtitle;

  /// No description provided for @guideTipFront.
  ///
  /// In zh, this message translates to:
  /// **'正面平视，完整拍出头部与前肢'**
  String get guideTipFront;

  /// No description provided for @guideTipLight.
  ///
  /// In zh, this message translates to:
  /// **'光线充足自然，单只宠物入镜'**
  String get guideTipLight;

  /// No description provided for @guideTipDistance.
  ///
  /// In zh, this message translates to:
  /// **'适当拉开距离，完整拍出侧身或背面全身'**
  String get guideTipDistance;

  /// No description provided for @guideTipSidePose.
  ///
  /// In zh, this message translates to:
  /// **'推荐左、右侧身及背面清晰站姿，主体居中'**
  String get guideTipSidePose;

  /// No description provided for @guideTipBadBacklight.
  ///
  /// In zh, this message translates to:
  /// **'逆光过暗、画面模糊或背影遮挡'**
  String get guideTipBadBacklight;

  /// No description provided for @guideTipBadMulti.
  ///
  /// In zh, this message translates to:
  /// **'多只宠物同框，主体不够突出'**
  String get guideTipBadMulti;

  /// No description provided for @guideTipBadCloseup.
  ///
  /// In zh, this message translates to:
  /// **'仅拍局部特写或身体被遮挡'**
  String get guideTipBadCloseup;

  /// No description provided for @guideTipBadMultiBlur.
  ///
  /// In zh, this message translates to:
  /// **'多只宠物同框、画面模糊或反光'**
  String get guideTipBadMultiBlur;

  /// No description provided for @suggestComposition.
  ///
  /// In zh, this message translates to:
  /// **'建议构图'**
  String get suggestComposition;

  /// No description provided for @avoidTips.
  ///
  /// In zh, this message translates to:
  /// **'尽量避免'**
  String get avoidTips;

  /// No description provided for @leftSidePhoto.
  ///
  /// In zh, this message translates to:
  /// **'左侧身照'**
  String get leftSidePhoto;

  /// No description provided for @rightSidePhoto.
  ///
  /// In zh, this message translates to:
  /// **'右侧身照'**
  String get rightSidePhoto;

  /// No description provided for @addMorePhoto.
  ///
  /// In zh, this message translates to:
  /// **'补充照片'**
  String get addMorePhoto;

  /// No description provided for @petPhotos.
  ///
  /// In zh, this message translates to:
  /// **'宠物照片'**
  String get petPhotos;

  /// No description provided for @shootingGuide.
  ///
  /// In zh, this message translates to:
  /// **'拍摄建议'**
  String get shootingGuide;

  /// No description provided for @leftSideFull.
  ///
  /// In zh, this message translates to:
  /// **'左侧身全身'**
  String get leftSideFull;

  /// No description provided for @rightSideFull.
  ///
  /// In zh, this message translates to:
  /// **'右侧身全身'**
  String get rightSideFull;

  /// No description provided for @backPhoto.
  ///
  /// In zh, this message translates to:
  /// **'背面照'**
  String get backPhoto;

  /// No description provided for @backFull.
  ///
  /// In zh, this message translates to:
  /// **'背面全身'**
  String get backFull;

  /// No description provided for @frontFull.
  ///
  /// In zh, this message translates to:
  /// **'正面全身'**
  String get frontFull;

  /// No description provided for @aiOverLimitHint.
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，当前照片过多可能影响识别速度，建议保留 1 张正面头像 + {count} 张清晰侧/背面全身照'**
  String aiOverLimitHint(Object count);

  /// No description provided for @aiPhotoHint.
  ///
  /// In zh, this message translates to:
  /// **'已关联喂食器，建议上传 {count} 张清晰多角度照（含正面头像 + 左/右侧身 + 背面，单宠入镜）：'**
  String aiPhotoHint(Object count);

  /// No description provided for @defaultPhotoHint.
  ///
  /// In zh, this message translates to:
  /// **'建议上传正面头像与清晰侧/背面全身照，完整记录毛色与体型（含头像最多 {count} 张）：'**
  String defaultPhotoHint(Object count);

  /// No description provided for @photoFull.
  ///
  /// In zh, this message translates to:
  /// **'已传满 {count} 张，点击照片可放大预览或删除'**
  String photoFull(Object count);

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

  /// No description provided for @healthStats.
  ///
  /// In zh, this message translates to:
  /// **'健康统计'**
  String get healthStats;

  /// No description provided for @noStatsDevice.
  ///
  /// In zh, this message translates to:
  /// **'暂无可统计的智能设备'**
  String get noStatsDevice;

  /// No description provided for @noStatsDeviceSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'绑定猫砂盆或喂食器后，即可查看日/周/月/年使用趋势'**
  String get noStatsDeviceSubtitle;

  /// No description provided for @goAddDevice.
  ///
  /// In zh, this message translates to:
  /// **'去添加设备'**
  String get goAddDevice;

  /// No description provided for @latestWeight.
  ///
  /// In zh, this message translates to:
  /// **'最新体重'**
  String get latestWeight;

  /// No description provided for @totalFeedAmount.
  ///
  /// In zh, this message translates to:
  /// **'进食总量'**
  String get totalFeedAmount;

  /// No description provided for @feedCount.
  ///
  /// In zh, this message translates to:
  /// **'进食次数'**
  String get feedCount;

  /// No description provided for @attributedFeed.
  ///
  /// In zh, this message translates to:
  /// **'已归属宠物 {grams}g'**
  String attributedFeed(Object grams);

  /// No description provided for @unattributedFeed.
  ///
  /// In zh, this message translates to:
  /// **'未归属 {grams}g'**
  String unattributedFeed(Object grams);

  /// No description provided for @todayHourlyDistribution.
  ///
  /// In zh, this message translates to:
  /// **'今日分时段分布'**
  String get todayHourlyDistribution;

  /// No description provided for @periodTrend.
  ///
  /// In zh, this message translates to:
  /// **'{period}趋势统计'**
  String periodTrend(Object period);

  /// No description provided for @feedAmount.
  ///
  /// In zh, this message translates to:
  /// **'进食量'**
  String get feedAmount;

  /// No description provided for @countLabel.
  ///
  /// In zh, this message translates to:
  /// **'次数'**
  String get countLabel;

  /// No description provided for @hourlyOnlyToday.
  ///
  /// In zh, this message translates to:
  /// **'仅支持查看今日 24 小时分布，历史日期展示当日汇总'**
  String get hourlyOnlyToday;

  /// No description provided for @flat.
  ///
  /// In zh, this message translates to:
  /// **'持平'**
  String get flat;

  /// No description provided for @noTrendData.
  ///
  /// In zh, this message translates to:
  /// **'当前周期暂无趋势数据'**
  String get noTrendData;

  /// No description provided for @periodDay.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In zh, this message translates to:
  /// **'周'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In zh, this message translates to:
  /// **'月'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In zh, this message translates to:
  /// **'年'**
  String get periodYear;

  /// No description provided for @baselinePrevDay.
  ///
  /// In zh, this message translates to:
  /// **'较昨日'**
  String get baselinePrevDay;

  /// No description provided for @baselinePrevWeekAvg.
  ///
  /// In zh, this message translates to:
  /// **'较上周日均'**
  String get baselinePrevWeekAvg;

  /// No description provided for @baselinePrevWeek.
  ///
  /// In zh, this message translates to:
  /// **'较上周'**
  String get baselinePrevWeek;

  /// No description provided for @baselinePrevMonthAvg.
  ///
  /// In zh, this message translates to:
  /// **'较上月日均'**
  String get baselinePrevMonthAvg;

  /// No description provided for @baselinePrevMonth.
  ///
  /// In zh, this message translates to:
  /// **'较上月'**
  String get baselinePrevMonth;

  /// No description provided for @baselinePrevYear.
  ///
  /// In zh, this message translates to:
  /// **'较去年'**
  String get baselinePrevYear;

  /// No description provided for @baselinePrevPeriod.
  ///
  /// In zh, this message translates to:
  /// **'较上期'**
  String get baselinePrevPeriod;

  /// No description provided for @yearFormat.
  ///
  /// In zh, this message translates to:
  /// **'{year} 年'**
  String yearFormat(Object year);

  /// No description provided for @yearMonthFormat.
  ///
  /// In zh, this message translates to:
  /// **'{year}年{month}月'**
  String yearMonthFormat(Object month, Object year);

  /// No description provided for @monthFormat.
  ///
  /// In zh, this message translates to:
  /// **'{month}月'**
  String monthFormat(Object month);

  /// No description provided for @selectDate.
  ///
  /// In zh, this message translates to:
  /// **'选择日期'**
  String get selectDate;

  /// No description provided for @selectWeek.
  ///
  /// In zh, this message translates to:
  /// **'选择自然周'**
  String get selectWeek;

  /// No description provided for @selectMonth.
  ///
  /// In zh, this message translates to:
  /// **'选择月份'**
  String get selectMonth;

  /// No description provided for @selectYear.
  ///
  /// In zh, this message translates to:
  /// **'选择年份'**
  String get selectYear;

  /// No description provided for @thisYear.
  ///
  /// In zh, this message translates to:
  /// **'今年'**
  String get thisYear;

  /// No description provided for @thisMonth.
  ///
  /// In zh, this message translates to:
  /// **'本月'**
  String get thisMonth;

  /// No description provided for @today.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get today;

  /// No description provided for @weekdaySun.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get weekdaySun;

  /// No description provided for @weekdayMon.
  ///
  /// In zh, this message translates to:
  /// **'一'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In zh, this message translates to:
  /// **'二'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In zh, this message translates to:
  /// **'三'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In zh, this message translates to:
  /// **'四'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In zh, this message translates to:
  /// **'五'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In zh, this message translates to:
  /// **'六'**
  String get weekdaySat;

  /// No description provided for @switchDevice.
  ///
  /// In zh, this message translates to:
  /// **'切换设备'**
  String get switchDevice;

  /// No description provided for @totalDevices.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 台'**
  String totalDevices(Object count);

  /// No description provided for @allDevicesCount.
  ///
  /// In zh, this message translates to:
  /// **'全部 ({count})'**
  String allDevicesCount(Object count);

  /// No description provided for @litterBoxFilter.
  ///
  /// In zh, this message translates to:
  /// **'猫砂盆 ({count})'**
  String litterBoxFilter(Object count);

  /// No description provided for @feederFilter.
  ///
  /// In zh, this message translates to:
  /// **'喂食器 ({count})'**
  String feederFilter(Object count);

  /// No description provided for @smartDevice.
  ///
  /// In zh, this message translates to:
  /// **'智能设备'**
  String get smartDevice;

  /// No description provided for @smartFeeder.
  ///
  /// In zh, this message translates to:
  /// **'智能喂食器'**
  String get smartFeeder;

  /// No description provided for @smartLitterBox.
  ///
  /// In zh, this message translates to:
  /// **'智能猫砂盆'**
  String get smartLitterBox;

  /// No description provided for @current.
  ///
  /// In zh, this message translates to:
  /// **'当前'**
  String get current;

  /// No description provided for @feedbackKindGeneral.
  ///
  /// In zh, this message translates to:
  /// **'使用反馈'**
  String get feedbackKindGeneral;

  /// No description provided for @feedbackKindDevice.
  ///
  /// In zh, this message translates to:
  /// **'设备问题'**
  String get feedbackKindDevice;

  /// No description provided for @feedbackStatusPending.
  ///
  /// In zh, this message translates to:
  /// **'待处理'**
  String get feedbackStatusPending;

  /// No description provided for @feedbackStatusProcessing.
  ///
  /// In zh, this message translates to:
  /// **'处理中'**
  String get feedbackStatusProcessing;

  /// No description provided for @feedbackStatusResolved.
  ///
  /// In zh, this message translates to:
  /// **'已解决'**
  String get feedbackStatusResolved;

  /// No description provided for @feedbackStatusClosed.
  ///
  /// In zh, this message translates to:
  /// **'已关闭'**
  String get feedbackStatusClosed;

  /// No description provided for @feedbackDetailFailed.
  ///
  /// In zh, this message translates to:
  /// **'未获取到反馈详情'**
  String get feedbackDetailFailed;

  /// No description provided for @selectProblemDevice.
  ///
  /// In zh, this message translates to:
  /// **'选择问题设备'**
  String get selectProblemDevice;

  /// No description provided for @notSelect.
  ///
  /// In zh, this message translates to:
  /// **'暂不选择'**
  String get notSelect;

  /// No description provided for @noDeviceAvailable.
  ///
  /// In zh, this message translates to:
  /// **'当前暂无已绑定设备'**
  String get noDeviceAvailable;

  /// No description provided for @enterFeedbackTitle.
  ///
  /// In zh, this message translates to:
  /// **'请输入问题标题'**
  String get enterFeedbackTitle;

  /// No description provided for @enterFeedbackDesc.
  ///
  /// In zh, this message translates to:
  /// **'请填写详细描述'**
  String get enterFeedbackDesc;

  /// No description provided for @feedbackSubmitted.
  ///
  /// In zh, this message translates to:
  /// **'提交成功，感谢您的反馈'**
  String get feedbackSubmitted;

  /// No description provided for @deviceFeedbackHint.
  ///
  /// In zh, this message translates to:
  /// **'请描述设备出现的异常现象、发生时间或操作步骤，便于我们快速排查'**
  String get deviceFeedbackHint;

  /// No description provided for @generalFeedbackHint.
  ///
  /// In zh, this message translates to:
  /// **'请详细描述您遇到的问题或改进建议，帮助我们不断优化体验'**
  String get generalFeedbackHint;

  /// No description provided for @feedbackRecords.
  ///
  /// In zh, this message translates to:
  /// **'反馈记录'**
  String get feedbackRecords;

  /// No description provided for @feedbackType.
  ///
  /// In zh, this message translates to:
  /// **'反馈类型'**
  String get feedbackType;

  /// No description provided for @relatedDevice.
  ///
  /// In zh, this message translates to:
  /// **'关联设备'**
  String get relatedDevice;

  /// No description provided for @feedbackContent.
  ///
  /// In zh, this message translates to:
  /// **'反馈内容'**
  String get feedbackContent;

  /// No description provided for @feedbackTitleHint.
  ///
  /// In zh, this message translates to:
  /// **'一句话概括您的问题或建议'**
  String get feedbackTitleHint;

  /// No description provided for @feedbackImages.
  ///
  /// In zh, this message translates to:
  /// **'问题截图 / 照片'**
  String get feedbackImages;

  /// No description provided for @addImage.
  ///
  /// In zh, this message translates to:
  /// **'添加图片'**
  String get addImage;

  /// No description provided for @submitFeedback.
  ///
  /// In zh, this message translates to:
  /// **'提交反馈'**
  String get submitFeedback;

  /// No description provided for @noFeedback.
  ///
  /// In zh, this message translates to:
  /// **'暂无反馈记录'**
  String get noFeedback;

  /// No description provided for @noFeedbackSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'使用过程中有任何问题或建议，欢迎随时告诉我们'**
  String get noFeedbackSubtitle;

  /// No description provided for @goSubmitFeedback.
  ///
  /// In zh, this message translates to:
  /// **'去提交反馈'**
  String get goSubmitFeedback;

  /// No description provided for @noFeedbackStatus.
  ///
  /// In zh, this message translates to:
  /// **'当前暂无“{status}”状态的反馈'**
  String noFeedbackStatus(Object status);

  /// No description provided for @continueLoadMore.
  ///
  /// In zh, this message translates to:
  /// **'继续加载更多'**
  String get continueLoadMore;

  /// No description provided for @viewAll.
  ///
  /// In zh, this message translates to:
  /// **'查看全部'**
  String get viewAll;

  /// No description provided for @allRecordsShown.
  ///
  /// In zh, this message translates to:
  /// **'已显示全部记录'**
  String get allRecordsShown;

  /// No description provided for @untitledFeedback.
  ///
  /// In zh, this message translates to:
  /// **'无标题反馈'**
  String get untitledFeedback;

  /// No description provided for @replied.
  ///
  /// In zh, this message translates to:
  /// **'已回复'**
  String get replied;

  /// No description provided for @feedbackDetail.
  ///
  /// In zh, this message translates to:
  /// **'反馈详情'**
  String get feedbackDetail;

  /// No description provided for @feedbackNotFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到该反馈记录'**
  String get feedbackNotFound;

  /// No description provided for @feedbackReply.
  ///
  /// In zh, this message translates to:
  /// **'反馈回复'**
  String get feedbackReply;

  /// No description provided for @emptyReplyResolved.
  ///
  /// In zh, this message translates to:
  /// **'该反馈已处理完成。'**
  String get emptyReplyResolved;

  /// No description provided for @emptyReplyClosed.
  ///
  /// In zh, this message translates to:
  /// **'该反馈已关闭。'**
  String get emptyReplyClosed;

  /// No description provided for @emptyReplyProcessing.
  ///
  /// In zh, this message translates to:
  /// **'工作人员正在跟进处理中，请耐心等待。'**
  String get emptyReplyProcessing;

  /// No description provided for @emptyReplyPending.
  ///
  /// In zh, this message translates to:
  /// **'我们已收到您的反馈，将尽快为您核实处理。'**
  String get emptyReplyPending;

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

  /// No description provided for @petCountLabel.
  ///
  /// In zh, this message translates to:
  /// **'{count} 只宠物'**
  String petCountLabel(Object count);

  /// No description provided for @notAdded.
  ///
  /// In zh, this message translates to:
  /// **'未添加'**
  String get notAdded;

  /// No description provided for @simplifiedChinese.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get simplifiedChinese;

  /// No description provided for @english.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @accountNotAvailable.
  ///
  /// In zh, this message translates to:
  /// **'未获取到当前账号'**
  String get accountNotAvailable;

  /// No description provided for @logoutConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要退出当前账号吗？'**
  String get logoutConfirm;

  /// No description provided for @avatarUploadError.
  ///
  /// In zh, this message translates to:
  /// **'头像上传返回数据异常'**
  String get avatarUploadError;

  /// No description provided for @sendCodeFailed.
  ///
  /// In zh, this message translates to:
  /// **'发送验证码失败'**
  String get sendCodeFailed;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In zh, this message translates to:
  /// **'注销后账号数据将永久删除且无法恢复。我们将向 {account} 发送验证码以确认操作。'**
  String deleteAccountConfirm(Object account);

  /// No description provided for @confirmDeleteAccount.
  ///
  /// In zh, this message translates to:
  /// **'确认注销'**
  String get confirmDeleteAccount;

  /// No description provided for @aboutUsIntro.
  ///
  /// In zh, this message translates to:
  /// **'我们是一家专注于智能宠物产品设计与创新的公司，致力于通过前沿科技提升宠物及其主人的生活质量。我们的产品线涵盖宠物健康监测设备、智能喂食器、自动猫砂盆、宠物可穿戴设备等，旨在为全球宠物家庭提供便捷、舒适与安心的体验。'**
  String get aboutUsIntro;

  /// No description provided for @aboutUsMissionTitle.
  ///
  /// In zh, this message translates to:
  /// **'我们的使命'**
  String get aboutUsMissionTitle;

  /// No description provided for @aboutUsMissionDesc.
  ///
  /// In zh, this message translates to:
  /// **'我们相信，利用先进的 AI 技术可以为宠物和主人创造更加和谐的共居环境。我们的产品能够实时分析宠物的行为和健康状况，帮助主人尽早发现异常并及时采取措施。从根据区域气候定制的空调宠舍，到个性化的宠物护理方案，我们努力让科技成为连接宠物与家庭的桥梁。'**
  String get aboutUsMissionDesc;

  /// No description provided for @aboutUsWhyTitle.
  ///
  /// In zh, this message translates to:
  /// **'为什么选择我们？'**
  String get aboutUsWhyTitle;

  /// No description provided for @aboutUsFeature1Title.
  ///
  /// In zh, this message translates to:
  /// **'全品类产品线'**
  String get aboutUsFeature1Title;

  /// No description provided for @aboutUsFeature1Desc.
  ///
  /// In zh, this message translates to:
  /// **'我们的产品覆盖宠物生活的方方面面，包括饮食、健康、清洁与娱乐。例如，我们的智能喂食器可以在定时定量喂食的同时监测饮食习惯；自动猫砂盆可分析排泄数据并提供早期健康预警。'**
  String get aboutUsFeature1Desc;

  /// No description provided for @aboutUsFeature2Title.
  ///
  /// In zh, this message translates to:
  /// **'立足全球，贴近本地'**
  String get aboutUsFeature2Title;

  /// No description provided for @aboutUsFeature2Desc.
  ///
  /// In zh, this message translates to:
  /// **'服务超过 40 个国家和地区，我们根据不同市场的需求定制产品。无论是针对泰国的极高美学设计，还是全球首款宠物智能手机（PetPhone）等创新功能，我们都确保方案能引起全球用户的共鸣。'**
  String get aboutUsFeature2Desc;

  /// No description provided for @aboutUsFeature3Title.
  ///
  /// In zh, this message translates to:
  /// **'持续创新'**
  String get aboutUsFeature3Title;

  /// No description provided for @aboutUsFeature3Desc.
  ///
  /// In zh, this message translates to:
  /// **'我们融合人工智能、机器学习和云技术，重新定义宠物护理标准。我们的目标是让养宠变得更智能、更轻松、更有趣。'**
  String get aboutUsFeature3Desc;

  /// No description provided for @aboutUsFutureTitle.
  ///
  /// In zh, this message translates to:
  /// **'与我们携手共创未来'**
  String get aboutUsFutureTitle;

  /// No description provided for @aboutUsFutureDesc.
  ///
  /// In zh, this message translates to:
  /// **'随着对智能宠物产品需求的不断增长，预计到 2028 年全球市场规模将达到 107.3 亿美元，我们已准备好引领这一变革性行业。让我们携手共进，为宠物和它们的家庭创造更美好的未来！'**
  String get aboutUsFutureDesc;

  /// No description provided for @aboutUsContact1.
  ///
  /// In zh, this message translates to:
  /// **'如果您对我们的产品或服务有任何疑问，请随时与我们联系。期待与您的合作！'**
  String get aboutUsContact1;

  /// No description provided for @aboutUsContact2.
  ///
  /// In zh, this message translates to:
  /// **'如果您有任何问题或建议，欢迎随时联系我们：'**
  String get aboutUsContact2;

  /// No description provided for @aboutUsEmailLabel.
  ///
  /// In zh, this message translates to:
  /// **'电子邮箱: '**
  String get aboutUsEmailLabel;

  /// No description provided for @aboutUsWebsiteLabel.
  ///
  /// In zh, this message translates to:
  /// **'官方网站: '**
  String get aboutUsWebsiteLabel;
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
