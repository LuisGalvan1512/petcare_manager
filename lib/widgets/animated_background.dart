import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Fondo animado con formas geométricas flotantes.
///
/// Dibuja círculos y formas suaves que se mueven lentamente,
/// creando un efecto visual sutil y elegante sin distraer al usuario.
/// Se usa en Splash, Login y como fondo decorativo.
class AnimatedBackground extends StatefulWidget {
  /// Widget hijo que se renderiza encima del fondo
  final Widget child;

  /// Opacidad general del fondo (0.0 - 1.0)
  final double opacity;

  const AnimatedBackground({
    super.key,
    required this.child,
    this.opacity = 0.15,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_FloatingShape> _shapes;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // Generar formas aleatorias
    final random = Random(42); // Seed fijo para consistencia
    _shapes = List.generate(8, (index) {
      return _FloatingShape(
        x: random.nextDouble(),
        y: random.nextDouble(),
        radius: 30 + random.nextDouble() * 80,
        speedX: (random.nextDouble() - 0.5) * 0.02,
        speedY: (random.nextDouble() - 0.5) * 0.02,
        color: [
          AppTheme.primaryColor,
          AppTheme.secondaryColor,
          AppTheme.accentColor,
          AppTheme.infoColor,
        ][index % 4],
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradiente de fondo
        Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.backgroundGradient,
          ),
        ),

        // Formas animadas
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _BackgroundPainter(
                shapes: _shapes,
                progress: _controller.value,
                opacity: widget.opacity,
              ),
              size: Size.infinite,
            );
          },
        ),

        // Contenido
        widget.child,
      ],
    );
  }
}

/// Datos de una forma flotante individual
class _FloatingShape {
  final double x; // Posición X normalizada (0-1)
  final double y; // Posición Y normalizada (0-1)
  final double radius;
  final double speedX;
  final double speedY;
  final Color color;

  _FloatingShape({
    required this.x,
    required this.y,
    required this.radius,
    required this.speedX,
    required this.speedY,
    required this.color,
  });
}

/// CustomPainter que dibuja las formas flotantes con animación
class _BackgroundPainter extends CustomPainter {
  final List<_FloatingShape> shapes;
  final double progress;
  final double opacity;

  _BackgroundPainter({
    required this.shapes,
    required this.progress,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final shape in shapes) {
      // Calcular posición con movimiento sinusoidal suave
      final dx = shape.x * size.width +
          sin(progress * 2 * pi + shape.x * 10) * shape.speedX * size.width * 5;
      final dy = shape.y * size.height +
          cos(progress * 2 * pi + shape.y * 10) * shape.speedY * size.height * 5;

      final paint = Paint()
        ..color = shape.color.withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);

      canvas.drawCircle(Offset(dx, dy), shape.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
