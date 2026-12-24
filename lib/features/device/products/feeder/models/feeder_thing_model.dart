/// 喂食器功能开关（集中控制音频相关入口，便于后续一键恢复）
class FeederFeatureFlags {
  const FeederFeatureFlags._();

  /// 音频总开关：控制直播声音、声网对讲、呼唤录音、设备音量及事件回放声音
  /// - false：默认全程静音且隐藏所有音频入口（底层代码、路由与多语言均完整保留）
  /// - true：一键恢复全部音频与对讲能力
  static bool get audioEnabled => false;
}

enum FeederThingModel {
  resetWlan('1', '重置网络', 'bool'),
  autoMode('2', '自动模式', 'bool'),
  delayMode('3', '定时模式', 'bool'),
  gapingMode('4', '敞开模式', 'bool'),
  semiautomode('5', '半自动模式', 'bool'),
  childLockSwitch('6', '童锁开关', 'bool'),
  deviceStatus('7', '设备当前状态', 'enum'),
  deviceMode('8', '设备当前执行的模式', 'enum: 0识别模式(自动), 1感应模式(TOF/半自动), 2敞开模式'),
  gapingState('9', '敞开模式', 'bool'),
  deviceSsid('10', '当前连接的WLAN名称', 'string'),
  deviceRssi('11', '当前连接的WLAN信号', 'value'),
  deviceIp('12', '当前连接的WLAN IP', 'string'),
  deviceMac('13', '设备WLAN MAC', 'string'),
  deviceVersion('14', '设备当前版本', 'string'),
  timerModeSchedule('15', '定时模式-定时设置', 'raw'),
  timeZone('16', '设备时区', 'string'),
  volumeSet('102', '音量设置', 'value'),
  basicOsd('103', '时间水印', 'bool'),
  basicFlip('106', '画面翻转', 'bool'),
  motionSwitch('111', '移动侦测开关', 'bool'),
  excretionTimesDay('207', '每日进食次数', 'ro'),
  excretionTimeDay('208', '每日进食时长', 'ro'),
  aiResultInform('228', 'AI结果通知', 'ro'),
  audioPlay('229', '音频播放', 'string'),
  playControl('230', '播放控制', 'enum: 1暂停, 2恢复');

  final String dpid;
  final String description;
  final String dataType;

  const FeederThingModel(this.dpid, this.description, this.dataType);
}

enum FeederMode {
  faceAi(0, '识别模式'),
  infrared(1, '感应模式'), // 对应半自动(dpid 5)，硬件为 TOF 感应，UI 显示为感应模式
  open(2, '敞开模式');

  final int value;
  final String label;
  const FeederMode(this.value, this.label);

  static FeederMode fromValue(int val) {
    return FeederMode.values.firstWhere((e) => e.value == val, orElse: () => FeederMode.open);
  }
}
