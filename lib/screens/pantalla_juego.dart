// Archivo legado corrupto reemplazado por `pantalla_juego_nueva.dart`.
// Todo el contenido previo se comenta para evitar errores de compilación.
/*
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                                          border: Border.all(color: Colors.white30, width: 1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white24, width: 1),
                      ),
                      child: StreamBuilder<double>(
                        stream: Stream.periodic(
                          const Duration(milliseconds: 120),
                          (_) => game.elapsedTime,
                        ),
                        initialData: game.elapsedTime,
                        builder: (context, snapshot) {
                          final time = snapshot.data ?? 0.0;
                          final minutes = (time ~/ 60).toString().padLeft(
                            2,
                            '0',
                          );
                          final seconds = (time % 60)
                              .toStringAsFixed(2)
                              .padLeft(5, '0');
                          return Row(
                            children: [
                              const Icon(
                                Icons.timer,
                                color: Colors.blue,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                                          border: Border.all(color: Colors.white30, width: 1),
                              Text(
                                '$minutes:$seconds',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          ),

          // Pause button (oculto en victoria)
          Positioned(
            top: 22,
            right: 24,
            child: StreamBuilder<bool>(
              stream: Stream.periodic(
                const Duration(milliseconds: 100),
                (_) => game.overlays.isActive('victory'),
              ),
              initialData: false,
              builder: (context, snapshot) {
                              ),
                            ),
                return IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white, size: 30),
                  onPressed: () {
                    game.overlays.add('pauseMenu');
                  },
                );
              },
            ),
          ),

          // Touch control buttons (oculto en victoria)
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: StreamBuilder<bool>(
              stream: Stream.periodic(
                const Duration(milliseconds: 100),
                (_) => game.overlays.isActive('victory'),
              ),
              initialData: false,
              builder: (context, snapshot) {
                if (snapshot.data == true) return const SizedBox.shrink();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left and Right movement controls
                    Row(
                      children: [
                        // Left button
                        GestureDetector(
                          onTapDown: (_) {
                            game.jugador?.setMoverIzquierda(true);
                          },
                          onTapUp: (_) {
                            game.jugador?.setMoverIzquierda(false);
                          },
                          onTapCancel: () {
                            game.jugador?.setMoverIzquierda(false);
                          },
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Right button
                        GestureDetector(
                          onTapDown: (_) {
                            game.jugador?.setMoverDerecha(true);
                          },
                          onTapUp: (_) {
                            game.jugador?.setMoverDerecha(false);
                          },
                          onTapCancel: () {
                            game.jugador?.setMoverDerecha(false);
                          },
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Action buttons (Dash/Abilities and Jump)
                    Row(
                      children: [
                        // Dash/Special ability button
                        GestureDetector(
                          onTap: () {
                            // TODO: Implementar dash o habilidad especial
                          },
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.purple.withValues(alpha: 0.7),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.purple.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.flash_on,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Jump button
                        GestureDetector(
                          onTap: () {
                            game.jugador?.activarSalto();
                          },
                          child: Container(
                            width: 65,
                            height: 65,
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.7),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_upward,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
// (cierre de comentario removido para mantener todo el contenido desactivado)

class _PauseMenu extends StatelessWidget {
  final SquishyDashGame game;
  const _PauseMenu({required this.game});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white24, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'PAUSA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    game.overlays.remove('pauseMenu');
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Continuar'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await game.reloadLevelKeepTime();
                    game.overlays.remove('pauseMenu');
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reiniciar (Conservar Tiempo)'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    game.overlays.remove('pauseMenu');
                    Navigator.of(context).pushNamed('/niveles');
                  },
                  icon: const Icon(Icons.map, color: Colors.white),
                  label: const Text(
                    'Niveles',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white38),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    game.overlays.remove('pauseMenu');
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil('/', (r) => false);
                  },
                  icon: const Icon(Icons.home, color: Colors.white),
                  label: const Text(
                    'Principal',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white38),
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
*/
