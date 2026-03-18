import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'worlds/level_manager.dart';
import 'worlds/world_bounds.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'components/jugador.dart';
import 'components/obstacles.dart';
import 'services/service_supabase.dart';
import 'services/audio_service.dart';

/// Main game class for Squishy Dash
class SquishyDashGame extends FlameGame
    with HasCollisionDetection, KeyboardEvents, HasKeyboardHandlerComponents {
  late final CameraComponent cameraComponent;

  int deaths = 0;
  int lives = 7;
  double elapsedTime = 0.0;
  int currentLevel;
  // Tracking coleccionables y progreso
  final Set<int> diaryPagesCollected = {};
  int fragmentsCollected = 0;
  bool bandageGirlRescued = false;
  int score = 0;

  // Sistema de estado HUD optimizado (reemplaza múltiples Stream.periodic)
  final ValueNotifier<HUDState> hudNotifier = ValueNotifier(
    HUDState(
      lives: 7,
      level: 1,
      time: 0.0,
      fragments: 0,
      diaryPages: 0,
      bandageGirl: false,
      score: 0,
      superpoderCooldown: 0.0,
    ),
  );

  final ValueNotifier<String?> cinematicPathNotifier = ValueNotifier(null);
  VoidCallback? onCinematicFinishedAction;

  double _hudAccum = 0.0; // acumulador para limitar frecuencia de emisión

  SquishyDashGame({this.currentLevel = 1});

  Jugador? get jugador => world.children.whereType<Jugador>().firstOrNull;
  @override
  Color backgroundColor() => const Color(0xFF1F2937); // Dark neutral to hide pillarbox

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Initialize world with first level from level manager
    world = LevelManager.getLevel(currentLevel);

    // Initialize camera with a closer zoom so the player is visible
    camera = CameraComponent.withFixedResolution(
      world: world,
      width: 320,
      height: 180,
    );
    camera.viewfinder.anchor = Anchor.center;

    await addAll([camera, world]);

    // After world is added and components are loaded, center camera on player
    Future.microtask(() {
      if (jugador != null) {
        camera.viewfinder.position = jugador!.position;
      }
    });

    // Minimap se moverá al HUD de Flutter (screen_game_new.dart)
    emitHud(force: true);

    String? cinematicPath;
    if (currentLevel == 4) {
      cinematicPath = 'assets/images/Videos/cinematica_guardian_bosque.mp4';
    } else if (currentLevel == 7) {
      cinematicPath = 'assets/images/Videos/cinematica_megapistonbot.mp4';
    } else if (currentLevel == 9) {
      cinematicPath = 'assets/images/Videos/cinematica_golemguardian.mp4';
    } else if (currentLevel == 10) {
      cinematicPath = 'assets/images/Videos/cinematica_doctor_triangulus.mp4';
    }

    if (cinematicPath != null) {
      cinematicPathNotifier.value = cinematicPath;
      isCinematicPlaying = true;
      emitHud();
      // Delay slightly to allow overlays to be ready
      Future.delayed(const Duration(milliseconds: 100), () {
        pauseEngine();
        overlays.add('cinematic');
        AudioService.stopMusic();
      });
    } else {
      // Start music for the initial level only if there's no cinematic
      AudioService.playBgmForRoute('/jugar', level: currentLevel);
    }
  }

  bool isLevelCompleting = false;

  @override
  void update(double dt) {
    super.update(dt);

    // Stop timer if level is completing
    if (!isLevelCompleting) {
      elapsedTime += dt;
    }

    // Actualizar cámara para seguir al jugador
    if (jugador != null) {
      camera.viewfinder.position = jugador!.position;
      _clampCameraToBounds();
    }

    // Actualizar HUD con frecuencia limitada (~6-7 veces por segundo)
    _hudAccum += dt;
    if (_hudAccum >= 0.15) {
      _hudAccum = 0.0;
      emitHud();
    }
  }

  void _clampCameraToBounds() {
    final bounds = LevelBounds.getRect(currentLevel);
    // Half sizes of fixed resolution
    const halfW = 160.0;
    const halfH = 90.0;
    double x = camera.viewfinder.position.x;
    double y = camera.viewfinder.position.y;
    if (x < bounds.left + halfW) x = bounds.left + halfW;
    if (x > bounds.right - halfW) x = bounds.right - halfW;
    // Relajamos clamp inferior: permitimos que la cámara baje hasta el borde inferior
    if (y < bounds.top + halfH) y = bounds.top + halfH;
    if (y > bounds.bottom - halfH) y = bounds.bottom - halfH;
    camera.viewfinder.position = Vector2(x, y);
  }

  /// Load a specific level
  Future<void> loadLevel(int levelNumber) async {
    resumeEngine(); // Asegurar que el juego no esté pausado
    currentLevel = levelNumber;

    // Update music based on level type (boss vs normal)
    AudioService.playBgmForRoute('/jugar', level: currentLevel);

    world.removeFromParent();
    world = LevelManager.getLevel(levelNumber);
    await add(world);
    // Full reset (used after Game Over)
    resetStats();
    emitHud(force: true);

    // Trigger Cinematic for Boss Levels
    String? cinematicPath;
    if (currentLevel == 4) {
      cinematicPath = 'assets/images/Videos/cinematica_guardian_bosque.mp4';
    } else if (currentLevel == 7) {
      cinematicPath = 'assets/images/Videos/cinematica_megapistonbot.mp4';
    } else if (currentLevel == 9) {
      cinematicPath = 'assets/images/Videos/cinematica_golemguardian.mp4';
    } else if (currentLevel == 10) {
      cinematicPath = 'assets/images/Videos/cinematica_doctor_triangulus.mp4';
    }

    if (cinematicPath != null) {
      cinematicPathNotifier.value = cinematicPath;
      isCinematicPlaying = true;
      emitHud();
      pauseEngine();
      overlays.add('cinematic');
      AudioService.stopMusic();
    }
  }

  /// Reload but KEEP elapsedTime (no timer reset) - used from pause menu
  Future<void> reloadLevelKeepTime() async {
    final savedTime = elapsedTime;
    final savedDeaths = deaths; // conservar estadísticas parciales

    // Use loadLevel logic but restore time/deaths afterwards
    // This ensures cinematics are triggered again because loadLevel has the trigger logic
    await loadLevel(currentLevel);

    // Restore time & deaths, lives stay as currently (reset by loadLevel but we might want to keep them?
    // Actually loadLevel resets stats including lives to 3.
    // If "Reiniciar Nivel" implies a fresh attempt, resetting lives to 3 is correct.
    // If we want to keep the "current run" state but just restart position, we should restore lives.
    // Usually "Restart Level" means "Try again from scratch", so full reset (lives=3) is standard.
    // But the method name "KeepTime" suggests we are in a speedrun context.

    // Let's stick to the user request: "reinicia todo el nivel ... desde cinematica".
    // loadLevel() already does exactly this: resets stats, reloads world, triggers cinematic.
    // So we just need to restore elapsedTime and deaths if we really want to keep them.

    elapsedTime = savedTime;
    deaths = savedDeaths;
  }

  /// Go to next level
  Future<void> nextLevel() async {
    await loadLevel(currentLevel + 1);
  }

  /// Reiniciar jugador al punto de aparición después de morir
  void jugadorMurio() {
    deaths++;
    if (lives > 0) {
      lives -= 1;
    }
    if (lives <= 0 && !overlays.isActive('gameOver')) {
      pauseEngine(); // Pausar el juego al mostrar Game Over
      overlays.add('gameOver');
      AudioService.playGameOver();
    }
    emitHud();
  }

  /// El jugador alcanzó la meta
  Future<void> nivelCompletado() async {
    // Guardado automático de progreso
    try {
      final sup = SupabaseService();

      // SIEMPRE desbloquear localmente para la sesión actual
      sup.unlockLevel('local_session', currentLevel + 1);

      final userId = sup.userId;
      if (userId != null) {
        // Save score (fire and forget to not block UI)
        sup.submitScore(
          userId: userId,
          levelId: currentLevel.toString(),
          score: score,
          time: elapsedTime,
          deaths: deaths,
          collectibles: fragmentsCollected,
        );

        // Unlock next level in DB
        sup.unlockLevel(userId, currentLevel + 1);
        print('Progreso guardado automáticamente para nivel $currentLevel');
      }
    } catch (e) {
      print('Error al guardar progreso automático: $e');
    }

    // Mostrar overlay de victoria para permitir continuar manualmente.
    // Para niveles finales podría mostrarse mensaje distinto.
    pauseEngine(); // Pausar el juego al ganar
    overlays.add('victory');
    AudioService.playVictory();
  }

  /// Reset level statistics
  void resetStats() {
    deaths = 0;
    elapsedTime = 0.0;

    // Check for "50 Vidas" power-up
    SharedPreferences.getInstance().then((prefs) {
      final activePowerUps = prefs.getStringList('active_powerups') ?? [];
      final extraLives = prefs.getBool('effect_50_lives') ?? false;
      lives = extraLives ? 50 : 7;
      emitHud();
    });

    fragmentsCollected = 0;
    diaryPagesCollected.clear();
    bandageGirlRescued = false;
    isLevelCompleting = false;
    showBossHealth = false;
    bossHealth = 5;
    // NOTE: score is NOT reset here, allowing it to accumulate across levels in a single run.
    emitHud();
  }

  /// Reinicia el estado de las sierras seguidoras (por muerte fuera de colisión)
  void resetFollowSaws() {
    for (final saw in world.children.whereType<Saw>()) {
      if (saw.movePattern == MovePattern.follow) {
        saw.resetAfterKill();
      }
    }
  }

  // Toggle global debug for parallax helper with F3
  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.f3) {
      print(
        '[DEBUG] F3 presionado - agregar lógica de toggling parallax debug',
      );
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // Registro de coleccionables
  void registerFragmentCollected({bool main = false}) {
    if (main) {
      nivelCompletado();
    } else {
      fragmentsCollected += 1;
      emitHud();
    }
  }

  void registerDiaryPage(int page) {
    diaryPagesCollected.add(page);
    emitHud();
  }

  void registerBandageGirlRescued() {
    bandageGirlRescued = true;
    emitHud();
  }

  void registerStoryNoteCollected(int levelIndex) {
    // Unlock history for this level
    final sup = SupabaseService();
    // Use a special key for history unlocks, e.g., 'history_unlocked_levels'
    // For now, we'll just use a local set in SupabaseService or similar
    sup.unlockHistory(levelIndex);

    // Also track in current session
    diaryPagesCollected.add(levelIndex);
    emitHud();
  }

  // Boss Health Logic
  int bossHealth = 5;
  int maxBossHealth = 5;
  bool showBossHealth = false;

  // Slow Time flag (set by player power)
  bool isSlowTimeActive = false;

  // Cinematic state
  bool isCinematicPlaying = false;

  void emitHud({bool force = false}) {
    final current = hudNotifier.value;
    final newState = HUDState(
      lives: lives,
      level: currentLevel,
      time: elapsedTime,
      fragments: fragmentsCollected,
      diaryPages: diaryPagesCollected.length,
      bandageGirl: bandageGirlRescued,
      score: score,
      superpoderCooldown: jugador?.superpoderCooldown ?? 0.0,
      escudoCooldown: jugador?.escudoCooldown ?? 0.0,
      escudoActivo: jugador?.escudoActivo ?? false,
      superSaltoCooldown: jugador?.superSaltoCooldown ?? 0.0,
      tiempoLentoCooldown: jugador?.tiempoLentoCooldown ?? 0.0,
      tiempoLentoActivo: jugador?.tiempoLentoActivo ?? false,
      bossHealth: bossHealth,
      maxBossHealth: maxBossHealth,
      showBossHealth: showBossHealth,
      isCinematicPlaying: isCinematicPlaying,
    );
    if (force || newState != current) {
      hudNotifier.value = newState;
    }
  }
}

/// Estructura de estado para el HUD
class HUDState {
  final int lives;
  final int level;
  final double time;
  final int fragments;
  final int diaryPages;
  final bool bandageGirl;
  final int score;
  final double superpoderCooldown;
  final double escudoCooldown;
  final bool escudoActivo;
  final double superSaltoCooldown;
  final double tiempoLentoCooldown;
  final bool tiempoLentoActivo;
  final int bossHealth;
  final int maxBossHealth;
  final bool showBossHealth;
  final bool isCinematicPlaying;

  const HUDState({
    required this.lives,
    required this.level,
    required this.time,
    required this.fragments,
    required this.diaryPages,
    required this.bandageGirl,
    required this.score,
    required this.superpoderCooldown,
    this.escudoCooldown = 0.0,
    this.escudoActivo = false,
    this.superSaltoCooldown = 0.0,
    this.tiempoLentoCooldown = 0.0,
    this.tiempoLentoActivo = false,
    this.bossHealth = 0,
    this.maxBossHealth = 5,
    this.showBossHealth = false,
    this.isCinematicPlaying = false,
  });
  @override
  bool operator ==(Object other) =>
      other is HUDState &&
      lives == other.lives &&
      level == other.level &&
      (time - other.time).abs() < 0.001 &&
      fragments == other.fragments &&
      diaryPages == other.diaryPages &&
      bandageGirl == other.bandageGirl &&
      score == other.score &&
      (superpoderCooldown - other.superpoderCooldown).abs() < 0.001 &&
      (escudoCooldown - other.escudoCooldown).abs() < 0.001 &&
      escudoActivo == other.escudoActivo &&
      (superSaltoCooldown - other.superSaltoCooldown).abs() < 0.001 &&
      (tiempoLentoCooldown - other.tiempoLentoCooldown).abs() < 0.001 &&
      tiempoLentoActivo == other.tiempoLentoActivo &&
      bossHealth == other.bossHealth &&
      maxBossHealth == other.maxBossHealth &&
      showBossHealth == other.showBossHealth &&
      isCinematicPlaying == other.isCinematicPlaying;
  @override
  int get hashCode => Object.hash(
    lives,
    level,
    time.floor(),
    fragments,
    diaryPages,
    bandageGirl,
    score,
    superpoderCooldown.floor(),
    escudoCooldown.floor(),
    escudoActivo,
    superSaltoCooldown.floor(),
    tiempoLentoCooldown.floor(),
    tiempoLentoActivo,
    bossHealth,
    maxBossHealth,
    showBossHealth,
    isCinematicPlaying,
  );
}
