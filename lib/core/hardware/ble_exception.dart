/// 蓝牙与配网链路结构化错误码
enum BleErrorCode {
  /// 未获取蓝牙权限
  permissionDenied,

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

  /// 云端绑定超时或失败
  bindTimeout,

  /// 云端绑定失败
  bindFailed,

  /// Wi-Fi 密码错误或信号极弱
  wifiPasswordError,

  /// 设备连接路由器/网络中断
  networkInterrupted,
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
