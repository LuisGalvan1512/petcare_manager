import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../core/constants/asset_constants.dart';
import '../theme/app_theme.dart';

/// Widget de estado vacío reutilizable.
///
/// Se muestra cuando no hay datos o resultados de búsqueda.
/// Incluye una animación Lottie, título, subtítulo y botón de acción opcional.
class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? actionText;
  final VoidCallback? onAction;
  final String? animationUrl;

  const EmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionText,
    this.onAction,
    this.animationUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animación Lottie
            SizedBox(
              width: 200,
              height: 200,
              child: Lottie.network(
                animationUrl ?? AssetConstants.emptyStateAnimation,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.pets,
                    size: 100,
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Título
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textPrimary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Subtítulo
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),

            // Botón de acción opcional
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
