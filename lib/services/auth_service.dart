import 'package:dio/dio.dart';
import '../core/constants/app_constants.dart';
import '../models/user.dart';
import 'api_service.dart';

/// Servicio de autenticación.
///
/// Se encarga de comunicarse con la API de DummyJSON para:
/// - Iniciar sesión (login)
/// - Obtener datos del usuario autenticado (/auth/me)
///
/// Toda la lógica HTTP está encapsulada aquí, fuera de las pantallas.
class AuthService {
  final ApiService _apiService = ApiService();

  /// Inicia sesión con usuario y contraseña.
  ///
  /// Realiza un POST a /auth/login con las credenciales.
  /// Retorna un [User] con el token de acceso incluido.
  /// Lanza una excepción si las credenciales son inválidas.
  Future<User> login(String username, String password) async {
    try {
      final response = await _apiService.dio.post(
        AppConstants.loginEndpoint,
        data: {
          'username': username,
          'password': password,
          'expiresInMins': 60,
        },
      );

      final user = User.fromLoginJson(response.data);

      // Configurar el token en el cliente HTTP para futuras peticiones
      _apiService.setAuthToken(user.token);

      return user;
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw Exception('Credenciales inválidas. Verifica tu usuario y contraseña.');
      }
      throw Exception('Error de conexión. Intenta nuevamente.');
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }

  /// Obtiene los datos del usuario autenticado.
  ///
  /// Realiza un GET a /auth/me con el token Bearer.
  /// Útil para verificar que la sesión sigue siendo válida.
  Future<User> getCurrentUser(String token) async {
    try {
      _apiService.setAuthToken(token);

      final response = await _apiService.dio.get(
        AppConstants.currentUserEndpoint,
      );

      return User.fromJson(response.data, token: token);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Sesión expirada. Inicia sesión nuevamente.');
      }
      throw Exception('Error al obtener datos del usuario.');
    }
  }

  /// Limpia el token del cliente HTTP
  void clearAuth() {
    _apiService.clearAuthToken();
  }
}
