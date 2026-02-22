import 'package:flutter/material.dart';
import 'pantalla_tabla_posiciones.dart';

/// Pantalla de records (tabla de posiciones)
class PantallaRecords extends StatelessWidget {
  const PantallaRecords({super.key});

  @override
  Widget build(BuildContext context) {
    // Usa la pantalla de leaderboard existente
    return const PantallaTablaPosiciones();
  }
}
