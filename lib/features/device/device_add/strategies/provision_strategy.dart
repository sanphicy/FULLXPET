import '../models/ble_packet_codec.dart';
import '../models/discovered_device.dart';
import '../repositories/device_add_repository.dart';

/// 单次配网会话回调上下文（供 Hooget / Junvine 策略类向 Provider 回传进度、日志与终态）
class ProvisionSessionContext {
  final DiscoveredDevice targetDevice;
  final DeviceAddRepository repository;
  final bool Function() isCancelled;
  final void Function(String msg, {bool isHighlight, bool isError}) addLog;
  final void Function({
    double? progress,
    int? configStep,
    String? boundDeviceId,
    String? boundProductId,
    bool clearErr,
    bool notify,
  })
  updateState;
  final void Function(bool success) complete;
  final void Function(Object error) completeError;

  const ProvisionSessionContext({
    required this.targetDevice,
    required this.repository,
    required this.isCancelled,
    required this.addLog,
    required this.updateState,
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

  /// 构造下发至设备的 devConf 指令 JSON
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

  /// 处理设备通过 BLE Notify 回报的 confNotify.payload 状态包
  void handleConfNotify(WifiMap payload, ProvisionSessionContext context);

  /// 释放策略内部资源（如延时定时器等）
  void dispose() {}
}
