import 'package:dio/dio.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/locator.dart';

class ApiException implements Exception {
  final int? code;
  final String message;
  final String? requestId;

  const ApiException({required this.message, this.code, this.requestId});

  /// 从任意异常（DioException 或普通 Exception）提取标准 ApiException
  factory ApiException.from(dynamic error) {
    if (error is ApiException) return error;
    final l10n = locator<LocaleProvider>().l10n;

    if (error is DioException) {
      // 1. 如果拦截器已经把 ApiException 塞进了 error.error，直接取出
      if (error.error is ApiException) {
        return error.error as ApiException;
      }

      // 2. 如果 HTTP 非 2xx 响应体里带有后端的标准 {code, message} 结构
      final resData = error.response?.data;
      if (resData is Map<String, dynamic>) {
        final rawCode = resData['code'];
        final int? parsedCode = rawCode is int ? rawCode : int.tryParse(rawCode?.toString() ?? '');
        final msg = resData['message']?.toString();
        if (msg != null && msg.isNotEmpty) {
          return ApiException(
            code: parsedCode ?? error.response?.statusCode,
            message: msg,
            requestId: resData['requestId']?.toString(),
          );
        }
      }

      // 3. 物理网络与 HTTP 状态码兜底转换
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiException(code: -1, message: l10n.networkTimeout);
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          if (statusCode == 401) {
            return ApiException(code: 401, message: l10n.sessionExpired);
          }
          if (statusCode == 403) {
            return ApiException(code: 403, message: l10n.noPermission);
          }
          return ApiException(code: statusCode, message: l10n.serverError(statusCode ?? 0));
        case DioExceptionType.connectionError:
          return ApiException(code: -1, message: l10n.networkUnavailable);
        case DioExceptionType.cancel:
          return ApiException(code: -2, message: l10n.requestCancelled);
        default:
          return ApiException(code: -1, message: l10n.networkRequestFailed);
      }
    }

    if (error is TypeError || error is FormatException) {
      return ApiException(code: -98, message: l10n.dataParseError);
    }

    return ApiException(code: -99, message: error?.toString() ?? l10n.unknownError);
  }

  /// 重写 toString，直接返回可读文案，方便 UI 层直接展示
  @override
  String toString() => message;
}
