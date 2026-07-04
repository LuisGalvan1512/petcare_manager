import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Funciones auxiliares para formato de datos, iconos y utilidades generales.
class Helpers {
  Helpers._();

  /// Formatea una fecha como "dd/MM/yyyy"
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Formatea una fecha de forma legible como "15 de Enero, 2024"
  static String formatDateLong(DateTime date) {
    return DateFormat("dd 'de' MMMM, yyyy", 'es').format(date);
  }

  /// Formatea un TimeOfDay como "HH:mm"
  static String formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Retorna el icono apropiado según la especie de la mascota
  static IconData getSpeciesIcon(String species) {
    switch (species.toLowerCase()) {
      case 'perro':
        return Icons.pets;
      case 'gato':
        return Icons.pets;
      case 'ave':
        return Icons.flutter_dash;
      case 'conejo':
        return Icons.cruelty_free;
      case 'pez':
        return Icons.water;
      case 'reptil':
        return Icons.bug_report;
      case 'hámster':
        return Icons.cruelty_free;
      default:
        return Icons.pets;
    }
  }

  /// Retorna un emoji según la especie
  static String getSpeciesEmoji(String species) {
    switch (species.toLowerCase()) {
      case 'perro':
        return '🐕';
      case 'gato':
        return '🐈';
      case 'ave':
        return '🦜';
      case 'conejo':
        return '🐰';
      case 'pez':
        return '🐠';
      case 'reptil':
        return '🦎';
      case 'hámster':
        return '🐹';
      default:
        return '🐾';
    }
  }

  /// Retorna un color según la especie (para tags y badges)
  static Color getSpeciesColor(String species) {
    switch (species.toLowerCase()) {
      case 'perro':
        return const Color(0xFF4F8EF7);
      case 'gato':
        return const Color(0xFFFF7043);
      case 'ave':
        return const Color(0xFF66BB6A);
      case 'conejo':
        return const Color(0xFFAB47BC);
      case 'pez':
        return const Color(0xFF29B6F6);
      case 'reptil':
        return const Color(0xFF8D6E63);
      case 'hámster':
        return const Color(0xFFFFA726);
      default:
        return const Color(0xFF78909C);
    }
  }

  /// Calcula la edad en texto legible
  static String formatAge(int edad) {
    if (edad == 1) return '1 año';
    return '$edad años';
  }

  /// Formatea el peso con unidades
  static String formatWeight(double peso) {
    if (peso < 1) {
      return '${(peso * 1000).toInt()} g';
    }
    return '${peso.toStringAsFixed(1)} kg';
  }

  /// Muestra un SnackBar estilizado
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
    bool isSuccess = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline
                  : isSuccess
                      ? Icons.check_circle_outline
                      : Icons.info_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: isError
            ? const Color(0xFFE53935)
            : isSuccess
                ? const Color(0xFF4CAF50)
                : const Color(0xFF4F8EF7),
        duration: duration,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
