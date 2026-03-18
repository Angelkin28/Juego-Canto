import 'package:flutter/material.dart';
import 'screen_leaderboard.dart';

/// Pantalla de records (tabla de posiciones)
class ScreenRecords extends StatelessWidget {
  const ScreenRecords({super.key});

  @override
  Widget build(BuildContext context) {
    // Usa la pantalla de leaderboard existente
    return const ScreenLeaderboard();
  }
}
