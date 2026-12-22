// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class SZh extends S {
  SZh([String locale = 'zh']) : super(locale);

  @override
  String get login => '登录';

  @override
  String get register => '去注册';

  @override
  String get createAccount => '创建账号';

  @override
  String get forgotPassword => '忘记密码';

  @override
  String get phoneLogin => '手机号';

  @override
  String get emailLogin => '邮箱';

  @override
  String get emailHint => '请输入账号/邮箱/手机号';

  @override
  String get passwordHint => '请输入密码';

  @override
  String get newPasswordHint => '设置新密码';

  @override
  String get confirmPasswordHint => '确认密码';

  @override
  String get enterCode => '请输入验证码';

  @override
  String get sendCode => '获取验证码';

  @override
  String get emptyAccountOrPassword => '请填写完整信息';

  @override
  String get invalidAccountFormat => '账号格式不正确';

  @override
  String get passwordMismatch => '两次输入的密码不一致';

  @override
  String get resetPasswordSuccess => '密码重置成功，请重新登录';

  @override
  String get hasAccountGoLogin => '已有账号？去登录';

  @override
  String get rememberPasswordGoLogin => '想起密码？去登录';

  @override
  String get tokenParseError => '登录凭证解析失败，请重试';

  @override
  String get selectCountry => '选择国家/地区';

  @override
  String get accountPasswordNotEmpty => '账号或密码不能为空';

  @override
  String get accountNotEmpty => '账号不能为空';

  @override
  String get agreePrefix => '我已阅读并同意';

  @override
  String get userAgreement => '《用户协议》';

  @override
  String get andText => '和';

  @override
  String get privacyPolicy => '《隐私政策》';

  @override
  String get privacySheetTitle => '服务协议与隐私政策';

  @override
  String get privacyWelcome => '欢迎来到 FULLX PET！\n\n在使用我们的服务前，请仔细阅读并同意';

  @override
  String get privacySuffix => '。我们将严格保护您的个人信息安全。';

  @override
  String get userAgreementTitle => '用户协议';

  @override
  String get privacyPolicyTitle => '隐私政策';

  @override
  String get disagree => '不同意';

  @override
  String get agreeAndContinue => '同意并继续';

  @override
  String get confirm => '确认';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get done => '完成';

  @override
  String get nextStep => '下一步';

  @override
  String get close => '关闭';

  @override
  String get retry => '重试';

  @override
  String get reload => '重新加载';

  @override
  String get copy => '复制';

  @override
  String get copySuccess => '复制成功';

  @override
  String get clear => '清空';

  @override
  String get stop => '停止';

  @override
  String get preview => '试听';

  @override
  String get loadMore => '加载更多';

  @override
  String get loading => '加载中...';

  @override
  String get notSet => '未设置';

  @override
  String get unknown => '未知';

  @override
  String get all => '全部';

  @override
  String get optional => '选填';

  @override
  String get iUnderstand => '我知道了';

  @override
  String get chooseFromGallery => '从相册选择';

  @override
  String get takePhoto => '拍照';

  @override
  String get operationSuccess => '操作成功';

  @override
  String get operationFailed => '操作失败';

  @override
  String get savingPleaseWait => '正在保存，请稍候';

  @override
  String get webViewDefaultTitle => '网页链接';

  @override
  String get webViewLoadFailed => '页面加载失败，请检查网络';

  @override
  String get imageLoadFailed => '图片加载失败';

  @override
  String get imageUploadFailed => '图片上传失败，请稍后重试';

  @override
  String get homeInfoFailed => '未找到有效的家庭信息';

  @override
  String get serverFormatError => '服务端返回格式异常，请稍后重试';

  @override
  String get networkError => '网络连接失败，请检查网络设置';

  @override
  String get networkTimeout => '网络连接超时，请稍后重试';

  @override
  String get sessionExpired => '登录已过期，请重新登录';

  @override
  String get noPermission => '暂无权限访问';

  @override
  String serverError(Object code) {
    return '服务器开小差了 ($code)';
  }

  @override
  String get networkUnavailable => '网络未连接，请检查网络设置';

  @override
  String get requestCancelled => '请求已取消';

  @override
  String get networkRequestFailed => '网络请求异常，请稍后重试';

  @override
  String get dataParseError => '数据解析异常';

  @override
  String get unknownError => '未知错误';

  @override
  String get requestFailed => '请求失败';

  @override
  String get timesUnit => '次';

  @override
  String get secondsUnit => '秒';

  @override
  String get minutesUnit => '分钟';

  @override
  String get minuteUnit => '分';

  @override
  String get gramUnit => 'g';

  @override
  String get kgUnit => 'kg';

  @override
  String get am => '上午';

  @override
  String get pm => '下午';

  @override
  String get tabDevice => '设备';

  @override
  String get tabUsage => '统计';

  @override
  String get tabUser => '用户';

  @override
  String get wifiConfigTitle => '配置设备网络';

  @override
  String get selectWifiTitle => '选择设备的 Wi-Fi';

  @override
  String get wifiConfigDesc => '请选择 Wi-Fi 网络并输入密码。';

  @override
  String get wifiPasswordHint => '请输入 Wi-Fi 密码';

  @override
  String get searchingLabel => '搜索设备';

  @override
  String get startConfig => '开始配网';

  @override
  String get configProgress => '正在配网中...';

  @override
  String get configStep1 => '正在向设备下发网络信息';

  @override
  String get configStep2 => '设备正在连接路由器';

  @override
  String get configStep3 => '正在向云端注册设备';

  @override
  String get configSuccess => '设备添加成功！';

  @override
  String get autoSearching => '正在自动搜索可用设备...';

  @override
  String get noDeviceFoundDesc => '当前未连接设备，请点击下方进行连接。';

  @override
  String get searchingAvailable => '正在搜索可用设备';

  @override
  String get basicNetworkConfig => '基础与网络配置';

  @override
  String get wifiInfo => 'Wi-Fi 信息';

  @override
  String get wifiInfoTitle => 'Wi-Fi 信息';

  @override
  String get networkGood => '设备当前 Wi-Fi 网络连接良好';

  @override
  String get networkUnstable => '设备当前 Wi-Fi 信号较弱或网络不稳定';

  @override
  String get wlanName => 'Wi-Fi 名称 (SSID)';

  @override
  String get wlanStrength => '信号强度 (RSSI)';

  @override
  String get ipAddress => 'IP 地址';

  @override
  String get macAddress => 'MAC 地址';

  @override
  String get resetWifi => '重置 Wi-Fi';

  @override
  String get resetWifiSuccess => '重置 Wi-Fi 指令已发送，设备即将重启配网模式';

  @override
  String get resetWifiFailed => '重置网络指令发送失败';

  @override
  String get networkParamsReset => '网络参数与重置';

  @override
  String get wifiName => 'Wi-Fi 名称';

  @override
  String get signalStrength => '信号强度';

  @override
  String get networkChannel => '网络信道';

  @override
  String get hardwareAddress => '硬件地址';

  @override
  String get resetDeviceNetwork => '重置设备网络';

  @override
  String get resetNetworkConfirm => '重置后设备将断开当前 Wi-Fi 并进入重新配网状态，确认继续？';

  @override
  String get confirmReset => '确认重置';

  @override
  String get bleDisconnected => '设备蓝牙连接已断开，请确认设备已通电并靠近手机';

  @override
  String get bleTurnedOff => '手机蓝牙已关闭，请开启蓝牙后重试';

  @override
  String get reconnectFailed => '重连失败，请确认设备已开机并靠近手机';

  @override
  String get bluetoothPermissionDenied => '未获取蓝牙权限';

  @override
  String get enableBluetooth => '请确保已开启蓝牙';

  @override
  String get scanFailed => '扫描失败';

  @override
  String get wifiOrPasswordEmpty => 'Wi-Fi 或密码不能为空';

  @override
  String get cloudConfigFailed => '获取云端配置失败';

  @override
  String get bindTimeout => '绑定设备超时或失败，请重试';

  @override
  String get bindNoProductId => '未匹配到有效的产品ID，无法绑定设备';

  @override
  String get bindFailed => '绑定设备失败，请重试';

  @override
  String get wifiPasswordError => 'Wi-Fi 密码错误，请核对后重新输入';

  @override
  String get networkInterrupted => '网络连接中断';

  @override
  String get provisionErrorOrTimeout => '配网异常或超时';

  @override
  String get deviceHelpStep1 => '确认设备已接通电源并处于开机状态';

  @override
  String get deviceHelpStep2 => '按设备说明书操作，确认设备已进入配网模式';

  @override
  String get deviceHelpStep3 => '确认手机蓝牙已开启，并将手机靠近设备 1 米内';

  @override
  String get wifiApNotFound => '未找到该 Wi-Fi，请检查网络名称或确认路由器已开启';

  @override
  String get wifiWeakSignal => '当前 Wi-Fi 信号过弱，请将设备移近路由器后重试';

  @override
  String get wifiConnectFailed => '设备连接路由器失败，请检查路由器网络或 DHCP 设置';

  @override
  String get deviceNoResponse => '设备未响应，请确认设备已通电并处于配网模式';

  @override
  String get routerConnectTimeout => '设备连接路由器超时，请检查 Wi-Fi 信号及密码后重试';

  @override
  String get refreshWifi => '刷新';

  @override
  String get scanningNearbyWifi => '获取中...';

  @override
  String get bleDisconnectedHint => '连接已断开，点击下方按钮将自动重连';

  @override
  String get cantFindDevice => '找不到设备？';

  @override
  String get rescan => '重新扫描';

  @override
  String discoveredNearbyDevices(Object count) {
    return '已发现 $count 台附近设备，点击添加';
  }

  @override
  String discoveredDevicesRescan(Object count) {
    return '已发现 $count 台设备，点击上方重新扫描';
  }

  @override
  String get scanStoppedRescan => '扫描已停止，点击上方重新扫描';

  @override
  String get enableBluetoothPermission => '请开启手机蓝牙并授予蓝牙权限后重试';

  @override
  String get powerOnDeviceNearby => '请将设备通电并靠近手机';

  @override
  String get noNearbyDevice => '暂未发现附近设备';

  @override
  String get redetect => '重新检测';

  @override
  String get searchProvisionSettings => '搜索与配网设置';

  @override
  String get filterUnknownDevices => '过滤未知设备';

  @override
  String get filterUnknownSubtitle => '隐藏没有名称的蓝牙设备';

  @override
  String get autoFetchWifi => '自动获取周围 Wi-Fi';

  @override
  String get autoFetchWifiSubtitle => '关闭后不向设备下发扫描指令，配网时将自动读取手机当前连接的 Wi-Fi';

  @override
  String get preciseFilter => '精确过滤';

  @override
  String get filterHint => '多个名称用逗号隔开，如: FULLXPET, junvine';

  @override
  String get saveAndRescan => '保存并重新搜索';

  @override
  String get abortProvisionTitle => '中断配网？';

  @override
  String get abortProvisionContent => '正在为设备配置网络，现在退出将中断本次配网流程。';

  @override
  String get continueProvision => '继续配网';

  @override
  String get confirmExit => '确定退出';

  @override
  String get backToReselect => '返回重新选择';

  @override
  String get reconnectingDevice => '正在重连设备...';

  @override
  String get connectingDevice => '正在连接设备...';

  @override
  String get tapToReconnect => '点击重连设备';

  @override
  String get reconfigure => '重新配置';

  @override
  String get selectEnterWifiPassword => '选择并输入家庭 Wi-Fi 密码';

  @override
  String get switchWifi => '切换';

  @override
  String get autoFilledPassword => '已自动填充上次保存的密码';

  @override
  String get rememberWifiPassword => '记住此 Wi-Fi 密码';

  @override
  String get enterWifiNamePassword => '请输入 Wi-Fi 名称和密码';

  @override
  String get keepPhoneNearDevice => '请保持手机靠近设备';

  @override
  String get addSuccess => '添加成功';

  @override
  String get enterDevice => '进入设备';

  @override
  String provisionLogTitle(Object count) {
    return '配网原始日志（$count）';
  }

  @override
  String get bleCharacteristicNotFound => '未找到设备蓝牙通信通道，请重新配对';

  @override
  String get blePayloadTooLarge => '配网数据过长，超出蓝牙协议限制';

  @override
  String get logCopied => '已复制全部原始日志';

  @override
  String get emptyLogs => '暂无日志';

  @override
  String get selectNearbyWifi => '选择附近 Wi-Fi';

  @override
  String get myDevices => '我的设备';

  @override
  String get addDevice => '添加设备';

  @override
  String get online => '在线';

  @override
  String get offline => '离线';

  @override
  String get rename => '重命名';

  @override
  String get delete => '删除';

  @override
  String get renameDevice => '修改设备名称';

  @override
  String get deleteDevice => '删除设备';

  @override
  String deleteDeviceConfirm(Object name) {
    return '确定要删除设备 \"$name\" 吗？解绑后设备将无法在 App 中操控。';
  }

  @override
  String get deleteSuccess => '设备已成功解绑与删除';

  @override
  String get deleteFailed => '删除失败，请稍后重试';

  @override
  String get deleting => '正在删除...';

  @override
  String get enterNewDeviceName => '请输入新的设备名称';

  @override
  String get nameUpdated => '设备名称修改成功';

  @override
  String get renameFailed => '重命名失败';

  @override
  String get categoryAll => '全部';

  @override
  String get subProductAll => '全部型号';

  @override
  String get quickFilterTitle => '快速筛选设备分类';

  @override
  String get quickFilterSubtitle => '选择下方类目直达对应设备';

  @override
  String deviceUnit(Object count) {
    return '$count台';
  }

  @override
  String get noDeviceBoundEmpty => '暂未绑定智能设备，点击右上角 \"+\" 添加';

  @override
  String get useGuide => '使用指南';

  @override
  String get guideStep1 => '1. 确保设备已开启并连接网络';

  @override
  String get guideStep2 => '2. 点击右上角 + 按钮添加新设备';

  @override
  String get guideStep3 => '3. 点击设备卡片进入详情，可在设置中重命名或删除';

  @override
  String get guideStep4 => '4. 下拉列表可手动刷新设备状态';

  @override
  String get deviceUnsupportedTitle => '暂不支持该设备';

  @override
  String get deviceUnsupportedDesc => '当前版本暂不支持该型号设备，请升级 App 后重试';

  @override
  String get deviceSetting => '设备设置';

  @override
  String get firmwareVersion => '固件版本';

  @override
  String get serialNumber => '设备序列号';

  @override
  String get timezoneSetting => '时区设置';

  @override
  String get timeZoneTitle => '设备时区';

  @override
  String get searchTimezoneHint => '搜索时区 (例如: Asia/Shanghai)...';

  @override
  String useSystemTimezone(Object timezone) {
    return '使用手机当前系统时区 ($timezone)';
  }

  @override
  String get timezoneSetSuccess => '时区设置成功';

  @override
  String get modeAndParams => '模式与参数配置';

  @override
  String get moreTools => '更多工具与辅助';

  @override
  String get helpAndSupport => '使用帮助与支持';

  @override
  String get firmwareUpgrade => '固件升级';

  @override
  String get firmwareUpgrading => '固件升级中...';

  @override
  String get upgrading => '升级中';

  @override
  String get latestVersion => '最新';

  @override
  String get mcuFirmware => 'MCU 固件';

  @override
  String get moduleFirmware => '模组固件';

  @override
  String get deviceFirmware => '设备固件';

  @override
  String newVersionFound(Object version) {
    return '发现新版本 $version';
  }

  @override
  String newFirmwareFound(Object version) {
    return '检测到新版本 ($version)，是否立即升级？升级过程约需要 1~2 分钟。';
  }

  @override
  String get otaReleaseNoteFallback => '修复已知问题并优化设备运行稳定性。';

  @override
  String get updateContentLabel => '更新内容：';

  @override
  String get confirmUpgrade => '确认升级';

  @override
  String get upgradeDispatched => '升级指令已下发，正在检测升级状态...';

  @override
  String get upgradeSuccess => '固件升级完成！';

  @override
  String get upgradeTimeout => 'OTA 升级超时，请检查设备状态';

  @override
  String get noFirmwareToUpgrade => '没有要升级的固件';

  @override
  String get firmwareDispatchFailed => '下发固件升级失败';

  @override
  String get deviceOfflineError => '设备离线无法操作';

  @override
  String get deviceOffline => '设备离线';

  @override
  String get deviceOperatingError => '设备正在运行中，请稍后操作';

  @override
  String get actionIdle => '空闲中';

  @override
  String get actionAddLitter => '加砂';

  @override
  String get actionEmptyLitter => '清砂';

  @override
  String get actionResetting => '复位中';

  @override
  String get actionClean => '清理';

  @override
  String get actionSmooth => '抚平';

  @override
  String get actionDeodorize => '除臭';

  @override
  String get actionChildLock => '童锁';

  @override
  String get todayToilet => '今日如厕';

  @override
  String get averageDuration => '上次时长';

  @override
  String get autoMode => '自动\n模式';

  @override
  String get dndMode => '勿扰\n模式';

  @override
  String get timerMode => '定时\n模式';

  @override
  String get manualMode => '手动\n模式';

  @override
  String get modeTimerLabel => '定时模式';

  @override
  String get modeManualLabel => '手动模式';

  @override
  String get modeAutoLabel => '自动模式';

  @override
  String get autoModeDelay => '自动模式延时';

  @override
  String get dndTimeRange => '勿扰时间段';

  @override
  String get timerSchedule => '定时模式计划';

  @override
  String get noTimerRecord => '暂无定时任务记录';

  @override
  String get addTimer => '添加定时';

  @override
  String get selectExecutionTime => '选择执行时间';

  @override
  String get timerAlreadyExists => '该定时时间已存在';

  @override
  String get saveTimersSuccess => '定时任务已成功保存并同步至设备';

  @override
  String get saveTimersFailed => '定时任务保存失败，请检查设备状态';

  @override
  String get todayLogs => '今日运行动态';

  @override
  String get noLogs => '暂无相关动态';

  @override
  String get allLogsShown => '已显示今日全部动态';

  @override
  String catToiletLog(Object seconds) {
    return '猫咪本次如厕: $seconds秒';
  }

  @override
  String get catEntryLog => '猫咪进入';

  @override
  String todayTimesCount(Object times) {
    return '今日 $times 次';
  }

  @override
  String remainingLitter(Object weight) {
    return '余砂 $weight';
  }

  @override
  String wasteBinGrams(Object grams) {
    return '便仓 ${grams}g';
  }

  @override
  String get paused => '已暂停';

  @override
  String get running => '运行中';

  @override
  String dndPeriod(Object range) {
    return '勿扰时段: $range';
  }

  @override
  String autoDelayMinutesText(Object minutes) {
    return '自动延迟: $minutes分钟';
  }

  @override
  String timerCleanGroups(Object count) {
    return '定时清理: 已设$count组';
  }

  @override
  String get manualOnlyClean => '仅手动触发清理';

  @override
  String get buckleFastened => '卡扣已扣紧';

  @override
  String get buckleLoose => '卡扣未扣紧';

  @override
  String get buckleStatus => '卡扣状态';

  @override
  String get deodorizing => '净味中';

  @override
  String get workMode => '工作模式';

  @override
  String get deodorizeOn => '净味开';

  @override
  String get locked => '已锁定';

  @override
  String get plasmaDeodorizeMode => '等离子除臭模式';

  @override
  String get alwaysOnMode => '常开模式';

  @override
  String get cycleMode => '循环模式';

  @override
  String timerGroupsSet(Object count) {
    return '已设 $count 组';
  }

  @override
  String get litterLow => '偏少';

  @override
  String get litterHigh => '偏多';

  @override
  String get litterNormal => '适宜';

  @override
  String get deviceWeight => '设备重量';

  @override
  String get litterRemaining => '盆内余砂';

  @override
  String get wasteBin => '集便仓';

  @override
  String get plasmaWorkMode => '等离子工作模式';

  @override
  String get alwaysOnSubtitle => '开启后持续工作，直到手动关闭';

  @override
  String get cycleSubtitle => '运行指定时间后自动休眠，循环往复';

  @override
  String get fineTuneSeconds => '精细调节 (精确到秒)';

  @override
  String get runTime => '运行工作';

  @override
  String get restTime => '停歇休眠';

  @override
  String get shortCycleWarning => '单次启闭低于30秒可能会加速除臭模块损耗';

  @override
  String get weighingCalibration => '称重校准';

  @override
  String get scaleCalibrationTitle => '称重校准';

  @override
  String get scaleStep1Title => '称重校准准备';

  @override
  String get scaleStep1Desc =>
      '· 确保猫砂盆四周无任何遮挡与碰撞物\n· 确保猫砂盆平稳放置在坚硬平整的地面上\n· 点击下一步后，设备将进入校准准备状态';

  @override
  String get scaleStep2Title => '选择校准参考物';

  @override
  String get scaleStep2Desc =>
      '· 建议参考物重量在 1000g - 5000g 之间（仅作建议）\n· 请确保稍后放入的物品与输入重量基本一致，否则可能影响称重准确度';

  @override
  String get enterWeightInGrams => '请输入参考物重量 (单位: 克)';

  @override
  String get scaleStep3Title => '放入参考物';

  @override
  String get scaleStep3Desc =>
      '· 请将参考物平稳放入设备桶仓中央，避免触碰周边\n· 请再次确认放入物品与输入重量基本一致，放置稳固后再点击下一步';

  @override
  String get scaleStep4Title => '校准完成';

  @override
  String get scaleStep4Desc => '标定数据已下发，待设备提示音结束后，请将参考物从桶仓内拿开。';

  @override
  String get invalidWeightError => '请输入合法的重量数值 (大于 0g)';

  @override
  String get scalePrepareBeepTip =>
      '设备进入准备状态后会发出间隔约 1 秒的「滴—滴—」提示音，如未听到可点击重新下发。';

  @override
  String get scaleFinishBeepTip =>
      '设备收到标定数据后会发出间隔约 1 秒的「滴—滴—」提示音，提示音结束后即可拿开参考物。如未听到可点击重新下发。';

  @override
  String get scaleResendCommand => '没听到？重新下发';

  @override
  String get scaleResendSuccess => '指令已重新下发，请留意设备提示音';

  @override
  String scaleCurrentWeightLabel(Object weight) {
    return '当前输入参考物重量：${weight}g';
  }

  @override
  String get scaleRemoveObjectTip => '请务必在提示音结束后拿开参考物';

  @override
  String todayFeedTimes(Object times) {
    return '今日进食 $times 次';
  }

  @override
  String get feederModeFaceAi => '识别模式';

  @override
  String get feederModeInfrared => '感应模式';

  @override
  String get feederModeTimerOpen => '定时+敞开';

  @override
  String get feederModeOpen => '敞开模式';

  @override
  String get pushRod => '推拉杆';

  @override
  String get pushedOut => '已推出';

  @override
  String get retracted => '已收回';

  @override
  String get manualPushOnlyInOpenMode => '仅敞开模式下支持手动推拉';

  @override
  String get childLockProtection => '童锁保护';

  @override
  String get childLockSubtitle => '开启后物理按键锁定，防止误触';

  @override
  String get timerModeNoticeTitle => '定时模式提示';

  @override
  String get timerModeNoticeContent => '定时仅在敞开模式下生效，开启定时将同时为您开启敞开模式，是否继续？';

  @override
  String get agreeAndEnable => '同意并开启';

  @override
  String get timerOpenModeEnabled => '已开启定时与敞开模式';

  @override
  String get videoSettings => '画面设置';

  @override
  String get videoFlip => '画面翻转';

  @override
  String get motionDetection => '移动侦测';

  @override
  String get deviceEvents => '设备事件';

  @override
  String get eventViewAll => '查看全部';

  @override
  String get eventLoading => '加载中...';

  @override
  String get eventToday => '今天';

  @override
  String get eventFilterAll => '全部';

  @override
  String get eventFilterRecognized => '已识别';

  @override
  String get eventRecognizedBadge => '已识别';

  @override
  String get eventUnrecognizedBadge => '未识别';

  @override
  String get eventTypeMotion => '移动侦测';

  @override
  String get eventTypeRolling => '抓拍事件';

  @override
  String get eventTypeSnapshot => '设备抓拍';

  @override
  String get eventTypeVideo => '视频片段';

  @override
  String get eventEmptyToday => '今日暂无设备事件';

  @override
  String get eventEmptyDate => '当日暂无设备事件';

  @override
  String get eventEmptyRecognized => '当日暂无已识别事件';

  @override
  String get eventEmptySubtitle => '识别模式下触发抓拍或录制的画面将显示在这里';

  @override
  String get eventAllShown => '已显示当日全部事件';

  @override
  String get eventRetry => '重试';

  @override
  String get eventPlayFailed => '视频播放失败，请重试';

  @override
  String get eventUrlExpired => '画面链接已失效，请下拉刷新后重试';

  @override
  String get selectEventDate => '选择事件日期';

  @override
  String get fullscreen => '全屏';

  @override
  String get exitFullscreen => '退出全屏';

  @override
  String get setMotionDetectionFailed => '设置移动侦测失败';

  @override
  String get timeWatermark => '时间水印';

  @override
  String get timerModeLabel => '定时模式';

  @override
  String get timerEnabledHint => '已开启 · 点击配置时间段';

  @override
  String get timerOnlyOpenMode => '仅在敞开模式下生效';

  @override
  String get feedingTimerRange => '定时出粮时间段';

  @override
  String timerRangeDisplay(Object start, Object end) {
    return '$start 至 $end';
  }

  @override
  String get playOnDevice => '设备播放';

  @override
  String get pausePlay => '暂停';

  @override
  String get resumePlay => '继续';

  @override
  String get devicePlaying => '设备播放中';

  @override
  String get devicePaused => '设备已暂停';

  @override
  String get audioNotSyncedYet => '录音尚未同步至设备，暂无法播放';

  @override
  String get devicePlayFailed => '设备播放指令下发失败';

  @override
  String get devicePlaySent => '已下发至设备播放';

  @override
  String get intercom => '对讲';

  @override
  String get holdToTalk => '按住说话';

  @override
  String get releaseToEndTalk => '正在对讲，松开结束';

  @override
  String get holdToTalkHint => '请按住按钮说话，松开自动结束';

  @override
  String get micPermissionGrantedHoldToTalk => '麦克风权限已开启，请重新按住说话';

  @override
  String get intercomStartFailed => '开启对讲失败，请重试';

  @override
  String get deviceVolume => '设备音量';

  @override
  String get setVolumeFailed => '设置设备音量失败';

  @override
  String get callRecording => '呼唤录音';

  @override
  String get renameRecording => '修改录音名称';

  @override
  String get enterNewRecordingName => '请输入新名称';

  @override
  String get recordingRenamed => '名称已更新';

  @override
  String get deleteRecording => '删除录音';

  @override
  String deleteRecordingConfirm(Object name) {
    return '确定要删除「$name」吗？删除指令将同步下发至喂食器。';
  }

  @override
  String get deleteSubmittedSyncing => '已提交删除，正在同步设备';

  @override
  String get recordNewAudio => '录制新录音';

  @override
  String get noRecording => '暂无呼唤录音';

  @override
  String get noRecordingSubtitle => '录制 1-30 秒语音并同步到喂食器，出粮时呼唤宠物';

  @override
  String get unnamedRecording => '未命名录音';

  @override
  String get syncing => '同步中';

  @override
  String get synced => '已同步';

  @override
  String get syncFailed => '同步失败';

  @override
  String get audioUploadFailed => '音频上传失败，未返回有效的素材编号';

  @override
  String get audioPlayFailed => '音频播放失败，请稍后重试';

  @override
  String get switchModeFailed => '切换模式失败，请检查设备在线状态';

  @override
  String get enableTimerFailed => '开启定时模式失败，请检查设备在线状态';

  @override
  String get disableTimerFailed => '关闭定时模式失败';

  @override
  String get controlRodFailed => '控制推杆失败';

  @override
  String get setChildLockFailed => '设置童锁失败';

  @override
  String get setWatermarkFailed => '设置时间水印失败';

  @override
  String get setFlipFailed => '设置画面翻转失败';

  @override
  String get setTimerRangeFailed => '设置定时时间段失败';

  @override
  String get clearTimerFailed => '清空定时失败';

  @override
  String get liveParamFailed => '视频加载失败';

  @override
  String get workModeHelpTitle => '工作模式说明';

  @override
  String get openModeHelp => '仅该模式下支持在控制页手动切换推拉杆的推出与收回。';

  @override
  String get infraredModeHelp => '感应到宠物靠近时自动推出，离开后自动收回；该模式下不支持手动推拉。';

  @override
  String get faceAiModeHelp => '摄像头识别到目标宠物靠近时自动推出，离开后自动收回；该模式下不支持手动推拉。';

  @override
  String get timerModeHelp => '定时模式（设置页配置）';

  @override
  String get timerModeHelpDesc => '需在敞开模式下执行；到达设定时间段自动推出，结束时自动收回。';

  @override
  String timerBadge(Object range) {
    return '定时 $range';
  }

  @override
  String get timerEnabled => '定时已开';

  @override
  String get noTimerPlan => '暂无定时计划，点击右上角图标添加';

  @override
  String get timerDesc => '到达时间推出推杆，结束时自动收回';

  @override
  String get selectFeedStartTime => '选择出粮开始时间';

  @override
  String get selectFeedEndTime => '选择出粮闭合时间';

  @override
  String recordingNameAuto(Object index) {
    return '呼唤录音$index';
  }

  @override
  String get grantMicPermission => '请先授予麦克风权限';

  @override
  String get recordingTooShort => '录音时长不能少于 1 秒';

  @override
  String get recordingReachedLimit => '已达到最长 30 秒，自动停止录音';

  @override
  String get previewFailed => '本地试听失败';

  @override
  String get recordFirst => '请先录制 1-30 秒的语音';

  @override
  String get enterRecordingName => '请输入录音名称';

  @override
  String get uploadedSyncing => '已上传，正在同步至设备';

  @override
  String get recordCallVoice => '录制呼唤语音';

  @override
  String get recordingInProgress => '正在录音，点击下方按钮结束';

  @override
  String get recordingDone => '录制完成，可试听或重新录制';

  @override
  String get recordingHint => '支持 1-30 秒语音，点击麦克风开始';

  @override
  String get stopRecording => '结束录音';

  @override
  String get rerecord => '重新录制';

  @override
  String get startRecording => '开始录音';

  @override
  String get recordingName => '录音名称';

  @override
  String get uploadAndSync => '上传并同步到设备';

  @override
  String get videoConnectFailed => '视频连接失败';

  @override
  String get liveFetchFailed => '视频加载失败';

  @override
  String tapRetry(Object tip) {
    return '$tip，点击重试';
  }

  @override
  String get muted => '已静音';

  @override
  String get sound => '声音';

  @override
  String get screenshot => '截图';

  @override
  String get grantAlbumPermission => '请先授予相册权限以保存截图';

  @override
  String get screenshotTimeout => '截图超时，请重试';

  @override
  String get screenshotFailed => '截图失败，请稍后重试';

  @override
  String screenshotFailedCode(Object code) {
    return '截图失败 ($code)';
  }

  @override
  String get screenshotSaved => '截图已保存到系统相册';

  @override
  String get saveAlbumFailed => '保存相册失败，请检查权限';

  @override
  String get petDeleted => '已删除宠物';

  @override
  String get petSexFemale => '雌性';

  @override
  String get petSexMale => '雄性';

  @override
  String get petSexNeuteredFemale => '已绝育雌性';

  @override
  String get petSexNeuteredMale => '已绝育雄性';

  @override
  String get activenessLow => '不活跃';

  @override
  String get activenessNormal => '正常';

  @override
  String get activenessHigh => '非常活跃';

  @override
  String get ageUnderMonth => '不到1个月';

  @override
  String ageMonths(Object months) {
    return '$months 个月';
  }

  @override
  String ageYearsMonths(Object months, Object years) {
    return '$years 岁 $months 个月';
  }

  @override
  String ageYears(Object years) {
    return '$years 岁';
  }

  @override
  String get deletePet => '删除宠物';

  @override
  String deletePetConfirm(Object name) {
    return '确定要删除“$name”的资料吗？此操作无法撤销。';
  }

  @override
  String get petArchive => '宠物档案';

  @override
  String get noPetEmpty => '暂无宠物资料，点击右上角添加';

  @override
  String get addPet => '添加宠物';

  @override
  String petBreedWeight(Object breed, Object weight) {
    return '品种: $breed · 体重: ${weight}kg';
  }

  @override
  String petAgeActiveness(Object activeness, Object age) {
    return '年龄: $age · 活跃度: $activeness';
  }

  @override
  String aiPhotosTooManyHint(Object count) {
    return '已关联喂食器，建议保留 $count 张清晰侧/背面照以保证识别速度';
  }

  @override
  String maxPhotosHint(Object count) {
    return '最多只能上传 $count 张宠物照片';
  }

  @override
  String get editPet => '编辑宠物';

  @override
  String get aiAvatarHint => '建议上传清晰正面照（含头和前肢），便于识别';

  @override
  String get avatarHint => '建议上传宠物清晰正面照（含头和前肢）';

  @override
  String get frontAvatarSlot => '正面/头像';

  @override
  String get frontAvatarBadge => '正面·头像';

  @override
  String get frontAvatarTag => '正面头像';

  @override
  String uploadLeftSidePhoto(Object pet) {
    return '上传$pet左侧身照';
  }

  @override
  String uploadRightSidePhoto(Object pet) {
    return '上传$pet右侧身照';
  }

  @override
  String uploadBackPhoto(Object pet) {
    return '上传$pet背面全身照';
  }

  @override
  String get guideTipLeftSide => '宠物朝左站立，完整拍出左侧全身轮廓';

  @override
  String get guideTipRightSide => '宠物朝右站立，完整拍出右侧全身轮廓';

  @override
  String get guideTipBackPose => '从正后方略高角度拍摄，完整拍出背部毛色与尾部';

  @override
  String get cat => '猫咪';

  @override
  String get dog => '狗狗';

  @override
  String get nameLabel => '名字';

  @override
  String get enterPetName => '请输入宠物名字';

  @override
  String get breed => '品种';

  @override
  String get selectBreed => '请选择品种';

  @override
  String get weightKgLabel => '体重 (kg)';

  @override
  String get weightExample => '例如：4.5';

  @override
  String get birthday => '生日';

  @override
  String get selectBirthday => '请选择生日';

  @override
  String get selectBirthDate => '选择宠物出生日期';

  @override
  String get gender => '性别';

  @override
  String get activenessLabel => '活跃程度';

  @override
  String get remarkInfo => '备注信息';

  @override
  String get remarkHint => '选填，如饮食习惯、过敏史等';

  @override
  String get boundDevices => '绑定设备';

  @override
  String get selectDevice => '选择设备';

  @override
  String get modifyBinding => '修改绑定';

  @override
  String get noBoundDevice => '暂未绑定智能设备，点击选择';

  @override
  String get pendingSave => '待保存';

  @override
  String get primaryDevice => '主设备';

  @override
  String get defaultPet => '默认宠物';

  @override
  String boundOn(Object date) {
    return '绑定于 $date';
  }

  @override
  String get deviceIdCopied => '已复制设备 ID';

  @override
  String get selectBoundDevices => '选择绑定设备（可多选）';

  @override
  String get multiDeviceSubtitle => '可同时关联多台智能设备';

  @override
  String get noBindableDevice => '暂无可绑定的智能设备';

  @override
  String get confirmNoBind => '确定（暂不绑定）';

  @override
  String confirmSelectedDevices(Object count) {
    return '确定（已选 $count 台）';
  }

  @override
  String get aiTrimPhotosHint => '已关联喂食器，建议将下方照片精简至 3 张以提升识别速度';

  @override
  String get aiCompletePhotosHint => '已关联喂食器，建议补齐正面头像与 3 张侧/背面全身照';

  @override
  String get photoCountNotice => '照片数量提示';

  @override
  String get photoOverLimitContent =>
      '当前已绑定喂食器，宠物照片超过 3 张可能增加设备识别耗时。建议精简为 3 张清晰的左/右侧身及背面全身照，是否先去调整？';

  @override
  String get saveAnyway => '仍要保存';

  @override
  String get goTrim => '去精简';

  @override
  String get photoSupplementNotice => '照片补充提示';

  @override
  String get missingBothHint => '当前已绑定喂食器，未上传正面头像和侧/背面全身照将影响设备识别效果，是否先去补充？';

  @override
  String get missingAvatarHint =>
      '当前已绑定喂食器，未上传宠物档案头像（建议上传清晰正面照），将影响设备识别效果，是否先去补充？';

  @override
  String get missingPhotoHint => '当前已绑定喂食器，未上传侧/背面全身照将影响设备识别效果，是否先去补充？';

  @override
  String get uploadLater => '稍后再传';

  @override
  String get goUpload => '去上传';

  @override
  String get uploadingImage => '图片正在上传，请稍候';

  @override
  String get enterPetNickname => '请输入宠物昵称';

  @override
  String get selectPetBreed => '请选择宠物品种';

  @override
  String get saveFailed => '保存失败';

  @override
  String get selectDogBreed => '选择狗狗品种';

  @override
  String get selectCatBreed => '选择猫咪品种';

  @override
  String get searchBreed => '搜索品种名称或首字母';

  @override
  String get noBreedFound => '未找到匹配品种';

  @override
  String get petAvatar => '宠物头像';

  @override
  String get deletePhoto => '删除照片';

  @override
  String get replaceAvatar => '更换头像';

  @override
  String uploadFrontAvatar(Object pet) {
    return '上传$pet正面头像';
  }

  @override
  String uploadSidePhoto(Object pet) {
    return '上传$pet侧身 / 全身照';
  }

  @override
  String get aiAvatarSubtitle => '清晰的正面照（含头和前肢）有助于喂食器更准确地识别宠物';

  @override
  String get avatarSubtitle => '建议使用清晰的正面照（含头和前肢），方便展示与区分宠物档案';

  @override
  String get aiPhotoSubtitle => '建议上传左、右侧身及背面全身照（搭配正面头像共 4 张），识别更准确';

  @override
  String get photoSubtitle => '建议补充左、右侧身等清晰全身照，完整记录毛色花纹与体型';

  @override
  String get guideTipFront => '正面平视，完整拍出头部与前肢';

  @override
  String get guideTipLight => '光线充足自然，单只宠物入镜';

  @override
  String get guideTipDistance => '适当拉开距离，完整拍出侧身或背面全身';

  @override
  String get guideTipSidePose => '推荐左、右侧身及背面清晰站姿，主体居中';

  @override
  String get guideTipBadBacklight => '逆光过暗、画面模糊或背影遮挡';

  @override
  String get guideTipBadMulti => '多只宠物同框，主体不够突出';

  @override
  String get guideTipBadCloseup => '仅拍局部特写或身体被遮挡';

  @override
  String get guideTipBadMultiBlur => '多只宠物同框、画面模糊或反光';

  @override
  String get suggestComposition => '建议构图';

  @override
  String get avoidTips => '尽量避免';

  @override
  String get leftSidePhoto => '左侧身照';

  @override
  String get rightSidePhoto => '右侧身照';

  @override
  String get addMorePhoto => '补充照片';

  @override
  String get petPhotos => '宠物照片';

  @override
  String get shootingGuide => '拍摄建议';

  @override
  String get leftSideFull => '左侧身全身';

  @override
  String get rightSideFull => '右侧身全身';

  @override
  String get backPhoto => '背面照';

  @override
  String get backFull => '背面全身';

  @override
  String get frontFull => '正面全身';

  @override
  String aiOverLimitHint(Object count) {
    return '已关联喂食器，当前照片过多可能影响识别速度，建议保留 1 张正面头像 + $count 张清晰侧/背面全身照';
  }

  @override
  String aiPhotoHint(Object count) {
    return '已关联喂食器，建议上传 $count 张清晰多角度照（含正面头像 + 左/右侧身 + 背面，单宠入镜）：';
  }

  @override
  String defaultPhotoHint(Object count) {
    return '建议上传正面头像与清晰侧/背面全身照，完整记录毛色与体型（含头像最多 $count 张）：';
  }

  @override
  String photoFull(Object count) {
    return '已传满 $count 张，点击照片可放大预览或删除';
  }

  @override
  String get dataStatistics => '数据统计';

  @override
  String get toiletTimes => '如厕次数';

  @override
  String get toiletDuration => '如厕时长';

  @override
  String get timesTrend => '如厕次数趋势';

  @override
  String get durationTrend => '如厕时长趋势';

  @override
  String get mon => '周一';

  @override
  String get tue => '周二';

  @override
  String get wed => '周三';

  @override
  String get thu => '周四';

  @override
  String get fri => '周五';

  @override
  String get sat => '周六';

  @override
  String get sun => '周日';

  @override
  String get healthStats => '健康统计';

  @override
  String get noStatsDevice => '暂无可统计的智能设备';

  @override
  String get noStatsDeviceSubtitle => '绑定猫砂盆或喂食器后，即可查看日/周/月/年使用趋势';

  @override
  String get goAddDevice => '去添加设备';

  @override
  String get latestWeight => '最新体重';

  @override
  String get totalFeedAmount => '进食总量';

  @override
  String get feedCount => '进食次数';

  @override
  String attributedFeed(Object grams) {
    return '已归属宠物 ${grams}g';
  }

  @override
  String unattributedFeed(Object grams) {
    return '未归属 ${grams}g';
  }

  @override
  String get todayHourlyDistribution => '今日分时段分布';

  @override
  String periodTrend(Object period) {
    return '$period趋势统计';
  }

  @override
  String get feedAmount => '进食量';

  @override
  String get countLabel => '次数';

  @override
  String get hourlyOnlyToday => '仅支持查看今日 24 小时分布，历史日期展示当日汇总';

  @override
  String get flat => '持平';

  @override
  String get noTrendData => '当前周期暂无趋势数据';

  @override
  String get periodDay => '日';

  @override
  String get periodWeek => '周';

  @override
  String get periodMonth => '月';

  @override
  String get periodYear => '年';

  @override
  String get baselinePrevDay => '较昨日';

  @override
  String get baselinePrevWeekAvg => '较上周日均';

  @override
  String get baselinePrevWeek => '较上周';

  @override
  String get baselinePrevMonthAvg => '较上月日均';

  @override
  String get baselinePrevMonth => '较上月';

  @override
  String get baselinePrevYear => '较去年';

  @override
  String get baselinePrevPeriod => '较上期';

  @override
  String yearFormat(Object year) {
    return '$year 年';
  }

  @override
  String yearMonthFormat(Object month, Object year) {
    return '$year年$month月';
  }

  @override
  String monthFormat(Object month) {
    return '$month月';
  }

  @override
  String get selectDate => '选择日期';

  @override
  String get selectWeek => '选择自然周';

  @override
  String get selectMonth => '选择月份';

  @override
  String get selectYear => '选择年份';

  @override
  String get thisYear => '今年';

  @override
  String get thisMonth => '本月';

  @override
  String get today => '今天';

  @override
  String get weekdaySun => '日';

  @override
  String get weekdayMon => '一';

  @override
  String get weekdayTue => '二';

  @override
  String get weekdayWed => '三';

  @override
  String get weekdayThu => '四';

  @override
  String get weekdayFri => '五';

  @override
  String get weekdaySat => '六';

  @override
  String get switchDevice => '切换设备';

  @override
  String totalDevices(Object count) {
    return '共 $count 台';
  }

  @override
  String allDevicesCount(Object count) {
    return '全部 ($count)';
  }

  @override
  String litterBoxFilter(Object count) {
    return '猫砂盆 ($count)';
  }

  @override
  String feederFilter(Object count) {
    return '喂食器 ($count)';
  }

  @override
  String get smartDevice => '智能设备';

  @override
  String get smartFeeder => '智能喂食器';

  @override
  String get smartLitterBox => '智能猫砂盆';

  @override
  String get current => '当前';

  @override
  String get feedbackKindGeneral => '使用反馈';

  @override
  String get feedbackKindDevice => '设备问题';

  @override
  String get feedbackStatusPending => '待处理';

  @override
  String get feedbackStatusProcessing => '处理中';

  @override
  String get feedbackStatusResolved => '已解决';

  @override
  String get feedbackStatusClosed => '已关闭';

  @override
  String get feedbackDetailFailed => '未获取到反馈详情';

  @override
  String get selectProblemDevice => '选择问题设备';

  @override
  String get notSelect => '暂不选择';

  @override
  String get noDeviceAvailable => '当前暂无已绑定设备';

  @override
  String get enterFeedbackTitle => '请输入问题标题';

  @override
  String get enterFeedbackDesc => '请填写详细描述';

  @override
  String get feedbackSubmitted => '提交成功，感谢您的反馈';

  @override
  String get deviceFeedbackHint => '请描述设备出现的异常现象、发生时间或操作步骤，便于我们快速排查';

  @override
  String get generalFeedbackHint => '请详细描述您遇到的问题或改进建议，帮助我们不断优化体验';

  @override
  String get feedbackRecords => '反馈记录';

  @override
  String get feedbackType => '反馈类型';

  @override
  String get relatedDevice => '关联设备';

  @override
  String get feedbackContent => '反馈内容';

  @override
  String get feedbackTitleHint => '一句话概括您的问题或建议';

  @override
  String get feedbackImages => '问题截图 / 照片';

  @override
  String get addImage => '添加图片';

  @override
  String get submitFeedback => '提交反馈';

  @override
  String get noFeedback => '暂无反馈记录';

  @override
  String get noFeedbackSubtitle => '使用过程中有任何问题或建议，欢迎随时告诉我们';

  @override
  String get goSubmitFeedback => '去提交反馈';

  @override
  String noFeedbackStatus(Object status) {
    return '当前暂无“$status”状态的反馈';
  }

  @override
  String get continueLoadMore => '继续加载更多';

  @override
  String get viewAll => '查看全部';

  @override
  String get allRecordsShown => '已显示全部记录';

  @override
  String get untitledFeedback => '无标题反馈';

  @override
  String get replied => '已回复';

  @override
  String get feedbackDetail => '反馈详情';

  @override
  String get feedbackNotFound => '未找到该反馈记录';

  @override
  String get feedbackReply => '反馈回复';

  @override
  String get emptyReplyResolved => '该反馈已处理完成。';

  @override
  String get emptyReplyClosed => '该反馈已关闭。';

  @override
  String get emptyReplyProcessing => '工作人员正在跟进处理中，请耐心等待。';

  @override
  String get emptyReplyPending => '我们已收到您的反馈，将尽快为您核实处理。';

  @override
  String get user => '用户';

  @override
  String get personalInfo => '个人信息';

  @override
  String get avatar => '头像';

  @override
  String get nickname => '昵称';

  @override
  String get editNickname => '修改昵称';

  @override
  String get enterNewNickname => '请输入新昵称';

  @override
  String get nicknameUpdated => '昵称已修改';

  @override
  String get accountLabel => '账号';

  @override
  String get emailLabel => '邮箱';

  @override
  String get phoneLabel => '手机号';

  @override
  String get notBound => '未绑定';

  @override
  String get deleteAccount => '注销账号';

  @override
  String get logout => '退出登录';

  @override
  String get language => '语言';

  @override
  String get followSystem => '跟随系统';

  @override
  String get appVersion => '软件版本';

  @override
  String get feedback => '意见反馈';

  @override
  String get aboutUs => '关于我们';

  @override
  String petCountLabel(Object count) {
    return '$count 只宠物';
  }

  @override
  String get notAdded => '未添加';

  @override
  String get simplifiedChinese => '简体中文';

  @override
  String get english => 'English';

  @override
  String get accountNotAvailable => '未获取到当前账号';

  @override
  String get logoutConfirm => '确定要退出当前账号吗？';

  @override
  String get avatarUploadError => '头像上传返回数据异常';

  @override
  String get sendCodeFailed => '发送验证码失败';

  @override
  String deleteAccountConfirm(Object account) {
    return '注销后账号数据将永久删除且无法恢复。我们将向 $account 发送验证码以确认操作。';
  }

  @override
  String get confirmDeleteAccount => '确认注销';

  @override
  String get aboutUsIntro =>
      '我们是一家专注于智能宠物产品设计与创新的公司，致力于通过前沿科技提升宠物及其主人的生活质量。我们的产品线涵盖宠物健康监测设备、智能喂食器、自动猫砂盆、宠物可穿戴设备等，旨在为全球宠物家庭提供便捷、舒适与安心的体验。';

  @override
  String get aboutUsMissionTitle => '我们的使命';

  @override
  String get aboutUsMissionDesc =>
      '我们相信，利用先进的 AI 技术可以为宠物和主人创造更加和谐的共居环境。我们的产品能够实时分析宠物的行为和健康状况，帮助主人尽早发现异常并及时采取措施。从根据区域气候定制的空调宠舍，到个性化的宠物护理方案，我们努力让科技成为连接宠物与家庭的桥梁。';

  @override
  String get aboutUsWhyTitle => '为什么选择我们？';

  @override
  String get aboutUsFeature1Title => '全品类产品线';

  @override
  String get aboutUsFeature1Desc =>
      '我们的产品覆盖宠物生活的方方面面，包括饮食、健康、清洁与娱乐。例如，我们的智能喂食器可以在定时定量喂食的同时监测饮食习惯；自动猫砂盆可分析排泄数据并提供早期健康预警。';

  @override
  String get aboutUsFeature2Title => '立足全球，贴近本地';

  @override
  String get aboutUsFeature2Desc =>
      '服务超过 40 个国家和地区，我们根据不同市场的需求定制产品。无论是针对泰国的极高美学设计，还是全球首款宠物智能手机（PetPhone）等创新功能，我们都确保方案能引起全球用户的共鸣。';

  @override
  String get aboutUsFeature3Title => '持续创新';

  @override
  String get aboutUsFeature3Desc =>
      '我们融合人工智能、机器学习和云技术，重新定义宠物护理标准。我们的目标是让养宠变得更智能、更轻松、更有趣。';

  @override
  String get aboutUsFutureTitle => '与我们携手共创未来';

  @override
  String get aboutUsFutureDesc =>
      '随着对智能宠物产品需求的不断增长，预计到 2028 年全球市场规模将达到 107.3 亿美元，我们已准备好引领这一变革性行业。让我们携手共进，为宠物和它们的家庭创造更美好的未来！';

  @override
  String get aboutUsContact1 => '如果您对我们的产品或服务有任何疑问，请随时与我们联系。期待与您的合作！';

  @override
  String get aboutUsContact2 => '如果您有任何问题或建议，欢迎随时联系我们：';

  @override
  String get aboutUsEmailLabel => '电子邮箱: ';

  @override
  String get aboutUsWebsiteLabel => '官方网站: ';
}
