import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import '../squishy_dash_game.dart';
import '../worlds/level_manager.dart';
import '../worlds/world_bounds.dart';
import '../components/platform.dart';
import '../components/obstacles.dart';
import '../components/collectibles.dart';
import '../components/enemies.dart';
import 'overlay_victoria.dart';
import '../services/audio_service.dart';
import 'video_overlay.dart';

class PantallaJuegoNueva extends StatefulWidget {
  final int nivelInicial;
  const PantallaJuegoNueva({super.key, this.nivelInicial = 1});
  @override
  State<PantallaJuegoNueva> createState() => _PantallaJuegoNuevaState();
}

class _PantallaJuegoNuevaState extends State<PantallaJuegoNueva> {
  late final SquishyDashGame game;
  @override
  void initState() {
    super.initState();
    game = SquishyDashGame(currentLevel: widget.nivelInicial);
    // Start level background music
    AudioService.playBgmForRoute('/jugar');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(
            game: game,
            overlayBuilderMap: {
              'victory': (context, g) => OverlayVictoria(game: game),
              'gameOver': (context, g) => _GameOverMenu(game: game),
              'pauseMenu': (context, g) => _PauseMenu(game: game),
              'cinematic': (context, g) => ValueListenableBuilder<String?>(
                valueListenable: game.cinematicPathNotifier,
                builder: (context, path, _) {
                  if (path == null) return const SizedBox.shrink();
                  return VideoOverlay(
                    assetPath: path,
                    onVideoFinished: () {
                      game.overlays.remove('cinematic');
                      game.isCinematicPlaying = false;
                      if (game.onCinematicFinishedAction != null) {
                        game.onCinematicFinishedAction!();
                        game.onCinematicFinishedAction = null;
                      }
                      game.emitHud();
                      game.resumeEngine();
                      // Play appropriate music for the level (boss or normal)
                      AudioService.playBgmForRoute(
                        '/jugar',
                        level: game.currentLevel,
                      );
                    },
                  );
                },
              ),
            },
          ),
          _Hud(game: game),
          _BossHealthBar(game: game),
          _PauseButton(game: game),
          _TouchControls(game: game),
        ],
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  final SquishyDashGame game;
  const _Hud({required this.game});
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        minimum: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: ValueListenableBuilder<HUDState>(
          valueListenable: game.hudNotifier,
          builder: (context, hud, _) {
            if (game.overlays.isActive('victory') || hud.isCinematicPlaying)
              return const SizedBox.shrink();
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MiniMapWidget(game: game),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(140),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white30, width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.favorite,
                              color: Colors.redAccent,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'x ${hud.lives}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    width: 20,
                  ), // Replace Spacer with fixed width to prevent collapse
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(153),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white30, width: 1),
                    ),
                    child: Text(
                      LevelManager.getLevelName(hud.level),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _ScoreBox(score: hud.score),
                  const SizedBox(width: 12),
                  _TimeBox(time: hud.time),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ScoreBox extends StatelessWidget {
  final int score;
  const _ScoreBox({required this.score});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(140),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white30, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.star, color: Colors.yellow, size: 18),
          const SizedBox(width: 6),
          Text(
            '$score',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  final double time;
  const _TimeBox({required this.time});
  @override
  Widget build(BuildContext context) {
    final minutes = (time ~/ 60).toString().padLeft(2, '0');
    final seconds = (time % 60).toStringAsFixed(2).padLeft(5, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(140),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white30, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer, color: Colors.blue, size: 18),
          const SizedBox(width: 6),
          Text(
            '$minutes:$seconds',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMapWidget extends StatelessWidget {
  final SquishyDashGame game;
  const _MiniMapWidget({required this.game});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: Stream.periodic(
        const Duration(milliseconds: 250),
        (_) => game.currentLevel,
      ),
      builder: (context, _) => CustomPaint(
        size: const Size(140, 90),
        painter: _MiniMapPainter(game),
      ),
    );
  }
}

class _MiniMapPainter extends CustomPainter {
  final SquishyDashGame game;
  _MiniMapPainter(this.game);
  final double padding = 6.0;
  Rect _bounds() => LevelBounds.getRect(game.currentLevel);
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = _bounds();
    final panelRect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(panelRect, const Radius.circular(6)),
      Paint()..color = const Color(0xDD1E293B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(panelRect, const Radius.circular(6)),
      Paint()
        ..color = Colors.tealAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final inner = Rect.fromLTWH(
      padding,
      padding,
      size.width - 2 * padding,
      size.height - 2 * padding,
    );
    final scaleX = inner.width / bounds.width;
    final scaleY = inner.height / bounds.height;
    final scale = scaleX < scaleY ? scaleX : scaleY;
    final contentW = bounds.width * scale;
    final contentH = bounds.height * scale;
    final offsetX = inner.left + (inner.width - contentW) / 2;
    final offsetY = inner.top + (inner.height - contentH) / 2;
    Offset w2m(Offset p) => Offset(
      (p.dx - bounds.left) * scale + offsetX,
      (p.dy - bounds.top) * scale + offsetY,
    );
    final platformPaint = Paint()..color = const Color(0xFF6B7280);
    final wallPaint = Paint()..color = const Color(0xFF4B5563);
    final sawPaint = Paint()..color = const Color(0xFFEF4444);
    final spikePaint = Paint()..color = const Color(0xFFF59E0B);
    final goalPaint = Paint()..color = const Color(0xFF22D3EE);
    final goalBorder = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final c in game.world.children) {
      if (c is Platform || c is Wall || c is Spike) {
        final pc = c as PositionComponent;
        final r = Rect.fromLTWH(
          pc.position.x - pc.size.x * pc.anchor.x,
          pc.position.y - pc.size.y * pc.anchor.y,
          pc.size.x,
          pc.size.y,
        );
        canvas.drawRect(
          Rect.fromPoints(w2m(r.topLeft), w2m(r.bottomRight)),
          c is Platform ? platformPaint : (c is Wall ? wallPaint : spikePaint),
        );
      } else if (c is Saw) {
        canvas.drawCircle(
          w2m(Offset(c.position.x, c.position.y)),
          2.5,
          sawPaint,
        );
      } else if (c is Goal) {
        final p = w2m(Offset(c.position.x, c.position.y));
        canvas.drawCircle(p, 3.0, goalPaint);
        canvas.drawCircle(p, 3.0, goalBorder);
      } else if (c is Checkpoint) {
        final p = w2m(Offset(c.position.x, c.position.y));
        canvas.drawRect(
          Rect.fromCenter(center: p, width: 5, height: 7),
          Paint()
            ..color = (c.activated ? Colors.blueAccent : Colors.greenAccent),
        );
      } else if (c is StoryNote) {
        final p = w2m(Offset(c.position.x, c.position.y));
        canvas.drawRect(
          Rect.fromCenter(center: p, width: 4, height: 4),
          Paint()..color = Colors.amberAccent,
        );
      } else if (c is BandageGirl) {
        canvas.drawCircle(
          w2m(Offset(c.position.x, c.position.y)),
          3.0,
          Paint()..color = Colors.pinkAccent,
        );
      } else if (c is CoreFragment) {
        canvas.drawCircle(
          w2m(Offset(c.position.x, c.position.y)),
          3.5,
          Paint()..color = Colors.cyanAccent,
        );
      } else if (c is ForestGuardian ||
          c is MegaPistonBot ||
          c is GolemGuardian ||
          c is DrAngulus) {
        // Boss Marker
        canvas.drawCircle(
          w2m(Offset((c as PositionComponent).position.x, c.position.y)),
          6.0,
          Paint()..color = const Color(0xFFFF0000),
        );
      }
    }
    final j = game.jugador;
    if (j != null) {
      canvas.drawCircle(
        w2m(Offset(j.position.x, j.position.y)),
        3.0,
        Paint()..color = const Color(0xFF10B981),
      );
    }
    final camCenter = game.camera.viewfinder.position;
    final camWorldRect = Rect.fromCenter(
      center: Offset(camCenter.x, camCenter.y),
      width: 320,
      height: 180,
    );
    canvas.drawRect(
      Rect.fromPoints(w2m(camWorldRect.topLeft), w2m(camWorldRect.bottomRight)),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final boundsRect = Rect.fromPoints(
      w2m(bounds.topLeft),
      w2m(bounds.bottomRight),
    );
    canvas.drawRect(
      boundsRect,
      Paint()
        ..color = Colors.white.withAlpha(64)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniMapPainter oldDelegate) => true;
}

class _PauseButton extends StatelessWidget {
  final SquishyDashGame game;
  const _PauseButton({required this.game});
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 12,
      right: 16,
      child: ValueListenableBuilder<HUDState>(
        valueListenable: game.hudNotifier,
        builder: (context, hud, _) {
          if (hud.lives <= 0 || hud.isCinematicPlaying)
            return const SizedBox.shrink();
          return IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 30),
            onPressed: () {
              game.pauseEngine();
              game.overlays.add('pauseMenu');
            },
          );
        },
      ),
    );
  }
}

class _TouchControls extends StatelessWidget {
  final SquishyDashGame game;
  const _TouchControls({required this.game});
  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 30,
      left: 20,
      right: 20,
      child: ValueListenableBuilder<HUDState>(
        valueListenable: game.hudNotifier,
        builder: (context, hud, _) {
          if (hud.lives <= 0 || hud.isCinematicPlaying)
            return const SizedBox.shrink();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _dirButton(
                    icon: Icons.arrow_back,
                    onDown: () => game.jugador?.setMoverIzquierda(true),
                    onUp: () => game.jugador?.setMoverIzquierda(false),
                  ),
                  const SizedBox(width: 12),
                  _dirButton(
                    icon: Icons.arrow_forward,
                    onDown: () => game.jugador?.setMoverDerecha(true),
                    onUp: () => game.jugador?.setMoverDerecha(false),
                  ),
                ],
              ),
              Row(
                children: [
                  SizedBox(
                    width: 85,
                    height: 85,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (hud.superpoderCooldown > 0)
                          SizedBox(
                            width: 85,
                            height: 85,
                            child: CircularProgressIndicator(
                              value: hud.superpoderCooldown / 10.0,
                              color: Colors.purpleAccent,
                              strokeWidth: 5,
                            ),
                          ),
                        _actionCircle(
                          icon: Icons.flash_on,
                          color: Colors.purple,
                          onTap: () => game.jugador?.activarSuperpoder(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Ground Pound Button (Above Jump)
                      _actionCircle(
                        icon: Icons.arrow_downward,
                        color: Colors.orange,
                        onTap: () => game.jugador?.activarAplastamiento(),
                        size: 65, // Slightly smaller
                      ),
                      const SizedBox(height: 12),
                      _actionCircle(
                        icon: Icons.arrow_upward,
                        color: Colors.red,
                        onTap: () => game.jugador?.activarSalto(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _dirButton({
    required IconData icon,
    required VoidCallback onDown,
    required VoidCallback onUp,
  }) {
    return GestureDetector(
      onTapDown: (_) => onDown(),
      onTapUp: (_) => onUp(),
      onTapCancel: onUp,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(153),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withAlpha(77), width: 2),
        ),
        child: Icon(icon, color: Colors.white, size: 42),
      ),
    );
  }

  Widget _actionCircle({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    double size = 85,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withAlpha(179),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withAlpha(128), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(102),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: icon == Icons.arrow_upward ? 48 : (size * 0.5),
        ),
      ),
    );
  }
}

class _GameOverMenu extends StatefulWidget {
  final SquishyDashGame game;
  const _GameOverMenu({required this.game});
  @override
  State<_GameOverMenu> createState() => _GameOverMenuState();
}

class _GameOverMenuState extends State<_GameOverMenu> {
  @override
  void initState() {
    super.initState();
    widget.game.pauseEngine();
    // Ya no reiniciar el nivel ni las vidas automáticamente aquí
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    return Center(
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(217),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.redAccent.withAlpha(153), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'GAME OVER',
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    game.resumeEngine();
                    game.loadLevel(game.currentLevel);
                    game.overlays.remove('gameOver');
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    game.resumeEngine();
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil('/niveles', (r) => false);
                  },
                  icon: const Icon(Icons.home, color: Colors.white),
                  label: const Text(
                    'Regresar al menú principal',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white54),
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
          color: Colors.black.withAlpha(204),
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
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                game.resumeEngine();
                game.overlays.remove('pauseMenu');
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Continuar'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                game.resumeEngine();
                // Use reloadLevelKeepTime to restart level but keep time/stats if desired
                // Or use loadLevel for full reset. User asked for "reinicia todo el nivel ... desde cinematica"
                // loadLevel already does this. reloadLevelKeepTime also does this but preserves time.
                // If the user wants a FULL restart (time reset), loadLevel is better.
                // But if they want to just retry the level without losing overall progress (if any), keepTime is ok.
                // Given "reinicia todo el nivel", loadLevel seems safer for a fresh start.
                // However, the user specifically mentioned "reiniciar ya sea en pausa o en game over se reinicia todo el nivel okey? desde cinematica".
                // Both methods now trigger cinematic.
                // Let's use loadLevel to ensure a clean slate (lives=3, time=0 for that level run).
                game.loadLevel(game.currentLevel);
                game.overlays.remove('pauseMenu');
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reiniciar Nivel'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                game.resumeEngine();
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/niveles', (r) => false);
              },
              icon: const Icon(Icons.home, color: Colors.white),
              label: const Text(
                'Menú Principal',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BossHealthBar extends StatelessWidget {
  final SquishyDashGame game;
  const _BossHealthBar({required this.game});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<HUDState>(
      valueListenable: game.hudNotifier,
      builder: (context, hud, _) {
        if (!hud.showBossHealth ||
            hud.bossHealth <= 0 ||
            hud.isCinematicPlaying) {
          return const SizedBox.shrink();
        }

        return Positioned(
          top: 80, // Below the main HUD
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 300,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(150),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.redAccent, width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "BOSS",
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: hud.bossHealth / hud.maxBossHealth,
                      minHeight: 15,
                      backgroundColor: Colors.red.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
