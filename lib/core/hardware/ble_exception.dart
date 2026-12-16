/// 蓝牙与配网链路结构化错误码（全链路唯一错误类型来源，由上层映射为多语言文案）
enum BleErrorCode {
  /// 未获取蓝牙权限
  permissionDenied,

  /// 手机蓝牙已关闭
  bluetoothOff,

  /// 蓝牙设备未连接或已断开
  deviceNotConnected,

  /// 未找到匹配的蓝牙读写/通知特征值通道
  characteristicNotFound,

  /// 下发数据超过蓝牙协议长度或分包上限
  payloadTooLarge,

  /// 设备返回的 Wi-Fi 列表格式异常
  wifiListFormatInvalid,

  /// 未匹配到有效产品 ID，无法绑定
  bindNoProductId,

  /// 云端绑定超时
  bindTimeout,

  /// 云端绑定失败（含鉴权/业务拒绝）
  bindFailed,

  /// Wi-Fi 密码错误（协议 code=1 / msg=password_error）
  wifiPasswordError,

  /// 未找到目标路由器（协议 code=2 / msg=ap_not_found）
  wifiApNotFound,

  /// Wi-Fi 信号过弱（协议 code=3 / msg=weak_signal）
  wifiWeakSignal,

  /// 连接路由器失败，如 DHCP 异常（协议 code=4 / msg=connect_failed）
  wifiConnectFailed,

  /// 其他网络连接中断
  networkInterrupted,

  /// 下发配网指令后设备长时间无应答
  deviceNoResponse,

  /// 设备连接路由器阶段超时
  routerConnectTimeout,
}

/// 结构化 BLE 异常类型，由上层按 [code] 映射多语言文案
class BleException implements Exception {
  final BleErrorCode code;
  final String? detail;

  const BleException(this.code, {this.detail});

  @override
  String toString() {
    if (detail != null && detail!.isNotEmpty) {
      return 'BleException(${code.name}: $detail)';
    }
    return 'BleException(${code.name})';
  }
}
