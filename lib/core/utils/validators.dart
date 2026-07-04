/// Funciones de validación para formularios.
///
/// Cada función retorna null si la validación pasa, o un String
/// con el mensaje de error si falla. Compatible con el parámetro
/// `validator` de los widgets de formulario de Flutter.
class Validators {
  Validators._();

  /// Valida que el campo no esté vacío
  static String? validateRequired(String? value, {String fieldName = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio';
    }
    return null;
  }

  /// Valida el nombre: obligatorio y mínimo 3 caracteres
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre es obligatorio';
    }
    if (value.trim().length < 3) {
      return 'El nombre debe tener al menos 3 caracteres';
    }
    return null;
  }

  /// Valida la edad: obligatorio, numérico y mayor que cero
  static String? validateAge(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La edad es obligatoria';
    }
    final age = int.tryParse(value.trim());
    if (age == null) {
      return 'Ingrese un número válido';
    }
    if (age <= 0) {
      return 'La edad debe ser mayor que cero';
    }
    if (age > 30) {
      return 'Ingrese una edad realista (1-30)';
    }
    return null;
  }

  /// Valida el peso: debe ser numérico y mayor que cero
  static String? validateWeight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El peso es obligatorio';
    }
    final weight = double.tryParse(value.trim());
    if (weight == null) {
      return 'Ingrese un peso válido';
    }
    if (weight <= 0) {
      return 'El peso debe ser mayor que cero';
    }
    if (weight > 200) {
      return 'Ingrese un peso realista';
    }
    return null;
  }

  /// Valida que se haya seleccionado una especie
  static String? validateSpecies(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Seleccione una especie';
    }
    return null;
  }

  /// Valida una URL de imagen (básica)
  static String? validateImageUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // La foto no es obligatoria
    }
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasScheme) {
      return 'Ingrese una URL válida';
    }
    return null;
  }

  /// Valida el nombre de usuario para login
  static String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El usuario es obligatorio';
    }
    if (value.trim().length < 3) {
      return 'El usuario debe tener al menos 3 caracteres';
    }
    return null;
  }

  /// Valida la contraseña para login
  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La contraseña es obligatoria';
    }
    if (value.trim().length < 4) {
      return 'La contraseña debe tener al menos 4 caracteres';
    }
    return null;
  }
}
