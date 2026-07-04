import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/custom_dialog.dart';

/// Pantalla de perfil del usuario.
///
/// Muestra foto, nombre, correo, información de la app,
/// y botón de cierre de sesión con confirmación.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: AnimatedBackground(
        opacity: 0.08,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Avatar ───────────────────────────
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    width: 3,
                  ),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                  backgroundImage: user?.image.isNotEmpty == true
                      ? CachedNetworkImageProvider(user!.image)
                      : null,
                  child: user?.image.isEmpty != false
                      ? const Icon(Icons.person,
                          size: 48, color: AppTheme.primaryColor)
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // ── Nombre ───────────────────────────
              Text(
                user?.fullName ?? 'Usuario',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '@${user?.username ?? ''}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.primaryColor,
                    ),
              ),
              const SizedBox(height: 32),

              // ── Tarjeta de información ────────────
              _buildInfoCard(
                context,
                title: 'Información Personal',
                children: [
                  _buildInfoItem(Icons.email_outlined, 'Correo',
                      user?.email ?? ''),
                  _buildInfoItem(Icons.person_outline, 'Usuario',
                      user?.username ?? ''),
                ],
              ),
              const SizedBox(height: 16),

              // ── Tarjeta "Acerca de" ───────────────
              _buildInfoCard(
                context,
                title: 'Acerca de la Aplicación',
                children: [
                  _buildInfoItem(Icons.apps, 'Aplicación',
                      AppConstants.appName),
                  _buildInfoItem(Icons.info_outline, 'Versión',
                      AppConstants.appVersion),
                  _buildInfoItem(
                    Icons.description_outlined,
                    'Descripción',
                    AppConstants.appDescription,
                    isMultiLine: true,
                  ),
                  _buildInfoItem(Icons.code, 'Tecnologías',
                      'Flutter · Dart · Material 3'),
                  _buildInfoItem(Icons.school_outlined, 'Proyecto',
                      'Laboratorio Universitario'),
                ],
              ),
              const SizedBox(height: 32),

              // ── Botón de cerrar sesión ─────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => _handleLogout(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar Sesión'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusMd),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── Footer ────────────────────────────
              Text(
                '${AppConstants.appName} v${AppConstants.appVersion}',
                style: const TextStyle(
                  color: AppTheme.textHint,
                  fontSize: 12,
                ),
              ),
              const Text(
                'Hecho con ❤️ y Flutter',
                style: TextStyle(
                  color: AppTheme.textHint,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.primaryColor,
                ),
          ),
          const Divider(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    IconData icon,
    String label,
    String value, {
    bool isMultiLine = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment:
            isMultiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: AppTheme.textHint),
          const SizedBox(width: 12),
          isMultiLine
              ? Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              : Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
          if (!isMultiLine)
            Flexible(
              child: Text(
                value,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
                textAlign: TextAlign.end,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await CustomDialog.showConfirmation(
      context: context,
      title: '¿Cerrar sesión?',
      message: 'Tendrás que iniciar sesión nuevamente para acceder.',
      confirmText: 'Cerrar sesión',
      cancelText: 'Cancelar',
      icon: Icons.logout,
      isDangerous: true,
    );

    if (!confirmed || !context.mounted) return;

    await context.read<AuthProvider>().logout();

    if (!context.mounted) return;

    Helpers.showSnackBar(context, 'Sesión cerrada correctamente');
    context.go('/login');
  }
}
