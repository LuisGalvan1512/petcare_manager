/// Constantes de assets: URLs de animaciones Lottie e imágenes placeholder.
///
/// Todas las animaciones Lottie se cargan desde URLs públicas de LottieFiles.
/// Las imágenes placeholder usan URLs de servicios gratuitos.
class AssetConstants {
  AssetConstants._();

  // ── Animaciones Lottie (URLs públicas) ───────────────
  /// Animación de huella/pata para el Splash Screen
  static const String splashAnimation =
      'https://lottie.host/0c0a6595-b8c7-4443-83a0-63e0e6a1d711/bLOBhOgZjY.json';

  /// Animación de carga general
  static const String loadingAnimation =
      'https://lottie.host/d7fa325d-c414-4fae-886f-f5b58db708b8/VfPXTH3rrk.json';

  /// Animación de estado vacío (mascota triste / caja vacía)
  static const String emptyStateAnimation =
      'https://lottie.host/0ef0dca2-e1f0-4cbc-8e30-bb5b81e81c1d/ePqzFXNlJP.json';

  /// Animación de éxito (check mark)
  static const String successAnimation =
      'https://lottie.host/2c2d40ec-e090-4858-bf82-6d7ebf8f5c92/dpgRh3KYIJ.json';

  /// Animación de error
  static const String errorAnimation =
      'https://lottie.host/b63e3e59-9627-40b1-bebc-ff8c49ebf6e6/YgiTFzpLEE.json';

  // ── Imágenes placeholder de mascotas ─────────────────
  static const List<String> petImages = [
    'https://cdn.pixabay.com/photo/2023/08/18/15/02/dog-8198719_640.jpg',
    'https://cdn.pixabay.com/photo/2024/02/28/07/42/european-shorthair-8601492_640.jpg',
    'https://cdn.pixabay.com/photo/2018/10/01/09/21/pets-3715733_640.jpg',
    'https://cdn.pixabay.com/photo/2016/02/10/16/37/cat-1192026_640.jpg',
    'https://cdn.pixabay.com/photo/2019/07/30/05/53/dog-4372036_640.jpg',
    'https://cdn.pixabay.com/photo/2017/02/20/18/03/cat-2083492_640.jpg',
    'https://cdn.pixabay.com/photo/2016/12/13/05/15/puppy-1903313_640.jpg',
    'https://cdn.pixabay.com/photo/2017/01/20/21/22/kitten-asleep-in-a-pot-1995961_640.jpg',
  ];

  /// Imagen por defecto cuando no se proporciona foto
  static const String defaultPetImage =
      'https://cdn.pixabay.com/photo/2018/10/01/09/21/pets-3715733_640.jpg';

  /// Avatar por defecto para usuarios
  static const String defaultUserAvatar =
      'https://dummyjson.com/icon/emilys/128';
}
