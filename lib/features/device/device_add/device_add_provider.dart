import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/providers/base_provider.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/common/providers/user_provider.dart';
import 'package:fullxpet/core/hardware/ble_exception.dart';
import 'package:fullxpet/core/hardware/bluetooth_manager.dart';
import 'package:fullxpet/locator.dart';
import 'models/ble_packet_codec.dart';
import 'models/discovered_device.dart';
import 'models/provision_state.dart';
import 'repositories/device_add_repository.dart';
import 'services/ble_scan_filter_prefs.dart';
import 'services/wifi_credential_store.dart';
import 'strategies/hooget_provision_strategy.dart';
import 'strategies/junvine_provision_strategy.dart';
import 'strategies/provision_strategy.dart';

typedef ScanResultList = List<ScanResult>;

/// 蓝牙发现与配网会话状态协调器（基于 ProvisionPhase 单一有限状态机）
class DeviceAddProvider extends BaseProvider with WidgetsBindingObserver {
  /// 单包蓝牙写入超时（防止设备突然断电导致 GATT 写操作卡死）
  static const Duration _kBleWriteTimeout = Duration(seconds: 5);

  /// 后台拉取设备周边 Wi-Fi 列表超时上限（不阻塞用户手动输入）
  static const Duration _kWifiListTimeout = Duration(seconds: 12);

  /// 下发配网凭证后等待设备首次 confNotify 回包的超时上限
  static const Duration _kDeviceAckTimeout = Duration(seconds: 15);

  /// 设备连接路由器阶段等待结果的超时上限
  static const Duration _kRouterConnectTimeout = Duration(seconds: 30);

  /// 整体配网会话兜底超时（覆盖下发 + 连路由 + 云端轮询全链路，绝不抢占精准阶段错误）
  static const Duration _kProvisionHardTimeout = Duration(seconds: 120);

  final BluetoothManager _bleManager = locator<BluetoothManager>();
  final DeviceAddRepository _repository = locator<DeviceAddRepository>();
  final WifiCredentialStore _wifiCredentialStore = const WifiCredentialStore();
  final BleScanFilterPrefs _scanFilterPrefs = BleScanFilterPrefs();

  StreamSubscription<BluetoothAdapterState>? _adapterStateSub;
  StreamSubscription<ScanResultList>? _scanResultsSub;
  StreamSubscription<bool>? _scanStateSub;
  StreamSubscription<BluetoothConnectionState>? _connectionStateSub;
  StreamSubscription<BlePacket>? _wifiNotifySub;

  /// 单次蓝牙连接复用的通知流，避免重复调用 subscribeToNotifications
  Stream<BlePacket>? _activeNotifyStream;
  String? _activeNotifyDeviceId;

  /// 当前在途蓝牙等待任务（拉 Wi-Fi 列表 / 下发配网）的断连或关蓝牙快速回调
  void Function(BleException error)? _activeBleAbortCallback;

  /// 当前处于云端绑定阶段时的轮询控制器（供切回前台立即唤醒探测）
  BindPollingController? _activeBindController;

  int _provisionSessionEpoch = 0;
  int _wifiFetchSeq = 0;

  bool _isBluetoothOff = FlutterBluePlus.adapterStateNow == BluetoothAdapterState.off;
  bool _isStartingScan = false;
  bool _isScanning = false;
  List<DiscoveredDevice> _discoveredDevices = [];
  final Set<String> _printedDeviceIds = {};

  DiscoveredDevice? _activeTargetDevice;
  String? _boundDeviceId;
  String? _boundProductId;

  ProvisionPhase _phase = ProvisionPhase.idle;
  WifiListFetchState _wifiListState = WifiListFetchState.idle;
  ProvisionFailure? _failure;

  bool _isBleConnected = false;
  bool _isReconnecting = false;
  List<WifiMap> _deviceWifiList = [];
  double _progress = 0.0;
  final List<String> _provisionLogs = [];

  DeviceAddProvider() {
    WidgetsBinding.instance.addObserver(this);
    _adapterStateSub = FlutterBluePlus.adapterState.listen(_handleAdapterStateChanged);
  }

  S get _s => locator<LocaleProvider>().l10n;

  // ================= 偏好设置与 Wi-Fi 密码安全存储 =================
  bool get filterUnknown => _scanFilterPrefs.filterUnknown;
  String get filterName => _scanFilterPrefs.filterName;
  bool get autoFetchWifi => _scanFilterPrefs.autoFetchWifi;

  Future<void> loadSettings() => _scanFilterPrefs.load();

  Future<void> saveSettings({
    required bool filterUnknown,
    required String filterName,
    required bool autoFetchWifi,
  }) async {
    await _scanFilterPrefs.save(filterUnknown: filterUnknown, filterName: filterName, autoFetchWifi: autoFetchWifi);
    if (isDisposed) return;
    notifyListeners();
    if (!_isBluetoothOff) {
      await startSearchDevices();
    }
  }

  Future<String?> getSavedWifiPassword(String ssid) => _wifiCredentialStore.getPassword(ssid);

  Future<void> saveWifiPassword(String ssid, String password) => _wifiCredentialStore.savePassword(ssid, password);

  Future<void> removeSavedWifiPassword(String ssid) => _wifiCredentialStore.removePassword(ssid);

  // ================= 对外只读状态（单一真相源） =================
  bool get isBluetoothOff => _isBluetoothOff;
  bool get isScanning => _isScanning;
  List<DiscoveredDevice> get discoveredDevices => _discoveredDevices;

  DiscoveredDevice? get activeTargetDevice => _activeTargetDevice;
  String? get boundDeviceId => _boundDeviceId;
  String? get boundProductId => _boundProductId;

  ProvisionPhase get phase => _phase;
  WifiListFetchState get wifiListState => _wifiListState;
  ProvisionFailure? get failure => _failure;

  bool get isBleConnected => _isBleConnected;
  bool get isReconnecting => _isReconnecting;
  List<WifiMap> get deviceWifiList => _deviceWifiList;
  double get progress => _progress;
  List<String> get provisionLogs => _provisionLogs;

  /// 是否处于配网进行中三态（下发凭证 / 连路由器 / 云端绑定）
  bool get isProvisioning =>
      _phase == ProvisionPhase.sendingCredentials ||
      _phase == ProvisionPhase.connectingRouter ||
      _phase == ProvisionPhase.bindingCloud;

  /// 是否正在建立或恢复蓝牙连接（表单主按钮展示连接中态）
  bool get isConnectingBle => _phase == ProvisionPhase.connectingBle || _isReconnecting;

  // ================= 生命周期与手机蓝牙开关实时监听 =================
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state != AppLifecycleState.resumed) return;

    // 1. 处于云端绑定轮询时：回前台立刻打断当前间隔，马上探测设备是否已上线
    if (_phase == ProvisionPhase.bindingCloud) {
      _addLog('检测到回到前台，立即触发云端绑定探测...');
      _activeBindController?.wakeUp();
      return;
    }

    // 2. 处于表单页且蓝牙断开、手机蓝牙未关闭时：静默恢复蓝牙连接
    if (_phase == ProvisionPhase.readyForInput && _activeTargetDevice != null && !_isReconnecting && !_isBluetoothOff) {
      final rawDevice = _activeTargetDevice!.device;
      if (rawDevice != null && (!rawDevice.isConnected || !_isBleConnected)) {
        _addLog('检测到回到前台且蓝牙已断开，开始静默重连...');
        unawaited(reconnectSilently());
      }
    }
  }

  void _handleAdapterStateChanged(BluetoothAdapterState state) {
    if (isDisposed) return;

    if (state == BluetoothAdapterState.off || state == BluetoothAdapterState.turningOff) {
      final bool wasOff = _isBluetoothOff;
      _isBluetoothOff = true;
      _isBleConnected = false;
      _activeNotifyStream = null;
      _activeNotifyDeviceId = null;

      if (_isScanning) {
        _isScanning = false;
        _cancelScanSubscriptions();
      }
      if (_discoveredDevices.isNotEmpty) {
        _discoveredDevices = [];
      }

      if (_phase == ProvisionPhase.idle) {
        _setFailure(BleErrorCode.bluetoothOff);
        return;
      }

      // 云端绑定及成功态已脱离蓝牙，绝不打断
      if (_phase == ProvisionPhase.bindingCloud || _phase == ProvisionPhase.succeeded) {
        if (!wasOff) {
          _addLog('手机蓝牙已关闭（当前处于云端阶段，不受影响）');
        }
        notifyListeners();
        return;
      }

      _addLog('检测到手机蓝牙已关闭', isError: true);
      _cancelWifiFetch();
      const btOffError = BleException(BleErrorCode.bluetoothOff);

      if (_activeBleAbortCallback != null) {
        _activeBleAbortCallback!.call(btOffError);
      } else {
        if (_phase == ProvisionPhase.connectingBle) {
          _phase = ProvisionPhase.readyForInput;
        }
        _setFailure(BleErrorCode.bluetoothOff);
      }
      return;
    }

    if (state == BluetoothAdapterState.on) {
      final bool wasOff = _isBluetoothOff;
      _isBluetoothOff = false;

      if (_failure?.isBluetoothOff == true) {
        _clearFailure(notify: false);
      }

      if (wasOff) {
        if (_phase == ProvisionPhase.idle) {
          notifyListeners();
          unawaited(startSearchDevices());
          return;
        }
        if (_phase == ProvisionPhase.readyForInput &&
            _activeTargetDevice != null &&
            !_isBleConnected &&
            !_isReconnecting) {
          _addLog('检测到手机蓝牙已开启，尝试自动重连设备...');
          notifyListeners();
          unawaited(reconnectSilently());
          return;
        }
      }
      notifyListeners();
    }
  }

  // ================= 错误与日志统一管理 =================
  void _setFailure(BleErrorCode? code, {String? message}) {
    final String resolvedMsg = message ?? (code != null ? _mapBleErrorCode(code) : _s.provisionErrorOrTimeout);
    _failure = ProvisionFailure(code: code, message: resolvedMsg);
    setError(resolvedMsg, showToast: false);
  }

  void _clearFailure({bool notify = true}) {
    final bool hadFailure = _failure != null || hasError;
    _failure = null;
    clearError();
    if (notify && hadFailure) {
      notifyListeners();
    }
  }

  /// 将结构化 BLE 错误码映射为当前界面语言精准文案
  String _mapBleErrorCode(BleErrorCode code) {
    return switch (code) {
      BleErrorCode.permissionDenied => _s.bluetoothPermissionDenied,
      BleErrorCode.bluetoothOff => _s.bleTurnedOff,
      BleErrorCode.deviceNotConnected => _s.bleDisconnected,
      BleErrorCode.characteristicNotFound => _s.bleCharacteristicNotFound,
      BleErrorCode.payloadTooLarge => _s.blePayloadTooLarge,
      BleErrorCode.wifiListFormatInvalid => _s.provisionErrorOrTimeout,
      BleErrorCode.bindNoProductId => _s.bindNoProductId,
      BleErrorCode.bindTimeout => _s.bindTimeout,
      BleErrorCode.bindFailed => _s.bindFailed,
      BleErrorCode.wifiPasswordError => _s.wifiPasswordError,
      BleErrorCode.wifiApNotFound => _s.wifiApNotFound,
      BleErrorCode.wifiWeakSignal => _s.wifiWeakSignal,
      BleErrorCode.wifiConnectFailed => _s.wifiConnectFailed,
      BleErrorCode.networkInterrupted => _s.networkInterrupted,
      BleErrorCode.deviceNoResponse => _s.deviceNoResponse,
      BleErrorCode.routerConnectTimeout => _s.routerConnectTimeout,
    };
  }

  /// 统一将底层异常归因为结构化错误码 + 友好多语言提示
  ({BleErrorCode? code, String message}) _resolveError(Object error) {
    if (error is BleException) {
      return (code: error.code, message: _mapBleErrorCode(error.code));
    }
    if (error is TimeoutException) {
      return (code: null, message: _s.provisionErrorOrTimeout);
    }
    final lower = error.toString().toLowerCase();
    if (lower.contains('bluetooth must be turned on') || lower.contains('adapter is off')) {
      return (code: BleErrorCode.bluetoothOff, message: _mapBleErrorCode(BleErrorCode.bluetoothOff));
    }
    if (lower.contains('not connected') ||
        lower.contains('disconnected') ||
        lower.contains('fbp-code: 6') ||
        lower.contains('gatt')) {
      return (code: BleErrorCode.deviceNotConnected, message: _mapBleErrorCode(BleErrorCode.deviceNotConnected));
    }
    return (code: null, message: _s.provisionErrorOrTimeout);
  }

  void _addLog(String msg, {bool isHighlight = false, bool isError = false}) {
    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    String prefix = '';
    if (isError) {
      prefix = '❌ ';
    } else if (isHighlight) {
      prefix = '🟢 ';
    }

    _provisionLogs.insert(0, '[$timeStr] $prefix$msg');
    notifyListeners();
  }

  void clearLogs() {
    _provisionLogs.clear();
    notifyListeners();
  }

  String _shortUuid(String fullUuid) {
    if (fullUuid.length >= 8) {
      return fullUuid.substring(4, 8).toLowerCase();
    }
    return fullUuid;
  }

  String _decodeLogBytes(List<int> bytes) {
    try {
      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return bytes.join(', ');
    }
  }

  // ================= 蓝牙连接与通知流基础管理 =================
  void selectTargetDevice(DiscoveredDevice device) {
    _activeTargetDevice = device;
  }

  Future<Stream<BlePacket>> _ensureNotifyStream(String deviceId) async {
    if (_activeNotifyStream != null && _activeNotifyDeviceId == deviceId) {
      return _activeNotifyStream!;
    }
    final stream = await _bleManager.subscribeToNotifications(deviceId: deviceId);
    _activeNotifyStream = stream;
    _activeNotifyDeviceId = deviceId;
    return stream;
  }

  Future<void> _releaseNotifyStream({String? deviceId}) async {
    final targetId = deviceId ?? _activeNotifyDeviceId;
    _activeNotifyStream = null;
    _activeNotifyDeviceId = null;
    if (targetId != null && targetId.isNotEmpty) {
      try {
        await _bleManager.unsubscribeFromNotifications(deviceId: targetId);
      } catch (_) {}
    }
  }

  void _attachConnectionListener(BluetoothDevice rawDevice) {
    _connectionStateSub?.cancel();
    _connectionStateSub = rawDevice.connectionState.listen((state) {
      if (isDisposed) return;
      if (state == BluetoothConnectionState.disconnected) {
        if (_isBleConnected) {
          _handleUnexpectedBleDisconnect();
        }
      } else if (state == BluetoothConnectionState.connected) {
        _isBleConnected = true;
      }
    });
  }

  void _handleUnexpectedBleDisconnect() {
    _isBleConnected = false;
    _activeNotifyStream = null;
    _activeNotifyDeviceId = null;

    if (_phase == ProvisionPhase.bindingCloud || _phase == ProvisionPhase.succeeded) {
      _addLog('蓝牙已断开（已进入云端注册阶段，不受影响）');
      return;
    }

    final BleException disconnectErr = _isBluetoothOff
        ? const BleException(BleErrorCode.bluetoothOff)
        : const BleException(BleErrorCode.deviceNotConnected);

    if (_phase == ProvisionPhase.readyForInput) {
      _cancelWifiFetch(markFailed: _wifiListState == WifiListFetchState.loading);
      _addLog('蓝牙连接已断开（点击主按钮或回前台将自动重连）');
      _activeBleAbortCallback?.call(disconnectErr);
      notifyListeners();
      return;
    }

    if (_phase == ProvisionPhase.connectingBle ||
        _phase == ProvisionPhase.sendingCredentials ||
        _phase == ProvisionPhase.connectingRouter) {
      _addLog('配网阶段检测到蓝牙断开', isError: true);
      _activeBleAbortCallback?.call(disconnectErr);
    }
  }

  /// 静默或显式重连当前目标设备
  Future<bool> reconnectSilently({bool isManual = false}) async {
    final targetDevice = _activeTargetDevice;
    final rawDevice = targetDevice?.device;
    if (isDisposed ||
        targetDevice == null ||
        rawDevice == null ||
        (_phase != ProvisionPhase.readyForInput && _phase != ProvisionPhase.connectingBle)) {
      return false;
    }
    if (_isReconnecting) return false;

    if (!_isBluetoothOff && rawDevice.isConnected && _isBleConnected && _activeNotifyStream != null) {
      return true;
    }

    final int epoch = _provisionSessionEpoch;
    _isReconnecting = true;
    if (isManual) _clearFailure(notify: false);
    notifyListeners();

    try {
      final adapterState = await FlutterBluePlus.adapterState.first.timeout(
        const Duration(seconds: 2),
        onTimeout: () => BluetoothAdapterState.unknown,
      );
      if (isDisposed || epoch != _provisionSessionEpoch) return false;

      if (adapterState != BluetoothAdapterState.on) {
        _isBluetoothOff = true;
        _isBleConnected = false;
        _addLog('重连失败：手机蓝牙未开启', isError: true);
        _setFailure(BleErrorCode.bluetoothOff);
        return false;
      }
      _isBluetoothOff = false;

      await _releaseNotifyStream(deviceId: targetDevice.id);
      _bleManager.keepConnectionInBackground = true;
      final ok = await _bleManager
          .connectToDevice(rawDevice)
          .timeout(const Duration(seconds: 10), onTimeout: () => false);
      if (isDisposed || epoch != _provisionSessionEpoch) return false;

      if (!ok) {
        _isBleConnected = false;
        _addLog('蓝牙重连失败', isError: true);
        if (isManual) {
          _setFailure(BleErrorCode.deviceNotConnected, message: _s.reconnectFailed);
        }
        return false;
      }

      _isBleConnected = true;
      _attachConnectionListener(rawDevice);
      if (isDisposed || epoch != _provisionSessionEpoch) return false;

      await _ensureNotifyStream(targetDevice.id);
      if (isDisposed || epoch != _provisionSessionEpoch) return false;

      if (_failure?.isBleDisconnected == true || _failure?.isBluetoothOff == true) {
        _clearFailure(notify: false);
      }
      _addLog('蓝牙重连成功', isHighlight: true);
      return true;
    } catch (e) {
      _isBleConnected = false;
      _addLog('蓝牙重连异常: $e', isError: true);
      if (isManual) {
        final resolved = _resolveError(e);
        _setFailure(resolved.code, message: resolved.message);
      }
      return false;
    } finally {
      if (!isDisposed && epoch == _provisionSessionEpoch) {
        _isReconnecting = false;
        notifyListeners();
      }
    }
  }

  // ================= 搜索设备阶段 =================
  void _cancelScanSubscriptions() {
    _scanResultsSub?.cancel();
    _scanStateSub?.cancel();
    _scanResultsSub = null;
    _scanStateSub = null;
  }

  Future<void> _stopSearchDevices() async {
    if (_isScanning) {
      await _bleManager.stopScan();
    }
  }

  Future<void> startSearchDevices() async {
    if (_isStartingScan) return;
    _isStartingScan = true;

    try {
      await loadSettings();
      if (isDisposed) return;

      _clearFailure(notify: false);
      _discoveredDevices.clear();
      _printedDeviceIds.clear();
      _cancelScanSubscriptions();

      unawaited(
        _repository.fetchProductList().then((products) {
          if (isDisposed) return;
          if (products.isNotEmpty && _discoveredDevices.isNotEmpty) {
            _discoveredDevices = _discoveredDevices.map((d) {
              final matched = d.hasShortPid
                  ? _repository.findProductByShortId(d.shortPid)
                  : _repository.findProductByFullId(d.pid);
              return d.applyProductInfo(matched);
            }).toList();
            notifyListeners();
          }
        }),
      );

      final hasPermission = await _bleManager.checkAndRequestPermissions();
      if (isDisposed) return;
      if (!hasPermission) {
        _setFailure(BleErrorCode.permissionDenied);
        return;
      }

      if (Platform.isAndroid) {
        try {
          await FlutterBluePlus.turnOn();
        } catch (_) {}
      }

      try {
        final state = await FlutterBluePlus.adapterState
            .firstWhere((s) => s == BluetoothAdapterState.on)
            .timeout(const Duration(seconds: 3));
        if (state != BluetoothAdapterState.on) {
          throw const BleException(BleErrorCode.bluetoothOff);
        }
        _isBluetoothOff = false;
      } catch (_) {
        if (!isDisposed) {
          _isBluetoothOff = true;
          _setFailure(BleErrorCode.bluetoothOff);
        }
        return;
      }

      if (isDisposed) return;
      _isScanning = true;
      notifyListeners();

      try {
        await _bleManager.startScan(targetChipType: '', timeout: const Duration(seconds: 15));
      } on BleException catch (e) {
        if (!isDisposed) {
          _isScanning = false;
          _setFailure(e.code);
        }
        return;
      } catch (_) {
        if (!isDisposed) {
          _isScanning = false;
          _setFailure(null, message: _s.scanFailed);
        }
        return;
      }

      _scanResultsSub = _bleManager.scanResults.listen((results) {
        if (isDisposed || _isBluetoothOff) return;
        final Map<String, ScanResult> rawResultMap = {};
        final Map<String, DiscoveredDevice> map = {};

        for (final r in results) {
          final id = r.device.remoteId.toString();
          final name = r.device.platformName.isNotEmpty
              ? r.device.platformName
              : (r.advertisementData.advName.isNotEmpty ? r.advertisementData.advName : 'Unknown Device');

          rawResultMap[id] = r;

          String parsedMac = '';
          String parsedShortPid = '';

          r.advertisementData.manufacturerData.forEach((vendorId, bytes) {
            final int b1 = vendorId & 0xFF;
            final int b2 = (vendorId >> 8) & 0xFF;
            final List<int> fullAdvBytes = [b1, b2, ...bytes];

            if (fullAdvBytes.length >= 11) {
              try {
                parsedShortPid = fullAdvBytes
                    .sublist(3, 5)
                    .map((b) => b.toRadixString(16).padLeft(2, '0'))
                    .join('')
                    .toLowerCase();
                parsedMac = fullAdvBytes
                    .sublist(5, 11)
                    .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
                    .join(':');
              } catch (_) {}
            }
          });

          if (parsedMac.isEmpty && RegExp(r'^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$').hasMatch(id)) {
            parsedMac = id.toUpperCase();
          }

          map[id] = _repository.buildDiscoveredDevice(
            id: id,
            name: name,
            rssi: r.rssi,
            device: r.device,
            parsedMac: parsedMac,
            parsedShortPid: parsedShortPid,
          );
        }

        _discoveredDevices = map.values.where(_scanFilterPrefs.matches).toList()
          ..sort((a, b) => b.rssi.compareTo(a.rssi));

        for (final device in _discoveredDevices) {
          if (!_printedDeviceIds.contains(device.id)) {
            _printedDeviceIds.add(device.id);
            final rawScanResult = rawResultMap[device.id];
            if (rawScanResult != null) {
              _printScanResultDetails(rawScanResult, device);
            }
          }
        }

        notifyListeners();
      });

      _scanStateSub = _bleManager.isScanningStream.listen((scanning) {
        if (!scanning && _isScanning) {
          _isScanning = false;
          _cancelScanSubscriptions();
          notifyListeners();
        }
      });
    } finally {
      _isStartingScan = false;
    }
  }

  void _printScanResultDetails(ScanResult r, DiscoveredDevice parsedDevice) {
    final adv = r.advertisementData;
    debugPrint('╔══════════════════════════════════════════════════════════');
    debugPrint('║ 【扫描列表设备广播详情】原始名: ${parsedDevice.name} -> 展示名: ${parsedDevice.displayName} | 信号: ${r.rssi} dBm');
    debugPrint('║ • 标记配网方式 : ${parsedDevice.provisionMode.name}');
    debugPrint('║ • 短产品ID     : ${parsedDevice.shortPid.isEmpty ? '无(走hooget名称映射)' : parsedDevice.shortPid}');
    debugPrint('║ • 完整产品PID  : ${parsedDevice.pid.isEmpty ? '暂未匹配' : parsedDevice.pid}');
    debugPrint('║ • 广播解析MAC  : ${parsedDevice.mac}');
    debugPrint('║ • 网络图标URL  : ${parsedDevice.iconUrl ?? '未命中(使用保底图标)'}');
    if (adv.manufacturerData.isNotEmpty) {
      adv.manufacturerData.forEach((vendorId, bytes) {
        final int b1 = vendorId & 0xFF;
        final int b2 = (vendorId >> 8) & 0xFF;
        final List<int> fullAdvBytes = [b1, b2, ...bytes];
        final String fullHex = fullAdvBytes.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(' ');
        debugPrint('║ • 完整广播HEX  : [$fullHex]');
      });
    }
    debugPrint('╚══════════════════════════════════════════════════════════');
  }

  // ================= BLE 分包下发（含逐包验连与单包超时） =================
  Future<void> _sendBleJson(
    DiscoveredDevice targetDevice,
    WifiMap jsonMap,
    BlePacketCodec codec, {
    bool Function()? isCancelled,
  }) async {
    if (_isBluetoothOff) {
      throw const BleException(BleErrorCode.bluetoothOff);
    }
    if (targetDevice.device == null || !_isBleConnected || !targetDevice.device!.isConnected) {
      throw const BleException(BleErrorCode.deviceNotConnected);
    }

    final packets = codec.encode(jsonMap);
    if (packets.isEmpty) return;

    _addLog('下发数据(${targetDevice.provisionMode.name}): 共 ${packets.length} 包');
    for (final packet in packets) {
      if (isCancelled?.call() == true) return;
      if (_isBluetoothOff) {
        throw const BleException(BleErrorCode.bluetoothOff);
      }
      if (!_isBleConnected || targetDevice.device == null || !targetDevice.device!.isConnected) {
        throw const BleException(BleErrorCode.deviceNotConnected);
      }
      await _bleManager.writeData(deviceId: targetDevice.id, data: packet).timeout(_kBleWriteTimeout);
      await Future.delayed(const Duration(milliseconds: 15));
    }
  }

  // ================= 阶段一：连接设备并后台拉取周边 Wi-Fi（非阻塞表单） =================
  Future<bool> prepareAndFetchWifi(DiscoveredDevice targetDevice) async {
    await _stopSearchDevices();
    _cancelWifiFetch();
    await _releaseNotifyStream();

    final int sessionEpoch = ++_provisionSessionEpoch;
    clearLogs();
    _clearFailure(notify: false);
    _activeTargetDevice = targetDevice;
    _boundDeviceId = null;
    _boundProductId = null;
    _phase = ProvisionPhase.connectingBle;
    _wifiListState = WifiListFetchState.idle;
    _progress = 0.05;
    _isBleConnected = false;
    _isReconnecting = false;
    _deviceWifiList = [];
    notifyListeners();

    _addLog(
      '配网方式: ${targetDevice.provisionMode.name} (短ID:${targetDevice.shortPid}, PID:${targetDevice.pid})',
      isHighlight: true,
    );

    if (_isBluetoothOff || FlutterBluePlus.adapterStateNow == BluetoothAdapterState.off) {
      _isBluetoothOff = true;
      _phase = ProvisionPhase.readyForInput;
      _progress = 0.0;
      _addLog('手机蓝牙未开启，无法连接设备', isError: true);
      _setFailure(BleErrorCode.bluetoothOff);
      return false;
    }

    // 进入配网底窗期间开启蓝牙后台保活，避免用户切出去复制 Wi-Fi 密码时被 App 主动断开
    _bleManager.keepConnectionInBackground = true;
    _addLog('设备开始连接');

    final connectSuccess = await _bleManager.connectToDevice(targetDevice.device!);
    if (isDisposed || sessionEpoch != _provisionSessionEpoch) return false;

    if (!connectSuccess) {
      _phase = ProvisionPhase.readyForInput;
      _progress = 0.0;
      final BleErrorCode errCode = _isBluetoothOff ? BleErrorCode.bluetoothOff : BleErrorCode.deviceNotConnected;
      _addLog(_mapBleErrorCode(errCode), isError: true);
      _setFailure(errCode);
      return false;
    }

    _isBleConnected = true;
    _progress = 0.15;
    _addLog('蓝牙底层连接成功', isHighlight: true);
    _attachConnectionListener(targetDevice.device!);

    try {
      // 直接复用 connectToDevice 已发现的服务，避免重复 discoverServices 引发 GATT 抖动
      List<BluetoothService> services = targetDevice.device!.servicesList;
      if (services.isEmpty) {
        services = await targetDevice.device!.discoverServices();
      }
      if (isDisposed || sessionEpoch != _provisionSessionEpoch) return false;

      for (final service in services) {
        final String sUuid = _shortUuid(service.uuid.toString());
        _addLog('寻找到服务$sUuid');
        for (final characteristic in service.characteristics) {
          final String cUuid = _shortUuid(characteristic.uuid.toString());
          _addLog('寻找到子服务${cUuid}true');
        }
      }
      _addLog('获取服务成功');

      await _ensureNotifyStream(targetDevice.id);
      if (isDisposed || sessionEpoch != _provisionSessionEpoch) return false;

      _progress = 0.25;
      _phase = ProvisionPhase.readyForInput;
      _addLog('特征值订阅成功，可输入 Wi-Fi 信息', isHighlight: true);
      notifyListeners();

      // 在后台并行拉取周边 Wi-Fi 列表，不再阻塞用户填写与下发
      if (autoFetchWifi) {
        unawaited(fetchDeviceWifiList());
      } else {
        _addLog('已关闭设备自动扫描 Wi-Fi，可手动输入或使用当前手机网络');
      }
      return true;
    } catch (e) {
      if (isDisposed || sessionEpoch != _provisionSessionEpoch) return false;
      _phase = ProvisionPhase.readyForInput;
      final resolved = _resolveError(e);
      _addLog('通道初始化失败: ${resolved.message}', isError: true);
      _setFailure(resolved.code, message: resolved.message);
      return false;
    }
  }

  void _cancelWifiFetch({bool markFailed = false}) {
    _wifiFetchSeq++;
    _wifiNotifySub?.cancel();
    _wifiNotifySub = null;
    if (markFailed && _wifiListState == WifiListFetchState.loading) {
      _wifiListState = WifiListFetchState.failed;
    }
  }

  /// 后台拉取或手动刷新设备周边 Wi-Fi 列表（超时 12 秒，失败仅标记列表态，不阻塞主表单）
  Future<void> fetchDeviceWifiList() async {
    final targetDevice = _activeTargetDevice;
    if (isDisposed ||
        targetDevice == null ||
        _phase != ProvisionPhase.readyForInput ||
        _wifiListState == WifiListFetchState.loading) {
      return;
    }

    if (_isBluetoothOff) {
      _setFailure(BleErrorCode.bluetoothOff);
      return;
    }

    if (!_isBleConnected || !(targetDevice.device?.isConnected ?? false)) {
      final reconnected = await reconnectSilently(isManual: true);
      if (!reconnected || isDisposed || _phase != ProvisionPhase.readyForInput) {
        return;
      }
    }

    final int fetchSeq = ++_wifiFetchSeq;
    final int sessionEpoch = _provisionSessionEpoch;
    bool isStale() =>
        isDisposed ||
        fetchSeq != _wifiFetchSeq ||
        sessionEpoch != _provisionSessionEpoch ||
        _phase != ProvisionPhase.readyForInput;

    _wifiListState = WifiListFetchState.loading;
    notifyListeners();

    final Completer<void> wifiCompleter = Completer();
    unawaited(wifiCompleter.future.catchError((Object _) {}));

    void onWifiAbort(BleException err) {
      if (!wifiCompleter.isCompleted) {
        wifiCompleter.completeError(err);
      }
    }

    try {
      final stream = await _ensureNotifyStream(targetDevice.id);
      if (isStale()) return;

      _activeBleAbortCallback = onWifiAbort;
      final BlePacketCodec codec = BlePacketCodec(mode: targetDevice.provisionMode);

      _wifiNotifySub?.cancel();
      _wifiNotifySub = stream.listen((value) {
        if (isStale()) return;
        final completeBytes = codec.onReceiveChunk(value);
        if (completeBytes == null) return;

        try {
          final String jsonStr = utf8.decode(completeBytes);
          final dynamic data = jsonDecode(jsonStr);
          if (data is! Map) return;

          if (data['method'] == 'devConfSsidRsp') {
            final dynamic rawList = data['list'];
            if (rawList is List) {
              final List<WifiMap> parsed = [];
              for (final item in rawList) {
                if (item is List && item.isNotEmpty) {
                  final String ssid = item[0]?.toString().trim() ?? '';
                  if (ssid.isEmpty) continue;
                  final int channel = item.length > 1 ? (int.tryParse(item[1]?.toString() ?? '') ?? 1) : 1;
                  final int rssi = item.length > 2 ? (int.tryParse(item[2]?.toString() ?? '') ?? -70) : -70;
                  parsed.add({'ssid': ssid, 'channel': channel, 'rssi': rssi});
                }
              }
              parsed.sort((a, b) => (b['rssi'] as int).compareTo(a['rssi'] as int));
              _deviceWifiList = parsed;
              final ssidNames = _deviceWifiList.map((e) => e['ssid']).join(', ');
              _addLog('共解析出 ${_deviceWifiList.length} 条可用网络: $ssidNames');
              if (!wifiCompleter.isCompleted) wifiCompleter.complete();
            } else {
              if (!wifiCompleter.isCompleted) {
                wifiCompleter.completeError(const BleException(BleErrorCode.wifiListFormatInvalid));
              }
            }
          } else {
            _addLog('来自ff01 [${_decodeLogBytes(completeBytes)}]');
          }
        } catch (e) {
          _addLog('Wi-Fi 列表 JSON 解析异常: $e', isError: true);
        }
      });

      _addLog('正在获取设备周边 Wi-Fi 列表...');
      await _sendBleJson(targetDevice, {'method': 'devConfSsidGet'}, codec, isCancelled: isStale);
      if (isStale()) return;

      await wifiCompleter.future.timeout(_kWifiListTimeout);
      if (isStale()) return;

      _wifiListState = _deviceWifiList.isNotEmpty ? WifiListFetchState.loaded : WifiListFetchState.failed;
      _addLog('周边网络列表获取完成', isHighlight: true);
    } catch (e) {
      if (isStale()) return;
      _wifiListState = WifiListFetchState.failed;
      if (e is BleException && e.code == BleErrorCode.bluetoothOff) {
        _addLog('获取 Wi-Fi 列表中断：手机蓝牙已关闭', isError: true);
        _setFailure(BleErrorCode.bluetoothOff);
      } else if (e is BleException && e.code == BleErrorCode.characteristicNotFound) {
        _addLog(_mapBleErrorCode(e.code), isError: true);
        _setFailure(e.code);
      } else {
        _addLog('获取周边 Wi-Fi 列表超时或中断，仍可手动输入 Wi-Fi 名称', isError: true);
      }
    } finally {
      if (identical(_activeBleAbortCallback, onWifiAbort)) {
        _activeBleAbortCallback = null;
      }
      _wifiNotifySub?.cancel();
      _wifiNotifySub = null;
      if (!isDisposed && sessionEpoch == _provisionSessionEpoch) {
        notifyListeners();
      }
    }
  }

  // ================= 阶段二：下发凭证 -> 连路由器 -> 云端绑定 =================
  Future<bool> startWifiProvisioning(
    String ssid,
    String password,
    DiscoveredDevice targetDevice, {
    bool rememberPassword = true,
  }) async {
    final String cleanSsid = ssid.trim();
    if (cleanSsid.isEmpty || password.isEmpty) {
      _setFailure(null, message: _s.wifiOrPasswordEmpty);
      return false;
    }

    if (_isBluetoothOff || FlutterBluePlus.adapterStateNow == BluetoothAdapterState.off) {
      _isBluetoothOff = true;
      _setFailure(BleErrorCode.bluetoothOff);
      return false;
    }

    // 取消可能仍在进行的后台 Wi-Fi 列表拉取，避免监听冲突
    _cancelWifiFetch();

    // 一步到位自动重连：若当前蓝牙断开，点击开始配网后自动先重连再下发
    if (targetDevice.device == null || !_isBleConnected || !targetDevice.device!.isConnected) {
      _addLog('下发前检测到蓝牙未连接，自动尝试重连...');
      final reconnected = await reconnectSilently(isManual: true);
      if (!reconnected || isDisposed) {
        return false;
      }
    }

    final int sessionEpoch = ++_provisionSessionEpoch;
    bool isFinished = false;
    bool isSessionCancelled() => isDisposed || isFinished || sessionEpoch != _provisionSessionEpoch;

    _clearFailure(notify: false);
    _phase = ProvisionPhase.sendingCredentials;
    _progress = 0.45;
    _bleManager.keepConnectionInBackground = true;
    notifyListeners();

    if (_repository.cachedProducts.isEmpty) {
      await _repository.fetchProductList();
    }
    if (isSessionCancelled()) return false;

    _addLog('拉取云端注册配置');
    final cloudRegisterUrl = await _repository.getDeviceMqttRui(mode: targetDevice.provisionMode);
    if (isSessionCancelled()) return false;
    _addLog('下发请求地址:$cloudRegisterUrl');

    if (cloudRegisterUrl == null) {
      _addLog('获取云端注册参数失败', isError: true);
      _phase = ProvisionPhase.readyForInput;
      _setFailure(null, message: _s.cloudConfigFailed);
      return false;
    }

    final currentUser = locator<UserProvider>().user;
    final currentUserId = currentUser.userId.trim();
    final String provisionUuid = currentUserId.isNotEmpty ? currentUserId : '9527';

    int channel = 1;
    for (final w in _deviceWifiList) {
      if (w['ssid'] == cleanSsid) {
        channel = (w['channel'] as num?)?.toInt() ?? 1;
        break;
      }
    }

    final int timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final int timeOffset = DateTime.now().timeZoneOffset.inSeconds;

    StreamSubscription<BlePacket>? notifySub;
    final Completer<bool> completer = Completer();
    unawaited(completer.future.catchError((Object _) => false));

    Timer? ackTimeoutTimer;
    Timer? routerConnectTimer;
    bool hasReceivedDeviceNotify = false;

    void cancelStageTimers() {
      ackTimeoutTimer?.cancel();
      ackTimeoutTimer = null;
      routerConnectTimer?.cancel();
      routerConnectTimer = null;
    }

    final BlePacketCodec codec = BlePacketCodec(mode: targetDevice.provisionMode);
    final ProvisionStrategy strategy = targetDevice.provisionMode == ProvisionMode.hooget
        ? HoogetProvisionStrategy()
        : JunvineProvisionStrategy();

    late final ProvisionSessionContext strategyContext;
    strategyContext = ProvisionSessionContext(
      targetDevice: targetDevice,
      repository: _repository,
      isCancelled: isSessionCancelled,
      addLog: _addLog,
      attachBindController: (controller) {
        if (!isSessionCancelled()) {
          _activeBindController = controller;
        }
      },
      updateState:
          ({
            ProvisionPhase? phase,
            double? progress,
            String? boundDeviceId,
            String? boundProductId,
            bool clearErr = false,
            bool notify = true,
          }) {
            if (isSessionCancelled()) return;
            if (clearErr) _clearFailure(notify: false);
            if (progress != null) _progress = progress;
            if (phase != null) {
              _phase = phase;
              if (phase == ProvisionPhase.connectingRouter) {
                ackTimeoutTimer?.cancel();
                ackTimeoutTimer = null;
                routerConnectTimer?.cancel();
                routerConnectTimer = Timer(_kRouterConnectTimeout, () {
                  if (isSessionCancelled() || _phase != ProvisionPhase.connectingRouter) {
                    return;
                  }
                  _addLog('设备连接路由器超时（${_kRouterConnectTimeout.inSeconds}s 无响应）', isError: true);
                  if (!completer.isCompleted) {
                    completer.completeError(const BleException(BleErrorCode.routerConnectTimeout));
                  }
                });
              } else if (phase == ProvisionPhase.bindingCloud) {
                // 已进入云端绑定阶段：彻底脱离蓝牙，关闭蓝牙超时并释放后台保活标记
                cancelStageTimers();
                _bleManager.keepConnectionInBackground = false;
              }
            }
            if (boundDeviceId != null) _boundDeviceId = boundDeviceId;
            if (boundProductId != null) _boundProductId = boundProductId;
            if (notify) notifyListeners();
          },
      complete: (ok) {
        if (!completer.isCompleted) completer.complete(ok);
      },
      completeError: (err) {
        if (!completer.isCompleted) completer.completeError(err);
      },
    );

    void onProvisionBleAbort(BleException err) {
      if (isSessionCancelled() || strategy.isBindingStarted || _phase == ProvisionPhase.bindingCloud) {
        return;
      }

      // 手机蓝牙被关闭且设备尚未确认收到凭证：直接明确提示手机蓝牙已关闭
      if (err.code == BleErrorCode.bluetoothOff && !hasReceivedDeviceNotify) {
        if (!completer.isCompleted) completer.completeError(err);
        return;
      }

      // 其余情况（含设备切 Wi-Fi 主动断蓝牙、设备断电等）交由协议策略按是否已拿到确认+MAC 精准裁决
      strategy.handleBleDisconnected(strategyContext);
    }

    try {
      final stream = await _ensureNotifyStream(targetDevice.id);
      if (isSessionCancelled()) return false;

      _activeBleAbortCallback = onProvisionBleAbort;

      notifySub = stream.listen((value) {
        if (isSessionCancelled()) return;
        final completeBytes = codec.onReceiveChunk(value);
        if (completeBytes == null) return;

        try {
          final String jsonStr = utf8.decode(completeBytes);
          final dynamic decodedJson = jsonDecode(jsonStr);

          final WifiMap? data = (decodedJson is List && decodedJson.isNotEmpty)
              ? Map<String, dynamic>.from(decodedJson.first as Map)
              : (decodedJson is Map ? Map<String, dynamic>.from(decodedJson) : null);

          if (data == null) return;

          if (data['payload'] is Map && data['payload']['msg'] != null) {
            _addLog('来自ff01 设备消息: ${data['payload']['msg']}');
          }

          if (data['method'] == 'confNotify' && data['payload'] is Map) {
            if (!hasReceivedDeviceNotify) {
              hasReceivedDeviceNotify = true;
              ackTimeoutTimer?.cancel();
              ackTimeoutTimer = null;
            }
            strategy.handleConfNotify(Map<String, dynamic>.from(data['payload'] as Map), strategyContext);
          }
        } catch (e) {
          _addLog('配网响应解析异常: $e', isError: true);
        }
      });

      _addLog('下发配网数据');
      await _sendBleJson(
        targetDevice,
        strategy.buildDevConfCommand(
          ssid: cleanSsid,
          password: password,
          channel: channel,
          uuid: provisionUuid,
          timestamp: timestamp,
          url: cloudRegisterUrl,
          timeOffset: timeOffset,
        ),
        codec,
        isCancelled: isSessionCancelled,
      );
      if (isSessionCancelled()) return false;

      // 数据下发完成后若设备尚未回包，启动 15s 首次应答超时（防设备静默断电/死机空等）
      if (!hasReceivedDeviceNotify && _phase == ProvisionPhase.sendingCredentials) {
        ackTimeoutTimer = Timer(_kDeviceAckTimeout, () {
          if (isSessionCancelled() || hasReceivedDeviceNotify || _phase != ProvisionPhase.sendingCredentials) {
            return;
          }
          _addLog('下发后设备未响应（${_kDeviceAckTimeout.inSeconds}s 超时）', isError: true);
          if (!completer.isCompleted) {
            completer.completeError(const BleException(BleErrorCode.deviceNoResponse));
          }
        });
      }

      return await completer.future.timeout(_kProvisionHardTimeout);
    } catch (e) {
      if (isSessionCancelled()) return false;
      _phase = ProvisionPhase.readyForInput;
      final resolved = _resolveError(e);
      _addLog('配网中断: ${resolved.message}', isError: true);
      _setFailure(resolved.code, message: resolved.message);
      return false;
    } finally {
      cancelStageTimers();
      if (identical(_activeBleAbortCallback, onProvisionBleAbort)) {
        _activeBleAbortCallback = null;
      }
      _activeBindController = null;
      strategy.dispose();
      notifySub?.cancel();

      final bool completedSuccessfully =
          !isSessionCancelled() &&
          _failure == null &&
          _phase == ProvisionPhase.bindingCloud &&
          (_boundDeviceId?.isNotEmpty ?? false);
      isFinished = true;

      if (completedSuccessfully) {
        _bleManager.keepConnectionInBackground = false;
        await _releaseNotifyStream(deviceId: targetDevice.id);
        if (rememberPassword) {
          await saveWifiPassword(cleanSsid, password);
        } else {
          await removeSavedWifiPassword(cleanSsid);
        }
        _phase = ProvisionPhase.succeeded;
        _progress = 1.0;
        notifyListeners();
      }
    }
  }

  // ================= 释放与退出恢复 =================
  /// 配网成功后释放蓝牙连接，让设备顺利切换到 Wi-Fi 模式（不再重新扫描）
  Future<void> disconnectAfterProvisioning() async {
    _bleManager.keepConnectionInBackground = false;
    _cancelWifiFetch();
    _activeBindController?.cancel();
    _activeBindController = null;
    try {
      await _releaseNotifyStream();
      await _bleManager.disconnectActiveDevice();
    } catch (e) {
      debugPrint('配网完成后释放蓝牙异常: $e');
    }
  }

  /// 未配网成功关闭底窗时，重置会话状态；仅在手机蓝牙开启时恢复搜索
  void resetStateForRescan() {
    _provisionSessionEpoch++;
    _bleManager.keepConnectionInBackground = false;
    _activeBleAbortCallback = null;
    _activeBindController?.cancel();
    _activeBindController = null;
    _cancelWifiFetch();
    _connectionStateSub?.cancel();
    _connectionStateSub = null;
    final String? prevNotifyId = _activeNotifyDeviceId;
    _activeNotifyStream = null;
    _activeNotifyDeviceId = null;

    _activeTargetDevice = null;
    _boundDeviceId = null;
    _boundProductId = null;
    _isBleConnected = false;
    _isReconnecting = false;
    _phase = ProvisionPhase.idle;
    _wifiListState = WifiListFetchState.idle;
    _progress = 0.0;
    _deviceWifiList = [];
    _provisionLogs.clear();
    _clearFailure(notify: false);

    if (_isBluetoothOff) {
      _setFailure(BleErrorCode.bluetoothOff);
    } else {
      notifyListeners();
    }

    Future.microtask(() async {
      await _releaseNotifyStream(deviceId: prevNotifyId);
      await _bleManager.disconnectActiveDevice();
      if (!isDisposed && !_isBluetoothOff && _phase == ProvisionPhase.idle) {
        await startSearchDevices();
      }
    });
  }

  Future<void> _safeStopScan() async {
    try {
      await _bleManager.stopScan();
    } catch (e) {
      debugPrint('停止扫描异常: $e');
    }
  }

  Future<void> _safeDisconnect() async {
    try {
      await _bleManager.disconnectActiveDevice();
    } catch (e) {
      debugPrint('断开蓝牙异常: $e');
    }
  }

  @override
  void dispose() {
    _provisionSessionEpoch++;
    _bleManager.keepConnectionInBackground = false;
    _activeBleAbortCallback = null;
    _activeBindController?.cancel();
    _activeBindController = null;
    _cancelWifiFetch();
    WidgetsBinding.instance.removeObserver(this);
    _adapterStateSub?.cancel();
    _cancelScanSubscriptions();
    _connectionStateSub?.cancel();
    _activeNotifyStream = null;
    _activeNotifyDeviceId = null;
    unawaited(_safeStopScan());
    unawaited(_safeDisconnect());
    _isScanning = false;
    super.dispose();
  }
}
