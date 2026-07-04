import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/constants/asset_constants.dart';
import '../core/utils/helpers.dart';
import '../models/pet.dart';
import '../theme/app_theme.dart';

/// Tarjeta de mascota reutilizable para la lista del Home.
///
/// Muestra foto, nombre, especie, edad, estado de vacunación y botones
/// de acción (detalle, editar, eliminar). Incluye Hero Animation en la
/// imagen y animación de aparición escalonada.
class PetCard extends StatefulWidget {
  final Pet pet;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final int index; // Para animación escalonada

  const PetCard({
    super.key,
    required this.pet,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.index = 0,
  });

  @override
  State<PetCard> createState() => _PetCardState();
}

class _PetCardState extends State<PetCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );

    // Animación escalonada según el index
    Future.delayed(Duration(milliseconds: 80 * widget.index), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingXs + 2,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // ── Imagen con Hero ───────────────
                    Hero(
                      tag: 'pet-image-${widget.pet.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        child: CachedNetworkImage(
                          imageUrl: widget.pet.foto.isNotEmpty
                              ? widget.pet.foto
                              : AssetConstants.defaultPetImage,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            width: 80,
                            height: 80,
                            color: AppTheme.primaryColor.withValues(alpha: 0.1),
                            child: const Icon(
                              Icons.pets,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            width: 80,
                            height: 80,
                            color: AppTheme.primaryColor.withValues(alpha: 0.1),
                            child: const Icon(
                              Icons.pets,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // ── Información ───────────────────
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nombre y emoji
                          Row(
                            children: [
                              Text(
                                Helpers.getSpeciesEmoji(widget.pet.especie),
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  widget.pet.nombre,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),

                          // Especie y edad
                          Text(
                            '${widget.pet.especie} · ${Helpers.formatAge(widget.pet.edad)}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 6),

                          // Badges de estado
                          Row(
                            children: [
                              _buildBadge(
                                widget.pet.vacunado
                                    ? 'Vacunado'
                                    : 'Sin vacunar',
                                widget.pet.vacunado
                                    ? AppTheme.successColor
                                    : AppTheme.warningColor,
                                widget.pet.vacunado
                                    ? Icons.verified
                                    : Icons.warning_amber,
                              ),
                              const SizedBox(width: 6),
                              if (!widget.pet.activo)
                                _buildBadge(
                                  'Inactivo',
                                  AppTheme.textHint,
                                  Icons.pause_circle_outline,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ── Botones de acción ─────────────
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildActionButton(
                          Icons.visibility_outlined,
                          AppTheme.primaryColor,
                          widget.onTap,
                          'Ver detalle',
                        ),
                        const SizedBox(height: 4),
                        _buildActionButton(
                          Icons.edit_outlined,
                          AppTheme.infoColor,
                          widget.onEdit,
                          'Editar',
                        ),
                        const SizedBox(height: 4),
                        _buildActionButton(
                          Icons.delete_outline,
                          AppTheme.errorColor,
                          widget.onDelete,
                          'Eliminar',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Construye un badge de estado (vacunado, activo, etc.)
  Widget _buildBadge(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusRound),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Construye un botón de acción circular
  Widget _buildActionButton(
    IconData icon,
    Color color,
    VoidCallback onTap,
    String tooltip,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
