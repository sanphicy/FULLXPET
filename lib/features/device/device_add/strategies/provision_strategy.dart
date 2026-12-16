import 'package:fullxpet/core/hardware/ble_exception.dart';
import '../models/ble_packet_codec.dart';
import '../models/discovered_device.dart';
import '../models/provision_state.dart';
import '../repositories/device_add_repository.dart';

/// 单次配网会话回调上下文（供 Hooget / Junvine 策略类向 Provider 回传状态机迁徙、日志与终态）
class ProvisionSessionContext {
  final DiscoveredDevice targetDevice;
  final DeviceAddRepository repository;
  final bool Function() isCancelled;
  final void Function(String msg, {bool isHighlight, bool isError}) addLog;
  final void Function({
    ProvisionPhase? phase,
    double? progress,
    String? boundDeviceId,
    String? boundProductId,
    bool clearErr,
    bool notify,
  })
  updateState;
  final void Function(BindPollingController? controller) attachBindController;
  final void Function(bool success) complete;
  final void Function(Object error) completeError;

  const ProvisionSessionContext({
    required this.targetDevice,
    required this.repository,
    required this.isCancelled,
    required this.addLog,
    required this.updateState,
    required this.attachBindController,
    required this.complete,
    required this.completeError,
  });
}

/// 蓝牙配网协议策略抽象基类（隔离不同芯片/厂商的 payload 约定与 confNotify 状态机）
abstract class ProvisionStrategy {
  /// 当前策略对应的配网模式枚举
  ProvisionMode get mode;

  /// 下发 devConf 时携带的 bsid 协议字段
  String get devConfBsid;

  /// 当前策略是否已进入云端绑定阶段
  bool get isBindingStarted;

  /// 构造下发至设备的 devConf 指令 JSON（保留云端注册所需全量字段，兼容现有固件）
  WifiMap buildDevConfCommand({
    required String ssid,
    required String password,
    required int channel,
    required String uuid,
    required int timestamp,
    required String url,
    required int timeOffset,
  }) {
    return {
      'method': 'devConf',
      'payload': {
        'ssid': ssid,
        'pssw': password,
        'ch': channel,
        'uuid': uuid,
        'tsmp': timestamp,
        'bsid': devConfBsid,
        'url': url,
        'timeOffset': timeOffset,
      },
    };
  }

  /// 按协议精确解析设备 confNotify.payload 的失败原因：
  /// code=1 / password_error -> 密码错误
  /// code=2 / ap_not_found   -> 找不到路由器
  /// code=3 / weak_signal    -> 信号极弱
  /// code=4 / connect_failed -> 其他网络/DHCP 故障
  static BleErrorCode resolveNotifyErrorCode({required int code, required String msg}) {
    final normalized = msg.trim().toLowerCase();
    if (normalized == 'password_error' || code == 1) {
      return BleErrorCode.wifiPasswordError;
    }
    if (normalized == 'ap_not_found' || code == 2) {
      return BleErrorCode.wifiApNotFound;
    }
    if (normalized == 'weak_signal' || code == 3) {
      return BleErrorCode.wifiWeakSignal;
    }
    if (normalized == 'connect_failed' || code == 4) {
      return BleErrorCode.wifiConnectFailed;
    }
    return BleErrorCode.networkInterrupted;
  }

  /// 处理设备通过 BLE Notify 回报的 confNotify.payload 状态包
  void handleConfNotify(WifiMap payload, ProvisionSessionContext context);

  /// 当配网中途发生意外蓝牙断连时，由策略决策：
  /// - 已拿到设备确认且具备 MAC+PID 时可平滑转入云端探测，避免误杀已上线设备；
  /// - 尚未确认或缺少绑定信息时立即返回断连错误，避免空等。
  void handleBleDisconnected(ProvisionSessionContext context);

  /// 释放策略内部资源（如延时定时器、绑定轮询控制器等）
  void dispose() {}
}
