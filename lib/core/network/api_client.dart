import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:fullxpet/core/network/api_exception.dart';
import 'package:fullxpet/core/storage/token_manager.dart';

class ApiClient {
  late final Dio dio;
  final Future<void> Function()? _onUnauthorized;
  final String Function()? _fallbackErrorMessage;
  bool _isHandling401 = false;

  ApiClient({
    required String baseUrl,
    Future<void> Function()? onUnauthorized,
    String Function()? fallbackErrorMessage,
  }) : _onUnauthorized = onUnauthorized,
       _fallbackErrorMessage = fallbackErrorMessage {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {'X-Client-App': 'fullxpet'},
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: _onResponse,
        onError: _onError,
      ),
    );
  }

  // 切换节点数据
  void updateBaseUrl(String newBaseUrl) {
    if (newBaseUrl.isNotEmpty) {
      dio.options.baseUrl = newBaseUrl;
    }
  }

  bool _isUnauthorizedCode(int? code) =>
      code != null && code.toString().startsWith('401');

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await TokenManager.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    if (kDebugMode) {
      debugPrint('\n================== API 请求 ==================');
      debugPrint('URL    : ${options.uri}');
      debugPrint('METHOD : ${options.method}');
      if (options.queryParameters.isNotEmpty)
        debugPrint('QUERY  : ${options.queryParameters}');
      if (options.data != null) debugPrint('BODY   : ${options.data}');
      debugPrint('=================================================');
    }
    handler.next(options);
  }

  void _onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('\n================== API 响应 =================');
      debugPrint('URL    : ${response.requestOptions.uri}');
      debugPrint('STATUS : ${response.statusCode}');
      debugPrint('DATA   : ${response.data}');
      debugPrint('=================================================');
    }

    final resData = response.data;
    if (resData is Map<String, dynamic> && resData.containsKey('code')) {
      final rawCode = resData['code'];
      final int? code = rawCode is int
          ? rawCode
          : int.tryParse(rawCode?.toString() ?? '');

      if (code == 0 || code == 200) {
        response.data = resData['data'];
        handler.next(response);
        return;
      }

      if (_isUnauthorizedCode(code)) {
        unawaited(
          _handleUnauthorized(
            requestToken: _extractBearerToken(response.requestOptions),
          ),
        );
      }

      final apiError = ApiException(
        code: code,
        message:
            resData['message']?.toString() ??
            _fallbackErrorMessage?.call() ??
            'Request failed',
        requestId: resData['requestId']?.toString(),
      );

      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: apiError,
          message: apiError.message,
        ),
      );
      return;
    }
    handler.next(response);
  }

  Future<void> _onError(DioException e, ErrorInterceptorHandler handler) async {
    if (kDebugMode) {
      debugPrint('\n================== API ERROR ====================');
      debugPrint('URL    : ${e.requestOptions.uri}');
      debugPrint('STATUS : ${e.response?.statusCode}');
      debugPrint('TYPE   : ${e.type}');
      debugPrint('DATA   : ${e.response?.data}');
      debugPrint('=================================================');
    }

    final apiException = ApiException.from(e);
    if (e.response?.statusCode == 401 ||
        _isUnauthorizedCode(apiException.code)) {
      unawaited(
        _handleUnauthorized(
          requestToken: _extractBearerToken(e.requestOptions),
        ),
      );
    }
    handler.next(
      e.copyWith(error: apiException, message: apiException.message),
    );
  }

  Future<void> _handleUnauthorized({String? requestToken}) async {
    if (_isHandling401) return;
    // 未携带 Token 的请求（登录/注册等）返回 401 属业务错误而非会话过期，不应触发全局登出
    if (requestToken == null || requestToken.isEmpty) return;
    _isHandling401 = true;
    try {
      final currentToken = await TokenManager.getAccessToken() ?? '';
      // 当前已无有效会话，或触发 401 的请求 Token 与当前 Token 不一致（说明已退出或已重新登录），直接忽略
      if (currentToken.isEmpty || requestToken != currentToken) {
        return;
      }
      await _onUnauthorized?.call();
    } finally {
      _isHandling401 = false;
    }
  }

  String _extractBearerToken(RequestOptions options) {
    final auth = options.headers['Authorization'];
    if (auth is String && auth.startsWith('Bearer ')) {
      return auth.substring('Bearer '.length);
    }
    return '';
  }
}
