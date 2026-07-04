# PetCare Manager 🐾

[![Flutter Version](https://img.shields.io/badge/Flutter-3.7.2%2B-blue.svg?logo=flutter)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-3.0.0%2B-teal.svg?logo=dart)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Windows-green.svg)](#)

**PetCare Manager** es una aplicación multiplataforma moderna y atractiva diseñada para la gestión integral de mascotas. Permite a los usuarios llevar un registro detallado de su salud, vacunas, datos biológicos y observaciones en una interfaz fluida e intuitiva orientada a la experiencia de usuario.

---

## 🚀 Características Clave

*   🔐 **Autenticación Completa:** Inicio de sesión seguro con manejo de tokens y persistencia de sesión local mediante `shared_preferences`.
*   🐈 **Gestión Completa de Mascotas (CRUD):** Registro, visualización detallada, edición y desactivación de mascotas. Campos detallados que incluyen nombre, edad, especie, sexo, fecha de nacimiento, peso, color, estado de vacunación, esterilización y más.
*   🔍 **Búsqueda y Filtros Dinámicos:** Búsqueda rápida en tiempo real por nombre y filtros avanzados según la especie (perros, gatos, aves, otros) y el estado de la mascota.
*   ✨ **Experiencia Visual Premium:**
    *   Animaciones interactivas usando **Lottie**.
    *   Efectos de carga elegantes (Shimmer effects) para evitar parpadeos visuales.
    *   Caché eficiente de imágenes de mascotas con **CachedNetworkImage**.
    *   Tema moderno basado en **Material 3** con una paleta de colores armónica y tipografía sofisticada de **Google Fonts (Outfit / Inter)**.
*   🛤️ **Navegación Declarativa:** Rutas organizadas y seguras mediante **GoRouter**.
*   🧪 **Arquitectura Limpia & Desacoplada:** Separación clara de responsabilidades con **Provider** como gestor de estado global y servicios HTTP basados en **Dio**.

---

## 📂 Estructura del Proyecto

El código fuente sigue una arquitectura organizada y modular bajo el directorio `lib/`:

```yaml
lib/
├── core/             # Constantes, configuraciones de red y utilidades globales.
│   ├── constants/    # Enlaces de Lottie, imágenes por defecto e identificadores.
│   └── network/      # Interceptores y configuración base del cliente Dio.
├── models/           # Modelos de datos serializables (Pet, User).
├── providers/        # Gestores de estado (ChangeNotifier) de Auth y Pets.
├── routes/           # Configuración de GoRouter y guardianes de navegación (Guards).
├── screens/          # Vistas completas de la aplicación:
│   ├── home/         # Pantalla principal con listado de mascotas y filtros.
│   ├── login/        # Pantalla de acceso.
│   ├── pet_detail/   # Detalle visual, historial y estado de la mascota.
│   ├── pet_form/     # Formulario de creación y edición (con validaciones).
│   ├── profile/      # Perfil de usuario y cierre de sesión.
│   └── splash/       # Pantalla de carga inicial animada.
├── services/         # Clientes de servicios API y almacenamiento local.
├── theme/            # Definición de AppTheme, colores de marca y tipografías.
└── widgets/          # Componentes visuales reutilizables (Botones, Inputs, EmptyStates, etc).
```

---

## 🛠️ Tecnologías y Librerías Utilizadas

Las dependencias principales configuradas en el proyecto son:

| Dependencia | Propósito |
| :--- | :--- |
| [**provider**](https://pub.dev/packages/provider) | Gestión del estado reactivo de la aplicación. |
| [**go_router**](https://pub.dev/packages/go_router) | Enrutamiento declarativo y manejo del stack de navegación. |
| [**dio**](https://pub.dev/packages/dio) | Cliente HTTP optimizado para peticiones a la API. |
| [**shared_preferences**](https://pub.dev/packages/shared_preferences) | Almacenamiento persistente local (llave-valor) para sesión de usuario. |
| [**lottie**](https://pub.dev/packages/lottie) | Integración de animaciones vectoriales dinámicas en alta calidad. |
| [**google_fonts**](https://pub.dev/packages/google_fonts) | Carga dinámica de tipografías premium. |
| [**cached_network_image**](https://pub.dev/packages/cached_network_image) | Descarga, renderizado y almacenamiento en caché local de imágenes de red. |
| [**shimmer**](https://pub.dev/packages/shimmer) | Efectos de carga pre-renderizados para layouts pendientes. |
| [**intl**](https://pub.dev/packages/intl) | Formateo avanzado de fechas, números y soporte para localización. |

---

## 📦 Instalación y Configuración

Sigue estos pasos para ejecutar el proyecto de manera local:

### Requisitos Previos

*   [Flutter SDK](https://docs.flutter.dev/get-started/install) versión `3.7.2` o superior.
*   [Dart SDK](https://dart.dev/get-started) versión `3.0.0` o superior.
*   Un emulador de Android/iOS o dispositivo físico configurado con modo desarrollador.

### Pasos de Ejecución

1.  **Clona el repositorio u obtén los archivos del proyecto:**
    ```bash
    git clone <url-del-repositorio>
    cd petcare_manager
    ```

2.  **Obtén las dependencias de Flutter:**
    ```bash
    flutter pub get
    ```

3.  **Ejecuta el formateador de código para validar sintaxis (opcional):**
    ```bash
    flutter format lib/
    ```

4.  **Inicia la aplicación en modo desarrollo:**
    ```bash
    flutter run
    ```

    *Nota: Si tienes múltiples dispositivos conectados, puedes usar `flutter run -d <id_del_dispositivo>` o `flutter run -d chrome` para la versión web.*

---

## 🏗️ Comandos de Compilación para Producción

### Android
Generar el paquete de la aplicación (Android App Bundle - Recomendado para Play Store):
```bash
flutter build appbundle
```
Generar el APK para instalación directa:
```bash
flutter build apk --split-per-abi
```

### Windows (Escritorio)
```bash
flutter build windows
```

### Web
```bash
flutter build web
```

---

## 🔒 Buenas Prácticas del Proyecto

*   **Inmutabilidad:** Todos los modelos de datos (`Pet` y `User`) implementan campos finales (`final`) y el patrón `copyWith` para garantizar que el estado de los Providers no se modifique de forma imprevista.
*   **Manejo de Errores centralizado:** El servicio `Dio` y los clientes de API capturan excepciones de red de forma proactiva, mostrando estados interactivos mediante el widget `ErrorAnimation` o alertas amigables.
*   **Limpieza de Código:** Se siguen las reglas de análisis recomendadas de `flutter_lints` para mantener un código limpio y legible.
