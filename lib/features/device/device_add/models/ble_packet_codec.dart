import 'dart:convert';
import 'package:fullxpet/core/hardware/ble_exception.dart';
import 'discovered_device.dart';

typedef BlePacket = List<int>;
typedef WifiMap = Map<String, dynamic>;

/// 蓝牙分包与拼包器（根据 ProvisionMode.junvine 或 ProvisionMode.hooget 执行对应格式）
class BlePacketCodec {
  /// Hooget 分包最大间隔超时阈值：超过该时长仍未收齐视为前包中途丢包，允许重新同步包头
  static const Duration _hoogetChunkTimeout = Duration(seconds: 3);

  final ProvisionMode mode;

  final List<int> _hoogetBuffer = [];
  int _hoogetExpectedLen = 0;
  DateTime? _hoogetLastChunkAt;

  int _junvineExpectedTotal = 0;
  final Map<int, BlePacket> _junvinePackets = {};

  BlePacketCodec({required this.mode});

  /// 重置内部拼包状态机与缓冲区
  void reset() {
    _hoogetBuffer.clear();
    _hoogetExpectedLen = 0;
    _hoogetLastChunkAt = null;
    _junvineExpectedTotal = 0;
    _junvinePackets.clear();
  }

  /// 分包编码
  List<BlePacket> encode(WifiMap jsonMap) {
    final String jsonStr = jsonEncode(jsonMap);
    final List<int> jsonData = utf8.encode(jsonStr);
    final int totalLength = jsonData.length;
    if (totalLength == 0) return [];

    if (mode == ProvisionMode.hooget) {
      if (totalLength > 255) {
        throw BleException(BleErrorCode.payloadTooLarge, detail: 'hooget:$totalLength');
      }
      final List<BlePacket> packets = [];
      final int firstPacketDataLen = totalLength > 18 ? 18 : totalLength;
      final List<int> firstPacket = [0x86, totalLength];
      firstPacket.addAll(jsonData.sublist(0, firstPacketDataLen));
      packets.add(firstPacket);

      int offset = firstPacketDataLen;
      while (offset < totalLength) {
        final int remaining = totalLength - offset;
        final int chunkLen = remaining > 20 ? 20 : remaining;
        packets.add(jsonData.sublist(offset, offset + chunkLen));
        offset += chunkLen;
      }
      return packets;
    } else {
      const int chunkSize = 18;
      final int totalPackets = (totalLength / chunkSize).ceil();
      if (totalPackets > 255) {
        throw BleException(BleErrorCode.payloadTooLarge, detail: 'junvine:$totalPackets');
      }

      final List<BlePacket> packets = [];
      for (int i = 0; i < totalPackets; i++) {
        final int start = i * chunkSize;
        final int end = (start + chunkSize < totalLength) ? start + chunkSize : totalLength;
        final List<int> chunkData = jsonData.sublist(start, end);
        packets.add([totalPackets, i + 1, ...chunkData]);
      }
      return packets;
    }
  }

  /// 接收拼包
  List<int>? onReceiveChunk(List<int> value) {
    if (value.isEmpty) return null;

    if (mode == ProvisionMode.hooget) {
      final DateTime now = DateTime.now();
      final bool isStalePacket =
          _hoogetExpectedLen > 0 &&
          _hoogetLastChunkAt != null &&
          now.difference(_hoogetLastChunkAt!) > _hoogetChunkTimeout;

      // 仅在尚未拼包或旧残包已超时时识别 0x86 包头，避免续包首字节为 UTF-8 中文续字节 0x86 时误清缓冲
      if ((_hoogetExpectedLen == 0 || isStalePacket) && value.length >= 2 && value[0] == 0x86 && value[1] > 0) {
        _hoogetExpectedLen = value[1];
        _hoogetBuffer
          ..clear()
          ..addAll(value.sublist(2));
        _hoogetLastChunkAt = now;
      } else if (_hoogetExpectedLen > 0 && !isStalePacket) {
        // 续包：处于正常拼包窗口内，直接追加原始字节
        _hoogetBuffer.addAll(value);
        _hoogetLastChunkAt = now;
      } else {
        // 非有效包头且无未超时拼包任务，清理可能残留的过期状态并忽略
        if (isStalePacket) reset();
        return null;
      }

      if (_hoogetExpectedLen > 0 && _hoogetBuffer.length >= _hoogetExpectedLen) {
        final validBytes = _hoogetBuffer.sublist(0, _hoogetExpectedLen);
        reset();
        return validBytes;
      }
      return null;
    } else {
      if (value.length < 2) return null;
      final int totalPackets = value[0];
      final int currentPacketIndex = value[1];
      final List<int> payloadData = value.sublist(2);

      if (totalPackets > 0 && currentPacketIndex > 0 && currentPacketIndex <= totalPackets) {
        // 防丢包卡死：总包数变化，或在已有残包时重新收到第 1 包，立即重置状态机
        if (_junvineExpectedTotal != totalPackets || (currentPacketIndex == 1 && _junvinePackets.isNotEmpty)) {
          reset();
          _junvineExpectedTotal = totalPackets;
        }
        _junvinePackets[currentPacketIndex] = payloadData;

        if (_junvinePackets.length == _junvineExpectedTotal) {
          final List<int> completeBytes = [];
          bool isComplete = true;
          for (int i = 1; i <= _junvineExpectedTotal; i++) {
            if (_junvinePackets.containsKey(i)) {
              completeBytes.addAll(_junvinePackets[i]!);
            } else {
              isComplete = false;
              break;
            }
          }
          reset();
          if (isComplete) return completeBytes;
        }
      }
      return null;
    }
  }
}
