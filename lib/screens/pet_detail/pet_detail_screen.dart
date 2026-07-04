import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/asset_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/pet_provider.dart';
import '../../theme/app_theme.dart';

/// Pantalla de detalle de una mascota.
///
/// Muestra toda la información de la mascota de forma elegante
/// con Hero Animation en la imagen, secciones expandibles con
/// AnimatedContainer, y badges con AnimatedSwitcher.
class PetDetailScreen extends StatefulWidget {
  final int petId;

  const PetDetailScreen({super.key, required this.petId});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  bool _showFullInfo = true;
  bool _showHealth = true;
  bool _showObs = true;

  @override
  Widget build(BuildContext context) {
    final pet = context.watch<PetProvider>().getPetById(widget.petId);

    if (pet == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle')),
        body: const Center(child: Text('Mascota no encontrada')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // ── Imagen con Hero ────────────────────────
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppTheme.primaryColor,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, color: Colors.white, size: 20),
                ),
                onPressed: () => context.push('/pet/${pet.id}/edit'),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'pet-image-${pet.id}',
                child: CachedNetworkImage(
                  imageUrl: pet.foto.isNotEmpty
                      ? pet.foto
                      : AssetConstants.defaultPetImage,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: AppTheme.primaryColor.withValues(alpha: 0.2),
                    child: const Center(
                      child: Icon(Icons.pets, size: 60, color: Colors.white54),
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: AppTheme.primaryColor.withValues(alpha: 0.2),
                    child: const Center(
                      child: Icon(Icons.pets, size: 60, color: Colors.white54),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Contenido ──────────────────────────────
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppTheme.radiusXl),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Nombre y especie ───────────
                      Row(
                        children: [
                          Text(
                            Helpers.getSpeciesEmoji(pet.especie),
                            style: const TextStyle(fontSize: 28),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pet.nombre,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                Text(
                                  pet.especie,
                                  style: TextStyle(
                                    color: Helpers.getSpeciesColor(pet.especie),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Badge activo/inactivo
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Container(
                              key: ValueKey(pet.activo),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: (pet.activo
                                        ? AppTheme.successColor
                                        : AppTheme.textHint)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                    AppTheme.radiusRound),
                              ),
                              child: Text(
                                pet.activo ? '● Activo' : '● Inactivo',
                                style: TextStyle(
                                  color: pet.activo
                                      ? AppTheme.successColor
                                      : AppTheme.textHint,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ── Información General ────────
                      _buildSection(
                        title: 'Información General',
                        icon: Icons.info_outline,
                        isExpanded: _showFullInfo,
                        onToggle: () =>
                            setState(() => _showFullInfo = !_showFullInfo),
                        child: Column(
                          children: [
                            _buildInfoRow(Icons.cake_outlined, 'Edad',
                                Helpers.formatAge(pet.edad)),
                            _buildInfoRow(
                                pet.sexo == 'Macho'
                                    ? Icons.male
                                    : Icons.female,
                                'Sexo',
                                pet.sexo),
                            _buildInfoRow(
                                Icons.calendar_today_outlined,
                                'Fecha de nacimiento',
                                Helpers.formatDate(pet.fechaNacimiento)),
                            _buildInfoRow(Icons.monitor_weight_outlined,
                                'Peso', Helpers.formatWeight(pet.peso)),
                            _buildInfoRow(
                                Icons.palette_outlined, 'Color', pet.color),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Estado de Salud ────────────
                      _buildSection(
                        title: 'Estado de Salud',
                        icon: Icons.health_and_safety_outlined,
                        isExpanded: _showHealth,
                        onToggle: () =>
                            setState(() => _showHealth = !_showHealth),
                        child: Column(
                          children: [
                            _buildStatusRow(
                              'Vacunado',
                              pet.vacunado,
                              Icons.vaccines_outlined,
                            ),
                            _buildStatusRow(
                              'Esterilizado',
                              pet.esterilizado,
                              Icons.medical_services_outlined,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Observaciones ──────────────
                      _buildSection(
                        title: 'Observaciones',
                        icon: Icons.notes_outlined,
                        isExpanded: _showObs,
                        onToggle: () =>
                            setState(() => _showObs = !_showObs),
                        child: Text(
                          pet.observaciones.isNotEmpty
                              ? pet.observaciones
                              : 'Sin observaciones registradas.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                height: 1.6,
                              ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Botón editar ────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              context.push('/pet/${pet.id}/edit'),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Editar Mascota'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Sección expandible con AnimatedContainer
  Widget _buildSection({
    required String title,
    required IconData icon,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(AppTheme.radiusLg),
              bottom: isExpanded
                  ? Radius.zero
                  : const Radius.circular(AppTheme.radiusLg),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(icon, color: AppTheme.primaryColor, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.expand_more,
                      color: AppTheme.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Contenido expandible
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: isExpanded
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: child,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  /// Fila de información (ícono + label + valor)
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textHint),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// Fila de estado con badge (Vacunado ✓ / ✗)
  Widget _buildStatusRow(String label, bool value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textHint),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (value ? AppTheme.successColor : AppTheme.warningColor)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusRound),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  value ? Icons.check_circle : Icons.cancel,
                  size: 16,
                  color:
                      value ? AppTheme.successColor : AppTheme.warningColor,
                ),
                const SizedBox(width: 4),
                Text(
                  value ? 'Sí' : 'No',
                  style: TextStyle(
                    color: value
                        ? AppTheme.successColor
                        : AppTheme.warningColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
