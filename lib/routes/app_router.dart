import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/login/login_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/pet_detail/pet_detail_screen.dart';
import '../screens/pet_form/pet_form_screen.dart';
import '../screens/profile/profile_screen.dart';

/// Configuración de navegación con go_router.
///
/// Define todas las rutas de la aplicación con transiciones
/// FadeTransition suaves entre pantallas.
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      // ── Splash ────────────────────────────────
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _buildFadePage(
          key: state.pageKey,
          child: const SplashScreen(),
        ),
      ),

      // ── Login ─────────────────────────────────
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _buildFadePage(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),

      // ── Home ──────────────────────────────────
      GoRoute(
        path: '/home',
        pageBuilder: (context, state) => _buildFadePage(
          key: state.pageKey,
          child: const HomeScreen(),
        ),
      ),

      // ── Detalle de mascota ────────────────────
      GoRoute(
        path: '/pet/add',
        pageBuilder: (context, state) => _buildSlidePage(
          key: state.pageKey,
          child: const PetFormScreen(),
        ),
      ),

      GoRoute(
        path: '/pet/:id',
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return _buildFadePage(
            key: state.pageKey,
            child: PetDetailScreen(petId: id),
          );
        },
      ),

      // ── Editar mascota ────────────────────────
      GoRoute(
        path: '/pet/:id/edit',
        pageBuilder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return _buildSlidePage(
            key: state.pageKey,
            child: PetFormScreen(petId: id),
          );
        },
      ),

      // ── Perfil ────────────────────────────────
      GoRoute(
        path: '/profile',
        pageBuilder: (context, state) => _buildSlidePage(
          key: state.pageKey,
          child: const ProfileScreen(),
        ),
      ),
    ],
  );

  /// Transición con FadeTransition
  static CustomTransitionPage _buildFadePage({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  /// Transición con SlideTransition (de abajo hacia arriba)
  static CustomTransitionPage _buildSlidePage({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final slideAnimation = Tween<Offset>(
          begin: const Offset(0, 0.1),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ));

        return SlideTransition(
          position: slideAnimation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}
