import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wi-Fi 密码安全存储服务（基于 Keystore / Keychain 加密持久化）
class WifiCredentialStore {
  static const String _kSecureWifiMapKey = 'secure_saved_wifi_passwords';

  final FlutterSecureStorage _storage;

  const WifiCredentialStore({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  /// 读取全部已保存的 SSID -> 密码映射表
  Future<Map<String, String>> _loadMap() async {
    try {
      final raw = await _storage.read(key: _kSecureWifiMapKey);
      if (raw == null || raw.isEmpty) return <String, String>{};
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map<String, String>((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return <String, String>{};
  }

  /// 查询指定 SSID 的已保存密码
  Future<String?> getPassword(String ssid) async {
    final key = ssid.trim();
    if (key.isEmpty) return null;
    final map = await _loadMap();
    return map[key];
  }

  /// 保存或更新指定 SSID 的密码
  Future<void> savePassword(String ssid, String password) async {
    final key = ssid.trim();
    if (key.isEmpty || password.isEmpty) return;
    final map = await _loadMap();
    map[key] = password;
    await _storage.write(key: _kSecureWifiMapKey, value: jsonEncode(map));
  }

  /// 移除指定 SSID 的已保存密码
  Future<void> removePassword(String ssid) async {
    final key = ssid.trim();
    if (key.isEmpty) return;
    final map = await _loadMap();
    if (map.remove(key) != null) {
      await _storage.write(key: _kSecureWifiMapKey, value: jsonEncode(map));
    }
  }
}
