/// Constantes generales de la aplicación PetCare Manager.
///
/// Centraliza URLs de API, nombre de la app, versión,
/// y listas de opciones reutilizables en toda la aplicación.
class AppConstants {
  AppConstants._(); // Constructor privado para evitar instanciación

  // ── API ──────────────────────────────────────────────
  static const String baseUrl = 'https://dummyjson.com';
  static const String loginEndpoint = '/auth/login';
  static const String currentUserEndpoint = '/auth/me';

  // ── App Info ─────────────────────────────────────────
  static const String appName = 'PetCare Manager';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Aplicación moderna para la gestión integral de mascotas. '
      'Proyecto de laboratorio universitario.';

  // ── Credenciales de prueba (DummyJSON) ───────────────
  static const String testUsername = 'emilys';
  static const String testPassword = 'emilyspass';

  // ── Opciones de formulario ───────────────────────────
  static const List<String> speciesList = [
    'Perro',
    'Gato',
    'Ave',
    'Conejo',
    'Pez',
    'Reptil',
    'Hámster',
    'Otro',
  ];

  static const List<String> sexOptions = [
    'Macho',
    'Hembra',
  ];

  // ── SharedPreferences Keys ───────────────────────────
  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';
}
