import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fullxpet/core/storage/token_manager.dart';

/// 会话清理钩子类型（支持同步或异步清理）
typedef SessionCleanupHook = FutureOr<void> Function();

/// 全局会话生命周期管理器
/// 职责：统一收口登出、注销账号、401 强退的清理流程，解除 core / common 对各业务模块的反向依赖
class SessionManager {
  final VoidCallback _onSessionCleared;
  final List<SessionCleanupHook> _cleanupHooks = [];
  Future<void>? _clearingFuture;

  SessionManager({required VoidCallback onSessionCleared})
    : _onSessionCleared = onSessionCleared;

  /// 注册会话清理钩子（按注册顺序依次执行）
  void registerCleanup(SessionCleanupHook hook) {
    if (!_cleanupHooks.contains(hook)) {
      _cleanupHooks.add(hook);
    }
  }

  /// 移除已注册的清理钩子
  void unregisterCleanup(SessionCleanupHook hook) {
    _cleanupHooks.remove(hook);
  }

  /// 统一清空本地 Token 与所有已注册模块缓存，并触发路由跳转（并发调用自动合并防重入）
  Future<void> clearSession() {
    return _clearingFuture ??= _clearSessionInternal().whenComplete(() {
      _clearingFuture = null;
    });
  }

  Future<void> _clearSessionInternal() async {
    try {
      await TokenManager.clearToken();
    } catch (e) {
      debugPrint('[SessionManager] 清理 Token 异常: $e');
    }

    // 复制当前钩子快照依次执行，单个模块异常不阻断其余清理与页面跳转
    final hooksSnapshot = List<SessionCleanupHook>.of(_cleanupHooks);
    for (final hook in hooksSnapshot) {
      try {
        await hook();
      } catch (e) {
        debugPrint('[SessionManager] 执行会话清理钩子异常: $e');
      }
    }

    _onSessionCleared();
  }
}
