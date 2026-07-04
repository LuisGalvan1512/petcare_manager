import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

/// Posibles estados de autenticación
enum AuthStatus { idle, loading, authenticated, unauthenticated, error }

/// Provider de autenticación.
///
/// Gestiona el estado del login, la sesión actual y el cierre de sesión.
/// Usa ChangeNotifier para notificar a los widgets cuando cambia el estado.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();

  // ── Estado ───────────────────────────────────────────
  AuthStatus _status = AuthStatus.idle;
  User? _currentUser;
  String _errorMessage = '';

  // ── Getters ──────────────────────────────────────────
  AuthStatus get status => _status;
  User? get currentUser => _currentUser;
  String get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  /// Verifica si existe una sesión guardada al iniciar la app.
  ///
  /// Si encuentra un token válido, carga los datos del usuario
  /// y establece el estado como autenticado.
  Future<bool> checkSession() async {
    try {
      final isLoggedIn = await _storageService.isLoggedIn();
      if (!isLoggedIn) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }

      final user = await _storageService.getUser();
      if (user != null) {
        _currentUser = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }

      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (_) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  /// Inicia sesión con usuario y contraseña.
  ///
  /// 1. Llama al servicio de autenticación (API real de DummyJSON)
  /// 2. Guarda el token y datos del usuario en SharedPreferences
  /// 3. Actualiza el estado a autenticado
  Future<bool> login(String username, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final user = await _authService.login(username, password);

      // Guardar sesión localmente
      await _storageService.saveToken(user.token);
      await _storageService.saveUser(user);

      _currentUser = user;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  /// Cierra la sesión del usuario.
  ///
  /// Limpia SharedPreferences y el token del cliente HTTP.
  Future<void> logout() async {
    _status = AuthStatus.loading;
    notifyListeners();

    await _storageService.clearSession();
    _authService.clearAuth();

    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
