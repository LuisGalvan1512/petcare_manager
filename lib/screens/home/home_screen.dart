import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/utils/helpers.dart';
import '../../models/pet.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pet_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/pet_card.dart';
import '../../widgets/search_widget.dart';
import '../../widgets/shimmer_loading.dart';

/// Pantalla principal (Home) de PetCare Manager.
///
/// Muestra: bienvenida con foto de usuario, conteo de mascotas,
/// buscador, filtros por especie, orden, lista de PetCards,
/// y FAB para agregar nueva mascota.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar mascotas al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PetProvider>().loadPets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<PetProvider>().loadPets(),
          color: AppTheme.primaryColor,
          child: CustomScrollView(
            slivers: [
              // ── AppBar con bienvenida ──────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      // Saludo
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '¡Hola, ${user?.firstName ?? 'Usuario'}! 👋',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontSize: 22),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Gestiona tus mascotas',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      // Avatar del usuario
                      GestureDetector(
                        onTap: () => context.push('/profile'),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.primaryColor.withValues(alpha: 0.3),
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor:
                                AppTheme.primaryColor.withValues(alpha: 0.1),
                            backgroundImage: user?.image.isNotEmpty == true
                                ? CachedNetworkImageProvider(user!.image)
                                : null,
                            child: user?.image.isEmpty != false
                                ? const Icon(Icons.person,
                                    color: AppTheme.primaryColor)
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Conteo de mascotas ─────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Consumer<PetProvider>(
                    builder: (context, petProvider, _) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Container(
                          key: ValueKey(petProvider.totalPets),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLg),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusMd),
                                ),
                                child: const Icon(
                                  Icons.pets,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total de mascotas',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    '${petProvider.totalPets}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(
                                      AppTheme.radiusRound),
                                ),
                                child: Text(
                                  '${petProvider.filteredPets.length} visible${petProvider.filteredPets.length != 1 ? 's' : ''}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // ── Buscador ───────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Consumer<PetProvider>(
                    builder: (context, petProvider, _) {
                      return SearchWidget(
                        onChanged: petProvider.setSearchQuery,
                        initialValue: petProvider.searchQuery,
                      );
                    },
                  ),
                ),
              ),

              // ── Filtros y orden ────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Consumer<PetProvider>(
                    builder: (context, petProvider, _) {
                      return Column(
                        children: [
                          // Chips de especie
                          SizedBox(
                            height: 38,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: petProvider.availableSpecies.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final species =
                                    petProvider.availableSpecies[index];
                                final isSelected =
                                    petProvider.filterSpecies == species;
                                return FilterChip(
                                  label: Text(
                                    species == 'Todos'
                                        ? '🐾 Todos'
                                        : '${Helpers.getSpeciesEmoji(species)} $species',
                                  ),
                                  selected: isSelected,
                                  onSelected: (_) =>
                                      petProvider.setFilterSpecies(species),
                                  selectedColor:
                                      AppTheme.primaryColor.withValues(alpha: 0.15),
                                  checkmarkColor: AppTheme.primaryColor,
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? AppTheme.primaryColor
                                        : AppTheme.textSecondary,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    fontSize: 13,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Ordenar
                          Row(
                            children: [
                              const Icon(
                                Icons.sort,
                                size: 18,
                                color: AppTheme.textHint,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Ordenar:',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(fontSize: 13),
                              ),
                              const SizedBox(width: 8),
                              DropdownButton<SortBy>(
                                value: petProvider.sortBy,
                                underline: const SizedBox(),
                                isDense: true,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: SortBy.name,
                                    child: Text('Nombre'),
                                  ),
                                  DropdownMenuItem(
                                    value: SortBy.age,
                                    child: Text('Edad'),
                                  ),
                                  DropdownMenuItem(
                                    value: SortBy.species,
                                    child: Text('Especie'),
                                  ),
                                  DropdownMenuItem(
                                    value: SortBy.weight,
                                    child: Text('Peso'),
                                  ),
                                  DropdownMenuItem(
                                    value: SortBy.recent,
                                    child: Text('Reciente'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    petProvider.setSortBy(value);
                                  }
                                },
                              ),
                              const Spacer(),
                              if (petProvider.searchQuery.isNotEmpty ||
                                  petProvider.filterSpecies != 'Todos')
                                TextButton.icon(
                                  onPressed: petProvider.clearFilters,
                                  icon: const Icon(Icons.clear_all, size: 18),
                                  label: const Text(
                                    'Limpiar',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppTheme.textHint,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // ── Lista de mascotas ──────────────────
              Consumer<PetProvider>(
                builder: (context, petProvider, _) {
                  if (petProvider.isLoading) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: ShimmerLoading(),
                      ),
                    );
                  }

                  if (petProvider.filteredPets.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        title: petProvider.searchQuery.isNotEmpty ||
                                petProvider.filterSpecies != 'Todos'
                            ? 'Sin resultados'
                            : 'No hay mascotas',
                        subtitle: petProvider.searchQuery.isNotEmpty ||
                                petProvider.filterSpecies != 'Todos'
                            ? 'Intenta con otra búsqueda o filtro'
                            : 'Agrega tu primera mascota tocando el botón +',
                        actionText: petProvider.searchQuery.isEmpty &&
                                petProvider.filterSpecies == 'Todos'
                            ? 'Agregar mascota'
                            : null,
                        onAction: petProvider.searchQuery.isEmpty &&
                                petProvider.filterSpecies == 'Todos'
                            ? () => context.push('/pet/add')
                            : null,
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final pet = petProvider.filteredPets[index];
                        return PetCard(
                          pet: pet,
                          index: index,
                          onTap: () => context.push('/pet/${pet.id}'),
                          onEdit: () => context.push('/pet/${pet.id}/edit'),
                          onDelete: () => _confirmDelete(context, pet),
                        );
                      },
                      childCount: petProvider.filteredPets.length,
                    ),
                  );
                },
              ),

              // Espaciado inferior para el FAB
              const SliverToBoxAdapter(
                child: SizedBox(height: 80),
              ),
            ],
          ),
        ),
      ),

      // ── FAB para agregar ──────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/pet/add'),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  /// Diálogo de confirmación antes de eliminar
  Future<void> _confirmDelete(BuildContext ctx, Pet pet) async {
    final confirmed = await CustomDialog.showDeleteConfirmation(
      context: ctx,
      itemName: pet.nombre,
    );

    if (!confirmed || !ctx.mounted) return;

    final petProvider = ctx.read<PetProvider>();
    final success = await petProvider.deletePet(pet.id);

    if (!ctx.mounted) return;

    if (success) {
      Helpers.showSnackBar(
        ctx,
        '${pet.nombre} eliminado correctamente',
        isSuccess: true,
      );
    } else {
      Helpers.showSnackBar(
        ctx,
        'Error al eliminar ${pet.nombre}',
        isError: true,
      );
    }
  }
}
