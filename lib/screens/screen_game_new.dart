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
import 'overlay_victory.dart';
import '../services/audio_service.dart';
import 'video_overlay.dart';

// World-themed HUD accent color
Color _hudColor(int level) {
  if (level <= 3) return const Color(0xFF4CAF50);
  if (level <= 6) return const Color(0xFFFF5722);
  if (level <= 9) return const Color(0xFFFFD700);
  return const Color(0xFFE53935);
}

class ScreenGameNew extends StatefulWidget {
  final int nivelInicial;
  const ScreenGameNew({super.key, this.nivelInicial = 1});
  @override
  State<ScreenGameNew> createState() => _ScreenGameNewState();
}

class _ScreenGameNewState extends State<ScreenGameNew> {
  late final SquishyDashGame game;
  // Tutorial: -1 = oculto, 0..N = paso activo
  final ValueNotifier<int> _tutorialStep = ValueNotifier(-1);
  // Focus node para capturar teclado en Chrome/web
  final FocusNode _gameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    game = SquishyDashGame(currentLevel: widget.nivelInicial);
    // Start level background music
    AudioService.playBgmForRoute('/jugar');

    // Forzar foco del teclado al widget del juego (importante en web/Chrome)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _gameFocus.requestFocus();
    });

    // Activar tutorial solo en nivel 1
    if (widget.nivelInicial == 1) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          game.pauseEngine();
          _tutorialStep.value = 0;
        }
      });
    }
    // Nivel 4: el tutorial se muestra después de la cinemática del jefe
  }

  @override
  void dispose() {
    _gameFocus.dispose();
    _tutorialStep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        // Re-solicitar foco al tocar la pantalla (Chrome pierde foco fácilmente)
        onTap: () => _gameFocus.requestFocus(),
        child: Stack(
          children: [
            GameWidget(
              game: game,
              focusNode: _gameFocus,
              autofocus: true,
              overlayBuilderMap: {
                'victory': (context, g) => OverlayVictory(game: game),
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
                        // Mostrar tutorial de jefes después de su cinemática intro
                        final path = game.cinematicPathNotifier.value ?? '';
                        if (!path.contains('derrotado') && 
                            (game.currentLevel == 4 || game.currentLevel == 7 || game.currentLevel == 9 || game.currentLevel == 10)) {
                          if (mounted) {
                            game.pauseEngine();
                            _tutorialStep.value = 0;
                          }
                        }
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
            _TutorialOverlay(
              game: game,
              stepNotifier: _tutorialStep,
            ),
          ],
        ),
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
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFD700).withValues(alpha: 0.2),
            Colors.black.withValues(alpha: 0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFFFD700).withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 18),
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
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00BCD4).withValues(alpha: 0.2),
            Colors.black.withValues(alpha: 0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF00BCD4).withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_rounded, color: Color(0xFF00BCD4), size: 18),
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
    final screen = MediaQuery.of(context).size;
    // Minimap ocupa ~13% del ancho de pantalla, máximo 110px, mínimo 70px
    final w = (screen.width * 0.13).clamp(70.0, 110.0);
    final h = (w * 0.6).roundToDouble(); // proporción 5:3
    return StreamBuilder<int>(
      stream: Stream.periodic(
        const Duration(milliseconds: 300),
        (_) => game.currentLevel,
      ),
      builder: (context, _) => SizedBox(
        width: w,
        height: h,
        child: CustomPaint(size: Size(w, h), painter: _MiniMapPainter(game)),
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

    // Fondo
    canvas.drawRRect(
      RRect.fromRectAndRadius(panelRect, const Radius.circular(6)),
      Paint()..color = const Color(0xEE0D1B2A),
    );

    // Clip todo lo que se dibuje al interior del panel
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(panelRect.deflate(1), const Radius.circular(5)),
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

    // Tamaño de punto proporcional al minimapa (evita que se vea enorme)
    final dotR = (size.width * 0.030).clamp(1.2, 2.5);

    final platformPaint = Paint()..color = const Color(0xFF8B9EB7);
    final wallPaint = Paint()..color = const Color(0xFF6B7280);
    final sawPaint = Paint()..color = const Color(0xFFEF4444);
    final spikePaint = Paint()..color = const Color(0xFFF59E0B);
    final goalPaint = Paint()..color = const Color(0xFF00E5FF);

    for (final c in game.world.children) {
      if (c is Platform || c is Wall || c is Spike) {
        final pc = c as PositionComponent;
        final r = Rect.fromLTWH(
          pc.position.x - pc.size.x * pc.anchor.x,
          pc.position.y - pc.size.y * pc.anchor.y,
          pc.size.x,
          pc.size.y,
        );
        final tl = w2m(r.topLeft);
        final br = w2m(r.bottomRight);
        // Garantizar al menos 1px de altura visible
        final mr = Rect.fromPoints(tl, br);
        canvas.drawRect(
          mr.height < 1 ? Rect.fromLTWH(mr.left, mr.top, mr.width, 1) : mr,
          c is Platform ? platformPaint : (c is Wall ? wallPaint : spikePaint),
        );
      } else if (c is Saw) {
        canvas.drawCircle(
          w2m(Offset(c.position.x, c.position.y)),
          dotR,
          sawPaint,
        );
      } else if (c is Goal) {
        canvas.drawCircle(
          w2m(Offset(c.position.x, c.position.y)),
          dotR * 1.4,
          goalPaint,
        );
      } else if (c is Checkpoint) {
        final p = w2m(Offset(c.position.x, c.position.y));
        canvas.drawCircle(
          p,
          dotR,
          Paint()
            ..color = (c.activated ? Colors.blueAccent : Colors.greenAccent),
        );
      } else if (c is CoreFragment) {
        canvas.drawCircle(
          w2m(Offset(c.position.x, c.position.y)),
          dotR,
          Paint()..color = Colors.cyanAccent,
        );
      } else if (c is StoryNote) {
        canvas.drawCircle(
          w2m(Offset(c.position.x, c.position.y)),
          dotR * 1.5,
          Paint()..color = const Color(0xFFFFD700),
        );
      } else if (c is ForestGuardian ||
          c is MegaPistonBot ||
          c is GolemGuardian ||
          c is DrAngulus) {
        canvas.drawCircle(
          w2m(Offset((c as PositionComponent).position.x, c.position.y)),
          dotR * 1.6,
          Paint()..color = const Color(0xFFFF1744),
        );
      }
    }

    // Jugador (punto verde brillante, ligeramente más grande)
    final j = game.jugador;
    if (j != null) {
      final p = w2m(Offset(j.position.x, j.position.y));
      canvas.drawCircle(
        p,
        dotR * 1.5,
        Paint()..color = const Color(0xFF00E676),
      );
      canvas.drawCircle(
        p,
        dotR * 1.5,
        Paint()
          ..color = Colors.white.withAlpha(180)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
    }

    canvas.restore();

    // Borde encima del clip
    canvas.drawRRect(
      RRect.fromRectAndRadius(panelRect, const Radius.circular(6)),
      Paint()
        ..color = const Color(0xFF00BCD4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniMapPainter oldDelegate) => true;
}

// ─────────────────────────────────────────────
// TUTORIAL SYSTEM
// ─────────────────────────────────────────────

class _TutorialStepData {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;
  const _TutorialStepData({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
  });
}

// ── Tutorial del Nivel 4: El Árbol Grardián ──────────────────────────────────
const List<_TutorialStepData> _bossLevel4TutorialSteps = [
  _TutorialStepData(
    icon: Icons.warning_amber_rounded,
    iconColor: Color(0xFFFF5722),
    title: '¡Nivel 4 — El Árbol Guardián!',
    body:
        'Has llegado al primer nivel de JEFE.\n\n'
        'El Guardián del Bosque es un coloso antiguo que protege estas ruinas.'
        ' No es como los enemigos normales: ¡un solo contacto y mueres instantáneamente!\n\n'
        'Presta atención a las siguientes indicaciones para sobrevivir.',
  ),
  _TutorialStepData(
    icon: Icons.remove_red_eye_rounded,
    iconColor: Color(0xFFE53935),
    title: 'El Jefe te persigue',
    body:
        '👀  La barra en la parte superior muestra la salud del JEFE.\n\n'
        'El Guardián siempre camina hacia ti. Si te atrapa, mueres al instante y'
        ' pierdes una vida.\n\n'
        '¡Mantén distancia y vigila el minimapa para saber dónde está!',
  ),
  _TutorialStepData(
    icon: Icons.bolt_rounded,
    iconColor: Color(0xFFFFD700),
    title: 'Cómo derrotarlo',
    body:
        'El jefe solo recibe daño de dos formas:\n\n'
        '🚀  R — Super Salto: sáltale encima mientras estás en el aire.\n'
        '💥  Aplastamiento: activa el poder de aplastamiento y cáele encima.\n\n'
        'Los ataques normales no le hacen daño. Debes golpearlo por arriba.',
  ),
  _TutorialStepData(
    icon: Icons.health_and_safety_rounded,
    iconColor: Color(0xFF4CAF50),
    title: 'Usa tus poderes',
    body:
        'Los poderes son tu mejor herramienta:\n\n'
        '🏃 Q — Deslizamiento: escápate rápido si el jefe se acerca demasiado.\n'
        '🛡 E — Escudo: te vuelve invulnerable 4s. Úsalo para pasar cerca sano.\n'
        '🚀 R — Super Salto: sube muy alto para atacarle por encima.\n'
        '⏳ T — Tiempo Lento: el jefe se mueve al 30%. ¡Aprovecha para golpearlo!',
  ),
  _TutorialStepData(
    icon: Icons.trending_up_rounded,
    iconColor: Color(0xFFFF9800),
    title: 'Se vuelve más peligroso',
    body:
        'El Guardián se enfurece a medida que pierde vida:\n\n'
        '🟡  HP ≤ 10: se mueve un 25% más rápido.\n'
        '🔴  HP ≤ 5: se mueve un 50% más rápido.\n\n'
        'Cuando esté cerca de morir, mantén el deslizamiento y el escudo listos.',
  ),
  _TutorialStepData(
    icon: Icons.emoji_events_rounded,
    iconColor: Color(0xFFFFD700),
    title: '¡Derrótalo!',
    body:
        'Resumen del combate:\n\n'
        '• Evita el contacto directo — mueres instantáneamente.\n'
        '• Sáltale encima o usa aplastamiento para hacerle daño.\n'
        '• Usa Deslizamiento para escapar cuando se acerque.\n'
        '• Usa Tiempo Lento + Super Salto para combos devastadores.\n'
        '• El Escudo te permite acercarte sin riesgo.\n\n'
        '¡Él guarda el Fragmento del Bosque. Derriba al Guardián y sé el campeón! 🌳',
  ),
];

const List<_TutorialStepData> _bossLevel7TutorialSteps = [
  _TutorialStepData(
    icon: Icons.warning_amber_rounded,
    iconColor: Color(0xFFFF5722),
    title: '¡Nivel 7 — El Mega-Pistonbot!',
    body: '¡Atención! Este es el JEFE de la Fábrica.\n\n'
        'Diseñado originalmente para ensamblar la maquinaria pesada, el Mega-Pistonbot ha sido corrompido.\n\n'
        'Sus brazos llameantes y su peso lo hacen imparable en el suelo. ¡Debes detenerlo para conseguir el Fragmento Rojo!',
  ),
  _TutorialStepData(
    icon: Icons.bolt_rounded,
    iconColor: Color(0xFFFFD700),
    title: 'Estrategia de Combate',
    body: 'El Mega-Pistonbot no salta a menos que intentes atacarlo desde una plataforma alta.\n\n'
        '❌ Su ataque consta de un puñetazo incendiario. Si te golpea, perderás vida, pero un toque directo a su cuerpo es MUERTE INSTANTÁNEA.\n\n'
        '✅ Únicamente usando tu Aplastamiento o Super Salto sobre su cabeza lograrás dañarlo.',
  ),
];

const List<_TutorialStepData> _bossLevel9TutorialSteps = [
  _TutorialStepData(
    icon: Icons.warning_amber_rounded,
    iconColor: Color(0xFF00E5FF),
    title: '¡Nivel 9 — El Golem Guardián!',
    body: 'Has despertado al Golem, el guardián de piedra de las Ruinas.\n\n'
        'Una entidad antigua forjada con magia que ahora percibe todo como una amenaza.\n\n'
        'Debes someterlo para recuperar el Fragmento Dorado.',
  ),
  _TutorialStepData(
    icon: Icons.shield_rounded,
    iconColor: Color(0xFF4CAF50),
    title: 'Mecánicas del Golem',
    body: 'Pese a ser de piedra, este Golem es extremadamente letal y rápido para su tamaño.\n\n'
        'Su ataque místico de fase 2 y 3 no perdona. Si estás cerca y suelta su ráfaga, podrías morir. Usa tu Escudo (letra E) si estás en peligro o Deslízate (letra Q) para alejarte de su rango.\n\n'
        '¡Sáltale encima repetidas veces para romper su armadura de roca!',
  ),
];

const List<_TutorialStepData> _bossLevel10TutorialSteps = [
  _TutorialStepData(
    icon: Icons.warning_amber_rounded,
    iconColor: Color(0xFFFF1744),
    title: '¡Batalla Final — Dr. Angulus!',
    body: '¡Has llegado al final, Squishy! Aquí se encuentra el Dr. Angulus.\n\n'
        'Esta entidad de pura maldad es el responsable de toda la corrupción y el secuestro de tu creadora.\n\n'
        'No tendrá compasión.',
  ),
  _TutorialStepData(
    icon: Icons.favorite_rounded,
    iconColor: Color(0xFFE53935),
    title: 'El Todo por el Todo',
    body: 'El Dr. Angulus se moverá cada vez más erráticamente a medida que pierda vida.\n\n'
        '🛡️ El Tiempo Lento (T) y tu Escudo (E) serán tu única salvación ante sus embistes agresivos.\n\n'
        '¡Derrota a Angulus y salva la dimensión de Squishy Dash!',
  ),
];

const List<_TutorialStepData> _tutorialSteps = [
  _TutorialStepData(
    icon: Icons.waving_hand_rounded,
    iconColor: Color(0xFFFFD700),
    title: '¡Bienvenido a Squishy Dash!',
    body:
        'Este es el nivel Tutorial. Aquí aprenderás todo lo que necesitas'
        ' para sobrevivir la aventura.\n\nPresta atención a cada paso.'
        ' Puedes omitir el tutorial si ya eres un experto.',
  ),
  _TutorialStepData(
    icon: Icons.map_outlined,
    iconColor: Color(0xFF00BCD4),
    title: 'El Minimapa',
    body:
        'En la esquina superior izquierda está el minimapa.\n\n'
        '🟢  Tú (punto verde)\n'
        '⬜  Plataformas y paredes (gris)\n'
        '🟡  Notas de Historia (amarillo)\n'
        '🔵  Meta / portal de salida (cian)\n'
        '🔴  Enemigos y jefes (rojo)\n'
        '⚪  Checkpoints\n\n'
        'El recuadro blanco muestra lo que la cámara ve ahora mismo.',
  ),
  _TutorialStepData(
    icon: Icons.favorite_rounded,
    iconColor: Color(0xFFE53935),
    title: 'Vidas y Puntuación',
    body:
        '❤️  VIDAS — debajo del minimapa. Empiezas con 7 vidas.'
        ' Si llegas a 0, aparece el Game Over.\n\n'
        '⭐  PUNTOS — se acumulan al recoger objetos, derrotar enemigos'
        ' y completar niveles. Aparecen en el marcador del HUD superior.',
  ),
  _TutorialStepData(
    icon: Icons.timer_rounded,
    iconColor: Color(0xFF00BCD4),
    title: 'Temporizador',
    body:
        '⏱  El cronómetro en la parte superior cuenta el tiempo que llevas'
        ' en el nivel.\n\nIntenta terminar cada nivel lo más rápido posible'
        ' para obtener una mejor posición en la tabla de líderes.',
  ),
  _TutorialStepData(
    icon: Icons.gamepad_rounded,
    iconColor: Color(0xFF4CAF50),
    title: 'Controles de Movimiento',
    body:
        '🎮  En pantalla táctil usa el joystick virtual (izquierda)'
        ' para moverte.\n\n'
        '⌨️  En teclado: Flechas ← → o A / D para moverse.\n\n'
        'Tienes control total sobre la velocidad: inclinación parcial = caminar,'
        ' inclinación total = correr.',
  ),
  _TutorialStepData(
    icon: Icons.arrow_upward_rounded,
    iconColor: Color(0xFF8BC34A),
    title: 'Saltar',
    body:
        '🔼  Botón SALTAR (derecha) o tecla W / Flecha Arriba / Espacio.\n\n'
        '• Un toque = salto normal.\n'
        '• Dos toques rápidos = doble salto (en el aire).\n\n'
        'El doble salto es clave para alcanzar plataformas altas.'
        ' ¡Practícalo!',
  ),
  _TutorialStepData(
    icon: Icons.bolt_rounded,
    iconColor: Color(0xFFFFD700),
    title: 'Poderes Especiales',
    body:
        'Tienes 4 poderes con tiempo de recarga:\n\n'
        '⚡ Q — Dash: desplazamiento rápido horizontal.\n'
        '🛡 E — Escudo: 4s de invulnerabilidad total.\n'
        '🚀 R — Super Salto: salto extremadamente alto.\n'
        '⏳ T — Tiempo Lento: los enemigos se mueven al 30% durante 5s.\n\n'
        'Los botones de poderes aparecen en la pantalla de juego.',
  ),
  _TutorialStepData(
    icon: Icons.pest_control_rounded,
    iconColor: Color(0xFFFF5722),
    title: 'Enemigos',
    body:
        'Hay distintos tipos de enemigos:\n\n'
        '🦎  Patrulladores — caminan de lado a lado en plataformas.\n'
        '👁  Perseguidores — te siguen cuando entras en su rango.\n'
        '🪚  Sierras — letales al tocarlas, algunas se mueven.\n'
        '👾  Jefes — aparecen en niveles especiales y tienen patrones únicos.\n\n'
        'Observa sus patrones y planea antes de avanzar.',
  ),
  _TutorialStepData(
    icon: Icons.flag_rounded,
    iconColor: Color(0xFF4CAF50),
    title: 'Checkpoints',
    body:
        '🚩  Los checkpoints son banderas verdes en el nivel.\n\n'
        'Al tocarlo, si mueres, Squishy reaparecerá ahí en lugar'
        ' del inicio del nivel.\n\n'
        'Actívalos siempre que puedas para ahorrar tiempo y vidas.',
  ),
  _TutorialStepData(
    icon: Icons.radio_button_checked_rounded,
    iconColor: Color(0xFF00E5FF),
    title: 'La Meta',
    body:
        '🏁  Al final de cada nivel hay un orbe brillante (cian en el minimapa).\n\n'
        'Tócalo para completar el nivel y desbloquear el siguiente.\n\n'
        'También puedes recoger fragmentos y notas en el camino'
        ' para sumar puntos bonus.',
  ),
  _TutorialStepData(
    icon: Icons.emoji_events_rounded,
    iconColor: Color(0xFFFFD700),
    title: '¡Listo para jugar!',
    body:
        '¡Ya sabes todo lo necesario para superar los 10 mundos de Squishy Dash!\n\n'
        'Recuerda:\n'
        '• Usa el minimapa para orientarte.\n'
        '• Activa checkpoints.\n'
        '• Administra bien tus poderes.\n'
        '• ¡No toques las sierras!\n\n'
        '¡Buena suerte, Squishy! 🐾',
  ),
];

class _TutorialOverlay extends StatelessWidget {
  final SquishyDashGame game;
  final ValueNotifier<int> stepNotifier;
  const _TutorialOverlay({
    required this.game,
    required this.stepNotifier,
  });

  List<_TutorialStepData> _getCurrentSteps() {
    if (game.currentLevel == 4) return _bossLevel4TutorialSteps;
    if (game.currentLevel == 7) return _bossLevel7TutorialSteps;
    if (game.currentLevel == 9) return _bossLevel9TutorialSteps;
    if (game.currentLevel == 10) return _bossLevel10TutorialSteps;
    return _tutorialSteps;
  }

  void _next(BuildContext context) {
    final current = stepNotifier.value;
    if (current < 0) return;
    if (current >= _getCurrentSteps().length - 1) {
      _finish();
    } else {
      stepNotifier.value = current + 1;
    }
  }

  void _finish() {
    // Ocultar overlay primero
    stepNotifier.value = -1;
    // Delay antes de reanudar para que el tap del botón no se
    // filtre al juego como input de salto
    Future.delayed(const Duration(milliseconds: 300), () {
      game.resumeEngine();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: stepNotifier,
      builder: (context, step, _) {
        if (step < 0) return const SizedBox.shrink();
        final currentSteps = _getCurrentSteps();
        if (step >= currentSteps.length) return const SizedBox.shrink();
        final data = currentSteps[step];
        final total = currentSteps.length;
        final isLast = step == total - 1;
        return Stack(
          children: [
            // Fondo opaco bloqueador — absorbe TODOS los eventos de toque
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              onPanDown: (_) {},
              child: Container(color: Colors.black.withAlpha(160)),
            ),
            // Cuadro de tutorial centrado
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520, minWidth: 280),
                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1A0F2E), Color(0xFF2D1B4E)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Color(0xFFFFD700), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFFD700).withAlpha(80),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header con ícono y título
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(10),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(18),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: data.iconColor.withAlpha(30),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: data.iconColor.withAlpha(120),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                data.icon,
                                color: data.iconColor,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                data.title,
                                style: TextStyle(
                                  color: data.iconColor,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                  shadows: [
                                    Shadow(
                                      color: data.iconColor.withAlpha(100),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Botón Omitir (X)
                            GestureDetector(
                              onTap: _finish,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(20),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white54,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Cuerpo
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 16,
                        ),
                        child: Text(
                          data.body,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ),
                      // Indicador de pasos (puntos)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(total, (i) {
                            final active = i == step;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: active ? 20 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFFFFD700)
                                    : Colors.white30,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          }),
                        ),
                      ),
                      // Botones
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        child: Row(
                          children: [
                            // Omitir tutorial completo
                            Expanded(
                              child: GestureDetector(
                                onTap: _finish,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(18),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white24,
                                      width: 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text(
                                    'OMITIR',
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Continuar / Empezar
                            Expanded(
                              flex: 2,
                              child: GestureDetector(
                                onTap: () => _next(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFFFD700),
                                        Color(0xFFFFA000),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(0xFFFFD700).withAlpha(100),
                                        blurRadius: 10,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        isLast ? '¡A JUGAR!' : 'CONTINUAR',
                                        style: const TextStyle(
                                          color: Color(0xFF1A0F2E),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                      if (!isLast) ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Color(0xFF1A0F2E),
                                          size: 18,
                                        ),
                                      ] else ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.sports_esports_rounded,
                                          color: Color(0xFF1A0F2E),
                                          size: 18,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        );
      },
    );
  }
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
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // ── Fila de poderes secundarios ──────────────────────
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _powerButton(
                        icon: Icons.shield_rounded,
                        label: 'E',
                        color: const Color(0xFF2196F3),
                        cooldown: hud.escudoCooldown,
                        maxCooldown: 12.0,
                        active: hud.escudoActivo,
                        onTap: () => game.jugador?.activarEscudo(),
                      ),
                      const SizedBox(width: 10),
                      _powerButton(
                        icon: Icons.rocket_launch_rounded,
                        label: 'R',
                        color: const Color(0xFF9C27B0),
                        cooldown: hud.superSaltoCooldown,
                        maxCooldown: 8.0,
                        active: false,
                        onTap: () => game.jugador?.activarSuperSalto(),
                      ),
                      const SizedBox(width: 10),
                      _powerButton(
                        icon: Icons.hourglass_bottom_rounded,
                        label: 'T',
                        color: const Color(0xFF00BCD4),
                        cooldown: hud.tiempoLentoCooldown,
                        maxCooldown: 15.0,
                        active: hud.tiempoLentoActivo,
                        onTap: () => game.jugador?.activarTiempoLento(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // ── Fila de acciones principales ─────────────────────
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (hud.superpoderCooldown > 0)
                              SizedBox(
                                width: 80,
                                height: 80,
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
                          _actionCircle(
                            icon: Icons.arrow_downward,
                            color: Colors.orange,
                            onTap: () => game.jugador?.activarAplastamiento(),
                            size: 65,
                          ),
                          const SizedBox(height: 10),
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
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _powerButton({
    required IconData icon,
    required String label,
    required Color color,
    required double cooldown,
    required double maxCooldown,
    required bool active,
    required VoidCallback onTap,
  }) {
    final isReady = cooldown <= 0;
    return GestureDetector(
      onTap: isReady ? onTap : null,
      child: SizedBox(
        width: 55,
        height: 55,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (!isReady)
              SizedBox(
                width: 55,
                height: 55,
                child: CircularProgressIndicator(
                  value: cooldown / maxCooldown,
                  color: color,
                  strokeWidth: 3.5,
                  backgroundColor: color.withValues(alpha: 0.2),
                ),
              ),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isReady
                    ? (active ? color : color.withValues(alpha: 0.75))
                    : Colors.black.withValues(alpha: 0.5),
                border: Border.all(
                  color: active
                      ? Colors.white
                      : (isReady
                            ? color.withValues(alpha: 0.8)
                            : Colors.white24),
                  width: active ? 2.5 : 1.5,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.6),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    color: isReady ? Colors.white : Colors.white38,
                    size: 20,
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      color: isReady ? Colors.white70 : Colors.white24,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.15),
              Colors.black.withValues(alpha: 0.55),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 42),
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

class _GameOverMenuState extends State<_GameOverMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    widget.game.pauseEngine();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              width: 480,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF2D0A0A), Color(0xFF1A0F2E)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE53935), width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE53935).withValues(alpha: 0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.sentiment_very_dissatisfied_rounded,
                    color: Color(0xFFE53935),
                    size: 52,
                    shadows: [Shadow(color: Color(0xFFE53935), blurRadius: 20)],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'GAME OVER',
                    style: TextStyle(
                      color: Color(0xFFE53935),
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      shadows: [
                        Shadow(color: Color(0xFFE53935), blurRadius: 16),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Nivel ${game.currentLevel} — ¡No te rindas!',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: _GameMenuButton(
                      label: 'Reintentar',
                      icon: Icons.refresh_rounded,
                      color: const Color(0xFFFF5722),
                      onTap: () {
                        game.resumeEngine();
                        game.loadLevel(game.currentLevel);
                        game.overlays.remove('gameOver');
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: _GameMenuButton(
                      label: 'Menú de Niveles',
                      icon: Icons.home_rounded,
                      color: Colors.white38,
                      filled: false,
                      onTap: () {
                        game.resumeEngine();
                        Navigator.of(
                          context,
                        ).pushNamedAndRemoveUntil('/niveles', (r) => false);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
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
    final accent = _hudColor(game.currentLevel);
    return Container(
      color: Colors.black.withValues(alpha: 0.65),
      child: Center(
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1A0F2E), Color(0xFF2D1B4E)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent, width: 2),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.3),
                blurRadius: 24,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.pause_circle_rounded,
                color: accent,
                size: 40,
                shadows: [Shadow(color: accent, blurRadius: 14)],
              ),
              const SizedBox(height: 8),
              Text(
                'PAUSA',
                style: TextStyle(
                  color: accent,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  shadows: [
                    Shadow(
                      color: accent.withValues(alpha: 0.8),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _GameMenuButton(
                label: 'Continuar',
                icon: Icons.play_arrow_rounded,
                color: accent,
                onTap: () {
                  game.resumeEngine();
                  game.overlays.remove('pauseMenu');
                },
              ),
              const SizedBox(height: 10),
              _GameMenuButton(
                label: 'Reiniciar Nivel',
                icon: Icons.refresh_rounded,
                color: const Color(0xFFFF9800),
                filled: false,
                onTap: () {
                  game.resumeEngine();
                  game.loadLevel(game.currentLevel);
                  game.overlays.remove('pauseMenu');
                },
              ),
              const SizedBox(height: 10),
              _GameMenuButton(
                label: 'Menú Principal',
                icon: Icons.home_rounded,
                color: Colors.white38,
                filled: false,
                onTap: () {
                  game.resumeEngine();
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/niveles', (r) => false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared styled button for game menus ─────────────────────────────────────
class _GameMenuButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool filled;
  final VoidCallback onTap;
  const _GameMenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.filled = true,
  });

  @override
  State<_GameMenuButton> createState() => _GameMenuButtonState();
}

class _GameMenuButtonState extends State<_GameMenuButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.94,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20),
          decoration: BoxDecoration(
            gradient: widget.filled
                ? LinearGradient(
                    colors: [widget.color, widget.color.withValues(alpha: 0.7)],
                  )
                : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.filled ? Colors.transparent : widget.color,
              width: 1.5,
            ),
            boxShadow: widget.filled
                ? [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                color: widget.filled ? Colors.white : widget.color,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.filled ? Colors.white : widget.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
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

        final pct =
            hud.bossHealth / hud.maxBossHealth.clamp(1, double.infinity);
        final barColor = pct > 0.6
            ? const Color(0xFF4CAF50)
            : pct > 0.3
            ? const Color(0xFFFF9800)
            : const Color(0xFFE53935);
        return Positioned(
          top: 80,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 320,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.85),
                    const Color(0xFF1A0F2E).withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: barColor.withValues(alpha: 0.8),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: barColor.withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.whatshot_rounded, color: barColor, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'JEFE',
                        style: TextStyle(
                          color: barColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          letterSpacing: 3,
                          shadows: [
                            Shadow(
                              color: barColor.withValues(alpha: 0.8),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.whatshot_rounded, color: barColor, size: 16),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 12,
                      backgroundColor: Colors.black.withValues(alpha: 0.4),
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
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
