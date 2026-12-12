import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';

abstract class BaseProvider extends ChangeNotifier {
  bool _isLoading = false;
  String _errorMsg = '';
  bool _isDisposed = false;

  bool get isLoading => _isLoading;
  bool get hasError => _errorMsg.isNotEmpty;
  String get errorMsg => _errorMsg;

  /// 供子类在异步回调中短路用的销毁状态
  bool get isDisposed => _isDisposed;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;

    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_isDisposed) {
          super.notifyListeners();
        }
      });
    } else {
      super.notifyListeners();
    }
  }

  void setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }

  void setError(String message, {bool showToast = true}) {
    _errorMsg = message;
    _isLoading = false;
    notifyListeners();

    if (showToast && message.isNotEmpty) {
      showGlobalAppToast(message: message, type: AppToastType.error);
    }
  }

  void clearError() {
    if (_errorMsg.isEmpty) return;
    _errorMsg = '';
    notifyListeners();
  }
}
