import 'dart:convert';

/// Modelo de mascota para la aplicación PetCare Manager.
///
/// Contiene todos los campos del CRUD: datos básicos, estado de salud,
/// y observaciones. Incluye serialización JSON y método copyWith para
/// inmutabilidad.
class Pet {
  final int id;
  final String nombre;
  final int edad;
  final String especie;
  final String sexo;
  final DateTime fechaNacimiento;
  final double peso;
  final String color;
  final bool vacunado;
  final bool esterilizado;
  final bool activo;
  final String foto;
  final String observaciones;

  const Pet({
    required this.id,
    required this.nombre,
    required this.edad,
    required this.especie,
    required this.sexo,
    required this.fechaNacimiento,
    required this.peso,
    required this.color,
    required this.vacunado,
    required this.esterilizado,
    required this.activo,
    required this.foto,
    required this.observaciones,
  });

  /// Crea una copia del objeto con los campos que se deseen modificar.
  /// Útil para operaciones de edición sin mutar el original.
  Pet copyWith({
    int? id,
    String? nombre,
    int? edad,
    String? especie,
    String? sexo,
    DateTime? fechaNacimiento,
    double? peso,
    String? color,
    bool? vacunado,
    bool? esterilizado,
    bool? activo,
    String? foto,
    String? observaciones,
  }) {
    return Pet(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      edad: edad ?? this.edad,
      especie: especie ?? this.especie,
      sexo: sexo ?? this.sexo,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      peso: peso ?? this.peso,
      color: color ?? this.color,
      vacunado: vacunado ?? this.vacunado,
      esterilizado: esterilizado ?? this.esterilizado,
      activo: activo ?? this.activo,
      foto: foto ?? this.foto,
      observaciones: observaciones ?? this.observaciones,
    );
  }

  /// Crea un [Pet] desde un mapa JSON
  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? '',
      edad: json['edad'] ?? 0,
      especie: json['especie'] ?? 'Otro',
      sexo: json['sexo'] ?? 'Macho',
      fechaNacimiento: json['fechaNacimiento'] != null
          ? DateTime.parse(json['fechaNacimiento'])
          : DateTime.now(),
      peso: (json['peso'] ?? 0.0).toDouble(),
      color: json['color'] ?? '',
      vacunado: json['vacunado'] ?? false,
      esterilizado: json['esterilizado'] ?? false,
      activo: json['activo'] ?? true,
      foto: json['foto'] ?? '',
      observaciones: json['observaciones'] ?? '',
    );
  }

  /// Serializa el objeto a un mapa JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'edad': edad,
      'especie': especie,
      'sexo': sexo,
      'fechaNacimiento': fechaNacimiento.toIso8601String(),
      'peso': peso,
      'color': color,
      'vacunado': vacunado,
      'esterilizado': esterilizado,
      'activo': activo,
      'foto': foto,
      'observaciones': observaciones,
    };
  }

  /// Convierte a String JSON
  String toJsonString() => jsonEncode(toJson());

  @override
  String toString() => 'Pet(id: $id, nombre: $nombre, especie: $especie)';
}
