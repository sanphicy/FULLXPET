import 'package:fullxpet/core/hardware/ble_exception.dart';
import '../models/ble_packet_codec.dart';
import '../models/discovered_device.dart';
import 'provision_strategy.dart';

/// Hooget 原版配网策略：
/// - devConf.payload.bsid 固定传 "xxxxx"
/// - stage=1(code=0) 进入连接路由器阶段
/// - stage=2(code=0) 从回调提取 mac/pid 触发云端绑定
/// - stage=2(code!=0) 映射密码错误或网络中断异常
class HoogetProvisionStrategy extends ProvisionStrategy {
  bool _isBindingStarted = false;

  @override
  ProvisionMode get mode => ProvisionMode.hooget;

  @override
  String get devConfBsid => 'xxxxx';

  @override
  void handleConfNotify(WifiMap payload, ProvisionSessionContext context) {
    final int stage = payload['stage'] ?? 0;
    final int code = payload['code'] ?? -1;

    if (stage == 1 && code == 0) {
      context.updateState(progress: 0.6, configStep: 2, notify: false);
      context.addLog('Bk7238NoticeEnum.WIFICONNECTING');
      context.addLog('设备正在尝试连接路由器', isHighlight: true);
    } else if (stage == 2 && code == 0) {
      if (_isBindingStarted || context.isCancelled()) return;

      final targetDevice = context.targetDevice;
      final String mac = payload['mac']?.toString().trim() ?? '';
      final String callbackPid = payload['pid']?.toString().trim() ?? '';
      final String finalPid = callbackPid.isNotEmpty ? callbackPid : targetDevice.pid;
      final String realDeviceId = payload['deviceId']?.toString().trim() ?? mac;

      if (mac.isEmpty || finalPid.isEmpty) {
        context.addLog('无法绑定：未获取到有效 MAC($mac) 或 产品ID($finalPid)', isError: true);
        context.completeError(const BleException(BleErrorCode.bindNoProductId));
        return;
      }

      _isBindingStarted = true;
      context.updateState(
        progress: 0.8,
        configStep: 3,
        boundDeviceId: realDeviceId,
        boundProductId: finalPid,
        notify: false,
      );
      context.addLog('Bk7238NoticeEnum.WIFICONNECTED');
      context.addLog('路由器连接成功！正在向云端注册设备 (MAC: $mac, PID: $finalPid)', isHighlight: true);

      final defaultNickname = targetDevice.displayName.isNotEmpty
          ? targetDevice.displayName
          : DiscoveredDevice.kUnifiedBrandPrefix;

      context.repository
          .bindDeviceToCloud(
            mac: mac,
            pid: finalPid,
            nickname: defaultNickname,
            mode: ProvisionMode.hooget,
            isCancelled: context.isCancelled,
          )
          .then((bindResult) {
            if (context.isCancelled()) {
              context.complete(false);
              return;
            }
            if (bindResult.success) {
              final String resolvedId = (bindResult.deviceId != null && bindResult.deviceId!.isNotEmpty)
                  ? bindResult.deviceId!
                  : realDeviceId;
              context.updateState(
                clearErr: true,
                progress: 1.0,
                configStep: 3,
                boundDeviceId: resolvedId,
                notify: false,
              );
              context.addLog('设备云端注册完成！(deviceId: $resolvedId)', isHighlight: true);
              context.complete(true);
            } else {
              context.completeError(const BleException(BleErrorCode.bindFailed));
            }
          });
    } else if (stage == 2 && code != 0) {
      final errCode = payload['msg'] == 'password_error'
          ? BleErrorCode.wifiPasswordError
          : BleErrorCode.networkInterrupted;
      context.completeError(BleException(errCode));
    }
  }
}
