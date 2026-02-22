import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../squishy_dash_game.dart';
import 'pantalla_seleccion_niveles.dart';
import '../services/audio_service.dart';
import '../services/servicio_supabase.dart';

class OverlayVictoria extends StatelessWidget {
  final SquishyDashGame game;
  const OverlayVictoria({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final dialogWidth = math.min(
      MediaQuery.of(context).size.width * 0.9,
      520.0,
    );

    return Center(
      child: Container(
        width: dialogWidth,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.6),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 16,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '¡Nivel ${game.currentLevel} Completado!',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '¿Qué deseas hacer?',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                // Button 1: Continue to Next Level
                if (game.currentLevel < 10)
                  ElevatedButton.icon(
                    onPressed: () async {
                      game.overlays.remove('victory');
                      // Stop victory music and resume level music
                      await AudioService.playBgm('Niveles.mp3');
                      await game.loadLevel(game.currentLevel + 1);
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: Text('Continuar a Nivel ${game.currentLevel + 1}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: () {
                       game.overlays.remove('victory');
                       game.resumeEngine();
                       Navigator.of(context).pushAndRemoveUntil(
                         MaterialPageRoute(
                           builder: (_) => const PantallaSeleccionNiveles(),
                         ),
                         (route) => false,
                       );
                    },
                    icon: const Icon(Icons.emoji_events),
                    label: const Text('Completar Juego'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),

                // Button 2: Exit to Menu (no save)
                ElevatedButton.icon(
                  onPressed: () {
                    game.overlays.remove('victory');
                    game.resumeEngine();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const PantallaSeleccionNiveles(),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('Salir al Menú'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),


              ],
            ),
          ],
        ),
      ),
    );
  }
}
