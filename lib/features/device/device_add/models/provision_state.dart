import 'package:fullxpet/core/hardware/ble_exception.dart';

/// 配网底窗有限状态机阶段（单一真相源，彻底替代多标志位组合）
enum ProvisionPhase {
  /// 空闲（未选中设备）
  idle,

  /// 正在建立蓝牙连接并订阅特征值通道
  connectingBle,

  /// 表单就绪，可输入或选择 Wi-Fi（后台可并行拉取设备 Wi-Fi 列表）
  readyForInput,

  /// 正在向设备下发 Wi-Fi 凭证并等待设备确认
  sendingCredentials,

  /// 设备正在尝试连接路由器
  connectingRouter,

  /// 设备已联网，正在向云端轮询注册绑定（此阶段不再依赖蓝牙）
  bindingCloud,

  /// 配网与云端绑定全部完成
  succeeded,
}

/// 设备周边 Wi-Fi 列表后台拉取状态（不阻塞用户输入与下发）
enum WifiListFetchState {
  /// 未开始或已关闭自动扫描
  idle,

  /// 正在向设备拉取周边 Wi-Fi 列表
  loading,

  /// 已成功获取到可用列表
  loaded,

  /// 获取超时或为空，允许点击刷新重试
  failed,
}

/// 结构化配网错误快照（替代通过比对文案字符串区分错误类型）
class ProvisionFailure {
  final BleErrorCode? code;
  final String message;

  const ProvisionFailure({this.code, required this.message});

  bool get isBluetoothOff => code == BleErrorCode.bluetoothOff;

  bool get isBleDisconnected => code == BleErrorCode.deviceNotConnected;

  bool get isPasswordError => code == BleErrorCode.wifiPasswordError;
}
