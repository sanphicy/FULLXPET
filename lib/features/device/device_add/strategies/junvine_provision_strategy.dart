import 'dart:async';
import 'package:fullxpet/core/hardware/ble_exception.dart';
import '../models/ble_packet_codec.dart';
import '../models/discovered_device.dart';
import '../models/provision_state.dart';
import '../repositories/device_add_repository.dart';
import 'provision_strategy.dart';

/// Junvine 骏云配网策略：
/// - devConf.payload.bsid 传空字符串
/// - 支持从回调或广播短码补全 MAC / PID
/// - stage=0(code=0)：若含 MAC 立即绑定，否则延时 1.5s 兜底触发绑定
/// - stage=1(code=0)：进入连接路由器阶段
/// - stage=2(code=0)：若尚未绑定则立即触发；若已由 stage=0 启动绑定，则将真实 Wi-Fi MAC 置顶优先探测并立即唤醒轮询
/// - code!=0：按统一错误码精确映射密码错误/找不到路由器/信号过弱/连接失败
class JunvineProvisionStrategy extends ProvisionStrategy {
  bool _isBindingStarted = false;
  bool _hasDeviceAck = false;
  Timer? _stage0DelayTimer;
  BindPollingController? _bindController;

  String _latestMac = '';
  String _latestPid = '';
  String _latestDeviceId = '';

  @override
  ProvisionMode get mode => ProvisionMode.junvine;

  @override
  String get devConfBsid => '';

  @override
  bool get isBindingStarted => _isBindingStarted;

  @override
  void dispose() {
    _stage0DelayTimer?.cancel();
    _stage0DelayTimer = null;
    _bindController?.cancel();
    _bindController = null;
  }

  String _resolvePid(ProvisionSessionContext context, String notifyPid) {
    final targetDevice = context.targetDevice;
    if (notifyPid.isNotEmpty) return notifyPid;
    if (targetDevice.pid.isNotEmpty) return targetDevice.pid;
    if (targetDevice.hasShortPid) {
      return context.repository.findProductByShortId(targetDevice.shortPid)?.productId ?? '';
    }
    return '';
  }

  void _triggerBind(
    ProvisionSessionContext context, {
    required String mac,
    required String pid,
    required String deviceId,
    Duration? maxDuration,
  }) {
    if (context.isCancelled()) return;

    final String cleanMac = mac.trim();
    final String cleanPid = pid.trim();

    // 若已在轮询中且此时收到更新的真实 Wi-Fi MAC，立即置顶到候选队首并唤醒轮询
    if (_isBindingStarted) {
      if (cleanMac.isNotEmpty) {
        _bindController?.prioritizeMac(cleanMac);
        context.addLog('收到设备最新 MAC($cleanMac)，已提升至云端绑定队列首位并立即探测', isHighlight: true);
      }
      return;
    }

    if (cleanMac.isEmpty || cleanPid.isEmpty) {
      context.addLog('无法绑定：未获取到有效 MAC($cleanMac) 或 产品ID($cleanPid)', isError: true);
      context.completeError(const BleException(BleErrorCode.bindNoProductId));
      return;
    }

    final targetDevice = context.targetDevice;
    final String initialBoundId = deviceId.trim().isNotEmpty ? deviceId.trim() : cleanMac;

    _isBindingStarted = true;
    context.updateState(
      phase: ProvisionPhase.bindingCloud,
      progress: 0.8,
      boundDeviceId: initialBoundId,
      boundProductId: cleanPid,
    );

    final defaultNickname = targetDevice.displayName.isNotEmpty
        ? targetDevice.displayName
        : DiscoveredDevice.kUnifiedBrandPrefix;
    context.addLog('开始向云端轮询绑定设备 (MAC: $cleanMac, PID: $cleanPid, 名称: $defaultNickname)', isHighlight: true);

    final controller = BindPollingController(externalIsCancelled: context.isCancelled);
    _bindController = controller;
    context.attachBindController(controller);

    context.repository
        .bindDeviceToCloud(
          mac: cleanMac,
          pid: cleanPid,
          nickname: defaultNickname,
          mode: ProvisionMode.junvine,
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
    final int stage = int.tryParse(payload['stage']?.toString() ?? '') ?? 0;
    final int code = int.tryParse(payload['code']?.toString() ?? '') ?? -1;
    final String msg = payload['msg']?.toString().trim() ?? '';

    final String notifyMac = payload['mac']?.toString().trim() ?? '';
    final String notifyPid = payload['pid']?.toString().trim() ?? '';
    final String realDeviceId = payload['deviceId']?.toString().trim() ?? '';

    final String finalMac = notifyMac.isNotEmpty ? notifyMac : targetDevice.mac;
    final String finalPid = _resolvePid(context, notifyPid);

    if (finalMac.isNotEmpty) _latestMac = finalMac;
    if (finalPid.isNotEmpty) _latestPid = finalPid;
    if (realDeviceId.isNotEmpty) _latestDeviceId = realDeviceId;

    if (stage == 1 && code == 0) {
      _hasDeviceAck = true;
      _stage0DelayTimer?.cancel();
      if (!_isBindingStarted) {
        context.updateState(phase: ProvisionPhase.connectingRouter, progress: 0.6);
      }
      context.addLog('设备正在尝试连接路由器', isHighlight: true);
      return;
    }

    if (stage == 2 && code == 0) {
      _hasDeviceAck = true;
      _stage0DelayTimer?.cancel();
      _triggerBind(context, mac: finalMac, pid: finalPid, deviceId: realDeviceId);
      return;
    }

    if (stage == 0 && code == 0) {
      _hasDeviceAck = true;
      if (notifyMac.isNotEmpty) {
        _triggerBind(context, mac: finalMac, pid: finalPid, deviceId: realDeviceId);
      } else {
        context.addLog('设备已确认接收配网参数，准备向云端注册...', isHighlight: true);
        _stage0DelayTimer?.cancel();
        _stage0DelayTimer = Timer(const Duration(milliseconds: 1500), () {
          _triggerBind(context, mac: finalMac, pid: finalPid, deviceId: realDeviceId);
        });
      }
      return;
    }

    if (code != 0) {
      _stage0DelayTimer?.cancel();
      final errCode = ProvisionStrategy.resolveNotifyErrorCode(code: code, msg: msg);
      context.addLog('设备上报配网失败: stage=$stage, code=$code, msg=$msg -> ${errCode.name}', isError: true);
      context.completeError(BleException(errCode, detail: 'stage=$stage,code=$code,msg=$msg'));
    }
  }

  @override
  void handleBleDisconnected(ProvisionSessionContext context) {
    if (_isBindingStarted || context.isCancelled()) return;

    _stage0DelayTimer?.cancel();
    _stage0DelayTimer = null;

    // 只要设备已确认收包（stage=0 或 stage=1），且具备有效 MAC + PID，蓝牙断开极可能是设备切 Wi-Fi 导致，平滑转云端绑定
    final String fallbackMac = _latestMac.isNotEmpty ? _latestMac : context.targetDevice.mac;
    final String fallbackPid = _latestPid.isNotEmpty ? _latestPid : _resolvePid(context, '');
    if (_hasDeviceAck && fallbackMac.isNotEmpty && fallbackPid.isNotEmpty) {
      context.addLog('设备确认后蓝牙断开，自动转入云端轮询绑定 (MAC: $fallbackMac)', isHighlight: true);
      _triggerBind(
        context,
        mac: fallbackMac,
        pid: fallbackPid,
        deviceId: _latestDeviceId,
        maxDuration: const Duration(seconds: 40),
      );
      return;
    }

    context.completeError(const BleException(BleErrorCode.deviceNotConnected));
  }
}
