import 'package:dio/dio.dart';
import '../core/constants/app_constants.dart';

/// Servicio centralizado de HTTP usando Dio.
///
/// Configura el cliente HTTP con la URL base, timeouts e interceptores
/// para logging. Los demás servicios (AuthService, etc.) lo usan
/// internamente para hacer peticiones.
class ApiService {
  late final Dio _dio;

  // Singleton
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    // Interceptor para logging de peticiones (útil en debug)
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // ignore: avoid_print
          print('🌐 [${options.method}] ${options.uri}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          // ignore: avoid_print
          print('✅ [${response.statusCode}] ${response.requestOptions.uri}');
          handler.next(response);
        },
        onError: (error, handler) {
          // ignore: avoid_print
          print('❌ [${error.response?.statusCode}] ${error.requestOptions.uri}');
          handler.next(error);
        },
      ),
    );
  }

  /// Acceso al cliente Dio para los servicios
  Dio get dio => _dio;

  /// Agrega el token de autenticación a las peticiones
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Remueve el token de autenticación
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }
}
