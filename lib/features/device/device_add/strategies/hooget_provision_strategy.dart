import 'package:fullxpet/core/hardware/ble_exception.dart';
import '../models/ble_packet_codec.dart';
import '../models/discovered_device.dart';
import '../models/provision_state.dart';
import '../repositories/device_add_repository.dart';
import 'provision_strategy.dart';

/// Hooget 原版配网策略（严格对齐配网协议文档）：
/// - devConf.payload.bsid 固定传 "xxxxx"
/// - stage=1, code=0 (connecting)      -> 设备正在连接路由器
/// - stage=2, code=0 (ok)              -> 提取 mac / pid / deviceId 触发云端绑定
/// - stage=2, code=1 (password_error)  -> 密码错误
/// - stage=2, code=2 (ap_not_found)    -> 找不到路由器
/// - stage=2, code=3 (weak_signal)     -> 信号极弱
/// - stage=2, code=4 (connect_failed)  -> 路由器连接/DHCP 失败
class HoogetProvisionStrategy extends ProvisionStrategy {
  bool _isBindingStarted = false;
  bool _hasDeviceConnectingAck = false;
  BindPollingController? _bindController;

  @override
  ProvisionMode get mode => ProvisionMode.hooget;

  @override
  String get devConfBsid => 'xxxxx';

  @override
  bool get isBindingStarted => _isBindingStarted;

  @override
  void dispose() {
    _bindController?.cancel();
    _bindController = null;
  }

  void _startCloudBind(
    ProvisionSessionContext context, {
    required String mac,
    required String pid,
    required String deviceId,
    Duration? maxDuration,
  }) {
    if (_isBindingStarted || context.isCancelled()) return;

    final String cleanMac = mac.trim();
    final String cleanPid = pid.trim();
    if (cleanMac.isEmpty || cleanPid.isEmpty) {
      context.addLog('无法绑定：未获取到有效 MAC($cleanMac) 或 产品ID($cleanPid)', isError: true);
      context.completeError(const BleException(BleErrorCode.bindNoProductId));
      return;
    }

    _isBindingStarted = true;
    final String initialBoundId = deviceId.trim().isNotEmpty ? deviceId.trim() : cleanMac;

    context.updateState(
      phase: ProvisionPhase.bindingCloud,
      progress: 0.8,
      boundDeviceId: initialBoundId,
      boundProductId: cleanPid,
    );

    final targetDevice = context.targetDevice;
    final defaultNickname = targetDevice.displayName.isNotEmpty
        ? targetDevice.displayName
        : DiscoveredDevice.kUnifiedBrandPrefix;

    final controller = BindPollingController(externalIsCancelled: context.isCancelled);
    _bindController = controller;
    context.attachBindController(controller);

    context.repository
        .bindDeviceToCloud(
          mac: cleanMac,
          pid: cleanPid,
          nickname: defaultNickname,
          mode: ProvisionMode.hooget,
          controller: controller,
          maxDuration: maxDuration,
          onLog: (msg) => context.addLog(msg),
        )
        .then((bindResult) {
          if (context.isCancelled()) {
            context.complete(false);
            return;
          }
          if (bindResult.success) {
            final String resolvedId = (bindResult.deviceId != null && bindResult.deviceId!.isNotEmpty)
                ? bindResult.deviceId!
                : initialBoundId;
            context.updateState(clearErr: true, progress: 1.0, boundDeviceId: resolvedId, notify: false);
            context.addLog('设备云端注册完成！(deviceId: $resolvedId)', isHighlight: true);
            context.complete(true);
          } else {
            context.completeError(const BleException(BleErrorCode.bindFailed));
          }
        });
  }

  @override
  void handleConfNotify(WifiMap payload, ProvisionSessionContext context) {
    final int stage = int.tryParse(payload['stage']?.toString() ?? '') ?? 0;
    final int code = int.tryParse(payload['code']?.toString() ?? '') ?? -1;
    final String msg = payload['msg']?.toString().trim() ?? '';

    if (stage == 1 && code == 0) {
      _hasDeviceConnectingAck = true;
      context.updateState(phase: ProvisionPhase.connectingRouter, progress: 0.6);
      context.addLog('设备正在尝试连接路由器 ($msg)', isHighlight: true);
      return;
    }

    if (stage == 2 && code == 0) {
      final targetDevice = context.targetDevice;
      final String mac = payload['mac']?.toString().trim() ?? '';
      final String callbackPid = payload['pid']?.toString().trim() ?? '';
      final String finalPid = callbackPid.isNotEmpty ? callbackPid : targetDevice.pid;
      final String realDeviceId = payload['deviceId']?.toString().trim() ?? mac;

      context.addLog('路由器连接成功！正在向云端注册设备 (MAC: $mac, PID: $finalPid)', isHighlight: true);
      _startCloudBind(context, mac: mac, pid: finalPid, deviceId: realDeviceId);
      return;
    }

    if (code != 0) {
      final errCode = ProvisionStrategy.resolveNotifyErrorCode(code: code, msg: msg);
      context.addLog('设备上报配网失败: stage=$stage, code=$code, msg=$msg -> ${errCode.name}', isError: true);
      context.completeError(BleException(errCode, detail: 'stage=$stage,code=$code,msg=$msg'));
    }
  }

  @override
  void handleBleDisconnected(ProvisionSessionContext context) {
    if (_isBindingStarted || context.isCancelled()) return;

    // 若设备已确认进入连路由器阶段，且已知广播 MAC + PID，则平滑转入 30s 云端探测，避免误杀切 Wi-Fi 主动断蓝牙的设备
    final targetDevice = context.targetDevice;
    if (_hasDeviceConnectingAck && targetDevice.mac.isNotEmpty && targetDevice.pid.isNotEmpty) {
      context.addLog('连路由器期间蓝牙断开，尝试使用已知 MAC(${targetDevice.mac}) 探测设备云端上线...', isHighlight: true);
      _startCloudBind(
        context,
        mac: targetDevice.mac,
        pid: targetDevice.pid,
        deviceId: targetDevice.mac,
        maxDuration: const Duration(seconds: 30),
      );
      return;
    }

    context.completeError(const BleException(BleErrorCode.deviceNotConnected));
  }
}
