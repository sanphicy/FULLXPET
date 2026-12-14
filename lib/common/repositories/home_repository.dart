import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fullxpet/core/network/api_client.dart';
import 'package:fullxpet/core/network/api_endpoints.dart';
import 'package:fullxpet/locator.dart';

/// 全局家庭与默认房间仓库（统一缓存 homeId / roomId，消除跨模块重复请求）
class HomeRepository {
  final Dio _dio = locator<ApiClient>().dio;

  String? _cachedHomeId;
  String? _cachedRoomId;
  int _cacheEpoch = 0;

  Future<String>? _inFlightHomeIdFuture;
  Future<({String homeId, String roomId})>? _inFlightHomeAndRoomFuture;

  /// 同步读取已缓存的默认 homeId（未加载时返回空字符串）
  String get cachedHomeId => _cachedHomeId ?? '';

  /// 同步读取已缓存的默认 roomId（未加载时返回空字符串）
  String get cachedRoomId => _cachedRoomId ?? '';

  /// 清空账号级家庭缓存（退出登录 / 注销账号 / 401 强退时由 SessionManager 调用）
  void clearCache() {
    _cacheEpoch++;
    _cachedHomeId = null;
    _cachedRoomId = null;
    _inFlightHomeIdFuture = null;
    _inFlightHomeAndRoomFuture = null;
  }

  /// 获取默认 homeId（优先命中内存缓存，并发调用自动合并）
  Future<String> getDefaultHomeId({bool forceRefresh = false}) {
    if (!forceRefresh && _cachedHomeId != null && _cachedHomeId!.isNotEmpty) {
      return Future.value(_cachedHomeId!);
    }
    if (!forceRefresh && _inFlightHomeIdFuture != null) {
      return _inFlightHomeIdFuture!;
    }

    final int epoch = _cacheEpoch;
    late final Future<String> future;
    future = _fetchDefaultHomeId(epoch).whenComplete(() {
      if (identical(_inFlightHomeIdFuture, future)) {
        _inFlightHomeIdFuture = null;
      }
    });
    _inFlightHomeIdFuture = future;
    return future;
  }

  /// 获取默认 homeId 及该家庭下的首个 roomId（主要用于设备云端绑定）
  Future<({String homeId, String roomId})> getDefaultHomeAndRoom({
    bool forceRefresh = false,
  }) {
    if (!forceRefresh &&
        _cachedHomeId != null &&
        _cachedHomeId!.isNotEmpty &&
        _cachedRoomId != null &&
        _cachedRoomId!.isNotEmpty) {
      return Future.value((homeId: _cachedHomeId!, roomId: _cachedRoomId!));
    }
    if (!forceRefresh && _inFlightHomeAndRoomFuture != null) {
      return _inFlightHomeAndRoomFuture!;
    }

    final int epoch = _cacheEpoch;
    late final Future<({String homeId, String roomId})> future;
    future = _fetchDefaultHomeAndRoom(epoch, forceRefresh: forceRefresh)
        .whenComplete(() {
          if (identical(_inFlightHomeAndRoomFuture, future)) {
            _inFlightHomeAndRoomFuture = null;
          }
        });
    _inFlightHomeAndRoomFuture = future;
    return future;
  }

  Map<String, dynamic>? _unwrapMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      if (raw['data'] is Map) {
        return Map<String, dynamic>.from(raw['data'] as Map);
      }
      return raw;
    }
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      if (map['data'] is Map) {
        return Map<String, dynamic>.from(map['data'] as Map);
      }
      return map;
    }
    return null;
  }

  Future<String> _fetchDefaultHomeId(int epoch) async {
    try {
      final res = await _dio.get(ApiEndpoints.homeList);
      if (epoch != _cacheEpoch) return '';

      final data = _unwrapMap(res.data);
      final items = data?['items'];
      if (items is List && items.isNotEmpty) {
        final first = items.first;
        if (first is Map) {
          final id = first['id']?.toString().trim() ?? '';
          if (id.isNotEmpty) {
            _cachedHomeId = id;
            return id;
          }
        }
      }
    } catch (e) {
      debugPrint('[HomeRepository] 获取默认 homeId 失败: $e');
    }
    return '';
  }

  Future<({String homeId, String roomId})> _fetchDefaultHomeAndRoom(
    int epoch, {
    required bool forceRefresh,
  }) async {
    final homeId = await getDefaultHomeId(forceRefresh: forceRefresh);
    if (homeId.isEmpty || epoch != _cacheEpoch) {
      return (homeId: '', roomId: '');
    }

    if (!forceRefresh && _cachedRoomId != null && _cachedRoomId!.isNotEmpty) {
      return (homeId: homeId, roomId: _cachedRoomId!);
    }

    try {
      final homeInfoRes = await _dio.get(ApiEndpoints.homeInfo(homeId));
      if (epoch != _cacheEpoch) return (homeId: '', roomId: '');

      final infoData = _unwrapMap(homeInfoRes.data);
      final rooms = infoData?['rooms'];
      if (rooms is List && rooms.isNotEmpty) {
        final firstRoom = rooms.first;
        if (firstRoom is Map) {
          final roomId = firstRoom['id']?.toString().trim() ?? '';
          if (roomId.isNotEmpty) {
            _cachedRoomId = roomId;
            return (homeId: homeId, roomId: roomId);
          }
        }
      }
    } catch (e) {
      debugPrint('[HomeRepository] 获取默认 roomId 失败 [$homeId]: $e');
    }

    return (homeId: homeId, roomId: _cachedRoomId ?? '');
  }
}
