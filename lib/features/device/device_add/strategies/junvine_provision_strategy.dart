import 'dart:async';
import 'package:fullxpet/core/hardware/ble_exception.dart';
import '../models/ble_packet_codec.dart';
import '../models/discovered_device.dart';
import 'provision_strategy.dart';

/// Junvine 骏云配网策略：
/// - devConf.payload.bsid 传空字符串
/// - 支持从回调或广播短码补全 MAC / PID
/// - stage=0(code=0) 若含 MAC 立即绑定，否则延时 1.5s 兜底触发绑定
/// - stage=1(code=0) 进入连接路由器阶段，stage=2(code=0) 立即触发绑定，code!=0 中断报错
class JunvineProvisionStrategy extends ProvisionStrategy {
  bool _isBindingStarted = false;
  Timer? _stage0DelayTimer;

  @override
  ProvisionMode get mode => ProvisionMode.junvine;

  @override
  String get devConfBsid => '';

  @override
  void dispose() {
    _stage0DelayTimer?.cancel();
    _stage0DelayTimer = null;
  }

  void _triggerBind(
    ProvisionSessionContext context, {
    required String mac,
    required String pid,
    required String deviceId,
  }) {
    if (_isBindingStarted || context.isCancelled()) return;
    if (mac.isEmpty || pid.isEmpty) {
      context.addLog('无法绑定：未获取到有效 MAC($mac) 或 产品ID($pid)', isError: true);
      context.completeError(const BleException(BleErrorCode.bindNoProductId));
      return;
    }

    final targetDevice = context.targetDevice;
    final String initialBoundId = deviceId.isNotEmpty ? deviceId : mac;

    _isBindingStarted = true;
    context.updateState(
      progress: 0.8,
      configStep: 3,
      boundDeviceId: initialBoundId,
      boundProductId: pid,
      notify: false,
    );

    final defaultNickname = targetDevice.displayName.isNotEmpty
        ? targetDevice.displayName
        : DiscoveredDevice.kUnifiedBrandPrefix;
    context.addLog('开始向云端轮询绑定设备 (MAC: $mac, PID: $pid, 名称: $defaultNickname)', isHighlight: true);

    context.repository
        .bindDeviceToCloud(
          mac: mac,
          pid: pid,
          nickname: defaultNickname,
          mode: ProvisionMode.junvine,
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
                : initialBoundId;
            context.updateState(clearErr: true, progress: 1.0, configStep: 3, boundDeviceId: resolvedId, notify: false);
            context.addLog('设备云端注册绑定完成！(deviceId: $resolvedId)', isHighlight: true);
            context.complete(true);
          } else {
            context.completeError(const BleException(BleErrorCode.bindTimeout));
          }
        });
  }

  @override
  void handleConfNotify(WifiMap payload, ProvisionSessionContext context) {
    final targetDevice = context.targetDevice;
    final int stage = payload['stage'] ?? 0;
    final int code = payload['code'] ?? -1;

    final String notifyMac = payload['mac']?.toString().trim() ?? '';
    final String notifyPid = payload['pid']?.toString().trim() ?? '';
    final String realDeviceId = payload['deviceId']?.toString().trim() ?? '';

    final String finalMac = notifyMac.isNotEmpty ? notifyMac : targetDevice.mac;
    String finalPid = notifyPid.isNotEmpty ? notifyPid : targetDevice.pid;
    if (finalPid.isEmpty && targetDevice.hasShortPid) {
      finalPid = context.repository.findProductByShortId(targetDevice.shortPid)?.productId ?? '';
    }

    if (stage == 1 && code == 0) {
      _stage0DelayTimer?.cancel();
      if (!_isBindingStarted) {
        context.updateState(progress: 0.6, configStep: 2, notify: false);
      }
      context.addLog('设备正在尝试连接路由器', isHighlight: true);
    } else if (stage == 2 && code == 0) {
      _stage0DelayTimer?.cancel();
      _triggerBind(context, mac: finalMac, pid: finalPid, deviceId: realDeviceId);
    } else if (stage == 0 && code == 0) {
      if (notifyMac.isNotEmpty) {
        _triggerBind(context, mac: finalMac, pid: finalPid, deviceId: realDeviceId);
      } else {
        context.addLog('设备已确认接收配网参数，准备向云端注册...', isHighlight: true);
        _stage0DelayTimer?.cancel();
        _stage0DelayTimer = Timer(const Duration(milliseconds: 1500), () {
          _triggerBind(context, mac: finalMac, pid: finalPid, deviceId: realDeviceId);
        });
      }
    } else if (code != 0) {
      _stage0DelayTimer?.cancel();
      final errCode = payload['msg'] == 'password_error'
          ? BleErrorCode.wifiPasswordError
          : BleErrorCode.networkInterrupted;
      context.completeError(BleException(errCode));
    }
  }
}
