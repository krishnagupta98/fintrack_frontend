  import 'package:dio/dio.dart';
  import '../services/secure_storage_service.dart';

  class AuthInterceptor extends Interceptor {
    final SecureStorageService _storageService;
    final Dio _dio;

    AuthInterceptor(this._storageService, this._dio);

    @override
    void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
      final token = await _storageService.getAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    }

    @override
    void onError(DioException err, ErrorInterceptorHandler handler) async {
      if (err.response?.statusCode == 401) {
        await _storageService.clearSession();
      }
      return handler.next(err);
    }
  }