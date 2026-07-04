import '../core/constants/asset_constants.dart';
import '../models/pet.dart';

/// Servicio de gestión de mascotas (CRUD).
///
/// Simula una API REST con datos locales. Toda la interfaz del servicio
/// usa Future<> para mantener consistencia con un backend real,
/// facilitando migrar a una API real en el futuro.
///
/// Datos pre-poblados con 8 mascotas realistas.
class PetService {
  // Almacenamiento local simulando base de datos
  final List<Pet> _pets = [];
  int _nextId = 9; // Siguiente ID disponible

  // Singleton
  static final PetService _instance = PetService._internal();
  factory PetService() => _instance;

  PetService._internal() {
    _initSeedData();
  }

  /// Inicializa datos semilla (seed data) con mascotas de ejemplo.
  void _initSeedData() {
    _pets.addAll([
      Pet(
        id: 1,
        nombre: 'Max',
        edad: 3,
        especie: 'Perro',
        sexo: 'Macho',
        fechaNacimiento: DateTime(2022, 3, 15),
        peso: 12.5,
        color: 'Dorado',
        vacunado: true,
        esterilizado: true,
        activo: true,
        foto: AssetConstants.petImages[0],
        observaciones: 'Golden Retriever muy juguetón. Le encanta correr en el parque.',
      ),
      Pet(
        id: 2,
        nombre: 'Luna',
        edad: 2,
        especie: 'Gato',
        sexo: 'Hembra',
        fechaNacimiento: DateTime(2023, 7, 20),
        peso: 4.2,
        color: 'Gris atigrado',
        vacunado: true,
        esterilizado: false,
        activo: true,
        foto: AssetConstants.petImages[1],
        observaciones: 'Gata doméstica muy cariñosa. Duerme mucho durante el día.',
      ),
      Pet(
        id: 3,
        nombre: 'Rocky',
        edad: 5,
        especie: 'Perro',
        sexo: 'Macho',
        fechaNacimiento: DateTime(2020, 1, 10),
        peso: 28.0,
        color: 'Negro y marrón',
        vacunado: true,
        esterilizado: true,
        activo: true,
        foto: AssetConstants.petImages[2],
        observaciones: 'Pastor Alemán. Entrenado para obediencia. Muy protector.',
      ),
      Pet(
        id: 4,
        nombre: 'Michi',
        edad: 1,
        especie: 'Gato',
        sexo: 'Macho',
        fechaNacimiento: DateTime(2024, 2, 14),
        peso: 3.1,
        color: 'Naranja',
        vacunado: false,
        esterilizado: false,
        activo: true,
        foto: AssetConstants.petImages[3],
        observaciones: 'Gatito joven. Pendiente de vacunación completa.',
      ),
      Pet(
        id: 5,
        nombre: 'Bella',
        edad: 4,
        especie: 'Perro',
        sexo: 'Hembra',
        fechaNacimiento: DateTime(2021, 6, 5),
        peso: 8.3,
        color: 'Blanco',
        vacunado: true,
        esterilizado: true,
        activo: true,
        foto: AssetConstants.petImages[4],
        observaciones: 'Poodle miniatura. Muy inteligente y fácil de entrenar.',
      ),
      Pet(
        id: 6,
        nombre: 'Simba',
        edad: 3,
        especie: 'Gato',
        sexo: 'Macho',
        fechaNacimiento: DateTime(2022, 11, 30),
        peso: 5.5,
        color: 'Anaranjado',
        vacunado: true,
        esterilizado: true,
        activo: true,
        foto: AssetConstants.petImages[5],
        observaciones: 'Gato persa. Pelo largo que requiere cepillado diario.',
      ),
      Pet(
        id: 7,
        nombre: 'Toby',
        edad: 2,
        especie: 'Perro',
        sexo: 'Macho',
        fechaNacimiento: DateTime(2023, 4, 22),
        peso: 6.7,
        color: 'Café claro',
        vacunado: true,
        esterilizado: false,
        activo: true,
        foto: AssetConstants.petImages[6],
        observaciones: 'Beagle cachorro. Muy activo y curioso.',
      ),
      Pet(
        id: 8,
        nombre: 'Nala',
        edad: 1,
        especie: 'Gato',
        sexo: 'Hembra',
        fechaNacimiento: DateTime(2024, 1, 8),
        peso: 2.8,
        color: 'Blanco y gris',
        vacunado: false,
        esterilizado: false,
        activo: false,
        foto: AssetConstants.petImages[7],
        observaciones: 'Gatita rescatada. En proceso de adopción.',
      ),
    ]);
  }

  // ── CRUD Operations ──────────────────────────────────

  /// Obtiene todas las mascotas.
  /// Simula un delay de red de 500ms.
  Future<List<Pet>> getAllPets() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.unmodifiable(_pets);
  }

  /// Obtiene una mascota por su ID.
  Future<Pet?> getPetById(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _pets.firstWhere((pet) => pet.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Crea una nueva mascota y la agrega a la lista.
  /// Asigna un ID autoincrementado.
  Future<Pet> createPet(Pet pet) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newPet = pet.copyWith(id: _nextId++);
    _pets.add(newPet);
    return newPet;
  }

  /// Actualiza una mascota existente.
  /// Busca por ID y reemplaza el objeto.
  Future<Pet> updatePet(Pet pet) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _pets.indexWhere((p) => p.id == pet.id);
    if (index == -1) {
      throw Exception('Mascota no encontrada');
    }
    _pets[index] = pet;
    return pet;
  }

  /// Elimina una mascota por su ID.
  Future<bool> deletePet(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _pets.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw Exception('Mascota no encontrada');
    }
    _pets.removeAt(index);
    return true;
  }

  /// Busca mascotas por nombre (búsqueda parcial, case-insensitive).
  Future<List<Pet>> searchPets(String query) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (query.isEmpty) return List.unmodifiable(_pets);

    final lowerQuery = query.toLowerCase();
    return _pets.where((pet) {
      return pet.nombre.toLowerCase().contains(lowerQuery) ||
          pet.especie.toLowerCase().contains(lowerQuery) ||
          pet.color.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Filtra mascotas por especie.
  Future<List<Pet>> filterBySpecies(String species) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (species.isEmpty || species == 'Todos') {
      return List.unmodifiable(_pets);
    }
    return _pets.where((pet) => pet.especie == species).toList();
  }
}
