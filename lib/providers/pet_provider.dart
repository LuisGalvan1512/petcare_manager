import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../services/pet_service.dart';

/// Opciones de ordenamiento para la lista de mascotas
enum SortBy { name, age, species, weight, recent }

/// Provider de mascotas.
///
/// Gestiona todo el estado de la lista de mascotas: CRUD, búsqueda,
/// filtros y ordenamiento. Notifica a los widgets cuando los datos cambian.
class PetProvider extends ChangeNotifier {
  final PetService _petService = PetService();

  // ── Estado ───────────────────────────────────────────
  List<Pet> _allPets = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _searchQuery = '';
  String _filterSpecies = 'Todos';
  SortBy _sortBy = SortBy.name;

  // ── Getters ──────────────────────────────────────────
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get filterSpecies => _filterSpecies;
  SortBy get sortBy => _sortBy;
  int get totalPets => _allPets.length;

  /// Lista filtrada, buscada y ordenada de mascotas.
  /// Este getter aplica todos los filtros activos sobre la lista completa.
  List<Pet> get filteredPets {
    List<Pet> result = List.from(_allPets);

    // Aplicar filtro de especie
    if (_filterSpecies != 'Todos') {
      result = result.where((pet) => pet.especie == _filterSpecies).toList();
    }

    // Aplicar búsqueda
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((pet) {
        return pet.nombre.toLowerCase().contains(query) ||
            pet.especie.toLowerCase().contains(query) ||
            pet.color.toLowerCase().contains(query) ||
            pet.observaciones.toLowerCase().contains(query);
      }).toList();
    }

    // Aplicar ordenamiento
    switch (_sortBy) {
      case SortBy.name:
        result.sort((a, b) => a.nombre.compareTo(b.nombre));
        break;
      case SortBy.age:
        result.sort((a, b) => a.edad.compareTo(b.edad));
        break;
      case SortBy.species:
        result.sort((a, b) => a.especie.compareTo(b.especie));
        break;
      case SortBy.weight:
        result.sort((a, b) => a.peso.compareTo(b.peso));
        break;
      case SortBy.recent:
        result.sort((a, b) => b.id.compareTo(a.id));
        break;
    }

    return result;
  }

  /// Lista de especies únicas disponibles (para filtros)
  List<String> get availableSpecies {
    final species = _allPets.map((p) => p.especie).toSet().toList();
    species.sort();
    return ['Todos', ...species];
  }

  // ── Operaciones CRUD ─────────────────────────────────

  /// Carga todas las mascotas desde el servicio.
  Future<void> loadPets() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _allPets = List.from(await _petService.getAllPets());
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error al cargar mascotas: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crea una nueva mascota
  Future<bool> addPet(Pet pet) async {
    try {
      final newPet = await _petService.createPet(pet);
      _allPets.add(newPet);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al crear mascota: $e';
      notifyListeners();
      return false;
    }
  }

  /// Actualiza una mascota existente
  Future<bool> updatePet(Pet pet) async {
    try {
      final updatedPet = await _petService.updatePet(pet);
      final index = _allPets.indexWhere((p) => p.id == pet.id);
      if (index != -1) {
        _allPets[index] = updatedPet;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Error al actualizar mascota: $e';
      notifyListeners();
      return false;
    }
  }

  /// Elimina una mascota por ID
  Future<bool> deletePet(int id) async {
    try {
      await _petService.deletePet(id);
      _allPets.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al eliminar mascota: $e';
      notifyListeners();
      return false;
    }
  }

  /// Obtiene una mascota por ID
  Pet? getPetById(int id) {
    try {
      return _allPets.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Búsqueda y Filtros ───────────────────────────────

  /// Actualiza el texto de búsqueda
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Establece el filtro de especie
  void setFilterSpecies(String species) {
    _filterSpecies = species;
    notifyListeners();
  }

  /// Cambia el criterio de ordenamiento
  void setSortBy(SortBy sort) {
    _sortBy = sort;
    notifyListeners();
  }

  /// Limpia todos los filtros
  void clearFilters() {
    _searchQuery = '';
    _filterSpecies = 'Todos';
    _sortBy = SortBy.name;
    notifyListeners();
  }
}
