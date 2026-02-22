import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../squishy_dash_game.dart';
import '../worlds/world_bounds.dart';
import 'obstacles.dart';
import '../services/audio_service.dart';

/// Estados del jugador para la máquina de estados finitos
enum EstadoJugador {
  idle, // Pose base
  corriendoDerecha, // Corriendo Derecha
  corriendoIzquierda, // Corriendo Izquierda
  saltando, // Saltando
  cayendo, // Cayendo
  aterrizando, // Aterrizando
  agarreParedDerecha, // Agarre de pared derecha
  agarreParedIzquierda, // Agarre de pared izquierda
  dobleSalto, // Doble salto habilidad
  dashDerecha, // Dash Derecha
  dashIzquierda, // Dash Izquierda
  aplastamiento, // Aplastamiento (Ground Pound)
  muriendo, // Muerte (3 fases)
  victoria, // Celebrando victoria
}

/// Componente principal del jugador - Squishy
class Jugador extends SpriteAnimationGroupComponent<EstadoJugador>
    with
        HasGameReference<SquishyDashGame>,
        CollisionCallbacks,
        KeyboardHandler {
  // Propiedades de movimiento
  static const double velocidadMovimiento = 150.0;
  static const double fuerzaSalto = -400.0;
  static const double gravedad = 980.0;
  static const double velocidadMaxCaida = 400.0;
  static const double velocidadDeslizamientoPared = 50.0;
  static const double fuerzaSaltoPared = -350.0;
  static const double impulsoHorizontalPared = 200.0;

  // Variables de estado
  Vector2 velocity = Vector2.zero();
  bool enSuelo = false;
  int _contactosSuelo = 0; // Contador para manejar múltiples bloques de suelo
  bool tocandoParedDerecha = false;
  bool tocandoParedIzquierda = false;
  bool mirandoDerecha = true;
  int saltosRestantes = 2; // Permite doble salto
  bool puedeDoubleSaltar = true;
  bool aplastamientoActivo = false;
  
  // Superpoder
  bool superpoderActivo = false;
  double superpoderTimer = 0.0;
  double superpoderDuracion = 0.2; // Duración del dash
  double superpoderCooldown = 0.0;

  // Tracking de entrada
  bool moverIzquierda = false;
  bool moverDerecha = false;
  bool saltoPresionado = false;
  
  // Spawn
  late Vector2 spawnPosition;

  // Fase de muerte (1, 2, 3)
  int faseMuerte = 0;
  double tiempoMuerte = 0;
  double _invulnerableTimer = 0.0; // Tiempo de invulnerabilidad tras reaparecer
  double _continuousFallTimer = 0.0; // Timer for continuous falling state
  
  Jugador({required this.spawnPosition});
  
  // Sprites especiales
  Sprite? spriteAplastamiento;
  Sprite? spriteAplastamientoFinal;

  bool get esInvulnerable =>
      _invulnerableTimer > 0 ||
      superpoderActivo ||
      aplastamientoActivo ||
      current == EstadoJugador.muriendo;

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    // Horizontal movement
    final isLeft = keysPressed.contains(LogicalKeyboardKey.keyA);
    final isRight = keysPressed.contains(LogicalKeyboardKey.keyD);

    moverIzquierda = isLeft;
    moverDerecha = isRight;

    // Jump (Space)
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.space) {
      activarSalto();
      return true;
    }

    // Dash (Q)
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.keyQ) {
      activarSuperpoder();
      return true;
    }

    // Ground Pound (S or Down Arrow)
    if (event is KeyDownEvent && 
       (event.logicalKey == LogicalKeyboardKey.keyS || event.logicalKey == LogicalKeyboardKey.arrowDown)) {
      activarAplastamiento();
      return true;
    }
    
    return super.onKeyEvent(event, keysPressed);
  }

  void setMoverIzquierda(bool mover) {
    moverIzquierda = mover;
  }

  void setMoverDerecha(bool mover) {
    moverDerecha = mover;
  }

  void activarSalto() {
    if (enSuelo || saltosRestantes > 0) {
      if (!enSuelo) {
        // Double jump
        saltosRestantes--;
        current = EstadoJugador.dobleSalto;
        // Para que salte 3 veces más alto: v2 = v1 * sqrt(3) ≈ v1 * 1.732
        velocity.y = fuerzaSalto * 1.732;
      } else {
        // Regular jump
        current = EstadoJugador.saltando;
        saltosRestantes = 1;
        velocity.y = fuerzaSalto;
      }
      enSuelo = false;
    }
  }

  void activarAplastamiento() {
    if (!enSuelo && !aplastamientoActivo && current != EstadoJugador.muriendo) {
      aplastamientoActivo = true;
      velocity.x = 0; // Detener movimiento horizontal
      velocity.y = 800.0; // Velocidad de caída rápida
      current = EstadoJugador.aplastamiento; 
    }
  }
  // Power-up flags
  bool _doubleSpeedActive = false;
  int _bossImmunityHits = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Cargar power-ups activos
    final prefs = await SharedPreferences.getInstance();
    _doubleSpeedActive = prefs.getBool('effect_double_speed') ?? false;
    if (prefs.getBool('effect_boss_immunity') ?? false) {
      _bossImmunityHits = 3;
    }

    position = spawnPosition.clone();
    size = Vector2(40, 40);
    anchor = Anchor.center;

    add(RectangleHitbox());
    
    animations = {}; 
    
    try {
      await _cargarAnimaciones();
      current = EstadoJugador.idle;
    } catch (e) {
      print('Error loading player animations: $e');
      // Fallback to avoid crash
      final placeholder = await game.loadSprite('Componentes/sierra.png'); // Use any available sprite
      final fallbackAnim = SpriteAnimation.spriteList([placeholder], stepTime: 1);
      animations = {
        EstadoJugador.idle: fallbackAnim,
        EstadoJugador.corriendoDerecha: fallbackAnim,
        EstadoJugador.corriendoIzquierda: fallbackAnim,
        EstadoJugador.saltando: fallbackAnim,
        EstadoJugador.cayendo: fallbackAnim,
        EstadoJugador.aterrizando: fallbackAnim,
        EstadoJugador.agarreParedDerecha: fallbackAnim,
        EstadoJugador.agarreParedIzquierda: fallbackAnim,
        EstadoJugador.dobleSalto: fallbackAnim,
        EstadoJugador.dashDerecha: fallbackAnim,
        EstadoJugador.dashIzquierda: fallbackAnim,
        EstadoJugador.aplastamiento: fallbackAnim,
        EstadoJugador.muriendo: fallbackAnim,
        EstadoJugador.victoria: fallbackAnim,
      };
      current = EstadoJugador.idle;
    }

    print('Jugador Loaded with Spawn: $spawnPosition');
  }

  Future<void> _cargarAnimaciones() async {
    final spritePoseBase = await game.loadSprite('jugador/jugador_pose_base.png');
    final spriteCorriendoDerecha = await game.loadSprite('jugador/Jugador_corriendo_derecha.png');
    final spriteCorriendoIzquierda = await game.loadSprite('jugador/Jugador_corriendo_izquierda.png');
    final spriteDashDerecha = await game.loadSprite('jugador/Dash_Derecha.png');
    final spriteDashIzquierda = await game.loadSprite('jugador/Dash_Izquierda.png');
    final spriteSaltando = await game.loadSprite('jugador/jugador_saltando.png');
    final spriteCayendo = await game.loadSprite('jugador/jugador_cayendo.png');
    final spriteAterrizando = await game.loadSprite('jugador/jugador_aterrizando.png');
    final spriteAgarreParedDerecha = await game.loadSprite('jugador/jugador_agarre_pared_derecha.png');
    final spriteAgarreParedIzquierda = await game.loadSprite('jugador/jugador_agarre_pared_izquierda.png');
    final spriteDobleSalto = await game.loadSprite('jugador/jugador_doble_salto_habilidad.png');
    final spriteMuerteFase1 = await game.loadSprite('jugador/jugador_muerte_fase_1.png');
    final spriteMuerteFase2 = await game.loadSprite('jugador/jugador_muerte_fase_2.png');
    final spriteMuerteFaseFinal = await game.loadSprite('jugador/jugador__muerte_fase_final.png');
    final spriteVictoria = await game.loadSprite('jugador/jugador_celebrando_victoria.png');
    
    // Ground Pound Sprites
    final spriteAplastamiento = await game.loadSprite('jugador/jugador_aplastamiento.png');
    final spriteAplastamientoFinal = await game.loadSprite('jugador/jugador_aplastamiento_final.png');

    // Animation: Base -> Running (2 frames) to simulate movement
    final runningAnim = SpriteAnimation.spriteList(
      [spritePoseBase, spriteCorriendoDerecha],
      stepTime: 0.15,
    );

    animations = {
      EstadoJugador.idle: SpriteAnimation.spriteList([spritePoseBase], stepTime: 0.2),
      EstadoJugador.corriendoDerecha: runningAnim,
      EstadoJugador.corriendoIzquierda: runningAnim, // Will be flipped
      EstadoJugador.saltando: SpriteAnimation.spriteList([spriteSaltando], stepTime: 0.2),
      EstadoJugador.cayendo: SpriteAnimation.spriteList([spriteCayendo], stepTime: 0.2),
      EstadoJugador.aterrizando: SpriteAnimation.spriteList([spriteAterrizando], stepTime: 0.1),
      EstadoJugador.agarreParedDerecha: SpriteAnimation.spriteList([spriteAgarreParedDerecha], stepTime: 0.2),
      EstadoJugador.agarreParedIzquierda: SpriteAnimation.spriteList([spriteAgarreParedIzquierda], stepTime: 0.2),
      EstadoJugador.dobleSalto: SpriteAnimation.spriteList([spriteDobleSalto], stepTime: 0.15),
      EstadoJugador.dashDerecha: SpriteAnimation.spriteList([spriteDashDerecha], stepTime: 0.1),
      EstadoJugador.dashIzquierda: SpriteAnimation.spriteList([spriteDashIzquierda], stepTime: 0.1),
      EstadoJugador.muriendo: SpriteAnimation.spriteList([spriteMuerteFase1, spriteMuerteFase2, spriteMuerteFaseFinal], stepTime: 0.2, loop: false),
      EstadoJugador.victoria: SpriteAnimation.spriteList([spriteVictoria], stepTime: 0.3, loop: true),
      EstadoJugador.aplastamiento: SpriteAnimation.spriteList([spriteAplastamiento], stepTime: 1, loop: true),
    };
    
    this.spriteAplastamiento = spriteAplastamiento;
    this.spriteAplastamientoFinal = spriteAplastamientoFinal;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (current == EstadoJugador.muriendo) return;

    if (_invulnerableTimer > 0) _invulnerableTimer -= dt;
    if (superpoderCooldown > 0) superpoderCooldown -= dt;

    if (superpoderActivo) {
      superpoderTimer -= dt;
      if (superpoderTimer <= 0) {
        superpoderActivo = false;
        velocity.x = 0;
      }
      _actualizarSuperpoder(dt);
    } else if (aplastamientoActivo) {
      velocity.x = 0;
      velocity.y = 800.0;
      position.y += velocity.y * dt;
      if (current != EstadoJugador.aplastamiento) current = EstadoJugador.aplastamiento;
      _verificarColisionesAplastamiento();
      
      final nextPosition = position;
      final levelRect = LevelBounds.getRect(game.currentLevel);
      if (nextPosition.y + size.y / 2 > levelRect.bottom) {
        position.y = levelRect.bottom - size.y / 2;
        enSuelo = true;
        velocity.y = 0;
        aplastamientoActivo = false;
      }
    } else {
      _actualizarMovimiento(dt);
      _actualizarEstado();
      
      if (current == EstadoJugador.cayendo) {
        _continuousFallTimer += dt;
        if (_continuousFallTimer > 1.5) morir();
      } else {
        _continuousFallTimer = 0;
      }
    }
    _verificarLimites();

    bool isDirectionalState = 
        current == EstadoJugador.dashDerecha ||
        current == EstadoJugador.dashIzquierda ||
        current == EstadoJugador.agarreParedDerecha ||
        current == EstadoJugador.agarreParedIzquierda;

    if (isDirectionalState) {
        if (scale.x < 0) flipHorizontally();
    } else {
        if (mirandoDerecha && scale.x < 0) flipHorizontally();
        if (!mirandoDerecha && scale.x > 0) flipHorizontally();
    }
  }

  void _verificarColisionesAplastamiento() {
    for (final c in game.world.children.whereType<PositionComponent>()) {
      if (toRect().overlaps(c.toRect())) {
        if (c is Saw && c.parent != null) {
          // Eliminar sierras
          final sawPos = c.position.clone();
          final movePattern = c.movePattern;
          final speed = c.speed;
          c.removeFromParent();
          game.score += 100;
          game.emitHud();
          Future.delayed(const Duration(seconds: 5), () {
            if (game.world.parent != null) {
              game.world.add(
                Saw(position: sawPos, movePattern: movePattern, speed: speed),
              );
            }
          });
        } else if (c is Spike && c.parent != null) {
          // Eliminar pinchos
          final spikePos = c.position.clone();
          c.takeDamage(1);
          if (c.parent == null) {
             Future.delayed(const Duration(seconds: 5), () {
                if (game.world.parent != null) {
                  game.world.add(Spike(position: spikePos));
                }
             });
          }
        }
        // Nota: El daño a enemigos/jefes se maneja en sus propias clases (onCollisionStart)
        // Pero necesitamos asegurarnos de que detecten 'aplastamientoActivo'
      }
    }
  }

  void activarSuperpoder() {
    if (superpoderCooldown <= 0 && !superpoderActivo && !aplastamientoActivo) {
      superpoderActivo = true;
      superpoderTimer = superpoderDuracion;
      superpoderCooldown = 5.0;
      current = mirandoDerecha ? EstadoJugador.dashDerecha : EstadoJugador.dashIzquierda;
      velocity.x = mirandoDerecha ? 600.0 : -600.0;
      velocity.y = 0;
    }
  }

  void _actualizarSuperpoder(double dt) {
    position.x += velocity.x * dt;
    for (final c in game.world.children.whereType<PositionComponent>()) {
      // Destroy saws and spikes on dash
      if (c is Saw && c.parent != null) {
        if (toRect().overlaps(c.toRect())) {
          final sawPos = c.position.clone();
          final movePattern = c.movePattern;
          final speed = c.speed;
          c.removeFromParent();
          game.score += 100;
          game.hudNotifier.value = HUDState(
            lives: game.lives,
            level: game.currentLevel,
            time: game.elapsedTime,
            fragments: game.fragmentsCollected,
            diaryPages: game.diaryPagesCollected.length,
            bandageGirl: game.bandageGirlRescued,
            score: game.score,
            superpoderCooldown: superpoderCooldown,
            bossHealth: game.bossHealth,
            maxBossHealth: game.maxBossHealth,
            showBossHealth: game.showBossHealth,
          );
          Future.delayed(const Duration(seconds: 5), () {
            // Re-add saw after 5s (if world still present)
            if (game.world.parent != null) {
              game.world.add(
                Saw(position: sawPos, movePattern: movePattern, speed: speed),
              );
            }
          });
        }
      } else if (c is Spike && c.parent != null) {
        if (toRect().overlaps(c.toRect())) {
          final spikePos = c.position.clone();
          // Damage or remove spike on dash
          c.takeDamage(1);
          // If removed (hp <= 0), regenerate after 5s
          if (c.parent == null) {
             Future.delayed(const Duration(seconds: 5), () {
                if (game.world.parent != null) {
                  game.world.add(Spike(position: spikePos));
                }
             });
          }
        }
      }
    }
  }

  void recogerFragmento() {
    game.registerFragmentCollected();
  }

  void recogerPaginaDiario(int page) {
    game.registerDiaryPage(page);
  }

  void rescatarBandageGirl() {
    game.registerBandageGirlRescued();
  }

  void _actualizarMovimiento(double dt) {
    velocity.x = 0;
    final speed = _doubleSpeedActive ? velocidadMovimiento * 2 : velocidadMovimiento;
    
    if (moverIzquierda && !moverDerecha) {
      velocity.x = -speed;
      mirandoDerecha = false;
    } else if (moverDerecha && !moverIzquierda) {
      velocity.x = speed;
      mirandoDerecha = true;
    }

    if (!enSuelo) {
      velocity.y += gravedad * dt;
      velocity.y = velocity.y.clamp(-double.infinity, velocidadMaxCaida);
    }

    if ((tocandoParedDerecha || tocandoParedIzquierda) && velocity.y > 0) {
      velocity.y = velocidadDeslizamientoPared;
      saltosRestantes = 2;
    }

    // LOG de depuración de movimiento (Throttled)
    if (game.elapsedTime % 1.0 < dt) {
      print('[JUGADOR] Posición: (x: '
        + position.x.toStringAsFixed(2)
        + ', y: '
        + position.y.toStringAsFixed(2)
        + ')  Vel: (x: '
        + velocity.x.toStringAsFixed(2)
        + ', y: '
        + velocity.y.toStringAsFixed(2)
        + ')  Estado: '
        + current.toString());
    }

    // Simular movimiento y colisión con el suelo
    final nextPosition = position + velocity * dt;
    final levelRect = LevelBounds.getRect(game.currentLevel);
    // Si va a caer por debajo del suelo, lo detenemos justo en el suelo
    if (nextPosition.y + size.y / 2 > levelRect.bottom) {
      position.y = levelRect.bottom - size.y / 2;
      enSuelo = true;
      velocity.y = 0;
    } else {
      position = nextPosition;
    }
  }

  void _actualizarEstado() {
    if (velocity.y > 50 && !enSuelo) {
      if (tocandoParedDerecha) {
        // User request: "si el jugador se pega a una pared del lado derecho ... estaria jugador agarre pared izquierda"
        current = EstadoJugador.agarreParedIzquierda;
      } else if (tocandoParedIzquierda) {
        // User request: "si el jugador se agarra del lado izquierdo ... se usa jugador agarre lado derecha"
        current = EstadoJugador.agarreParedDerecha;
      } else {
        current = EstadoJugador.cayendo;
      }
    } else if (velocity.y < -50 && !enSuelo) {
      if (current != EstadoJugador.dobleSalto) {
        current = EstadoJugador.saltando;
      }
    } else {
      if (enSuelo) {
        // Use a small threshold to ensure tiny velocities (floating point)
        // don't trigger running animation.
        if (velocity.x.abs() > 10) {
          current = velocity.x > 0 ? EstadoJugador.corriendoDerecha : EstadoJugador.corriendoIzquierda;
        } else {
          current = EstadoJugador.idle;
        }
      }
    }
  }

  void _verificarLimites() {
    // Clamp horizontally to level bounds and decide death threshold using
    // explicit level bounds (safer than visibleWorldRect which may include
    // extra space below platforms).
    final levelRect = LevelBounds.getRect(game.currentLevel);
    position.x = position.x.clamp(levelRect.left, levelRect.right - size.x);

    // If the player falls below the playable area (level bottom + small margin), die immediately.
    final deathThreshold = levelRect.bottom + 100; 
    if (position.y > deathThreshold) {
       morir();
       return;
    }
  }

  void morir() {
    if (esInvulnerable) return;
    if (current == EstadoJugador.muriendo) return; // Extra safety

    current = EstadoJugador.muriendo;
    velocity = Vector2.zero();
    aplastamientoActivo = false;

    game.lives -= 1;
    game.emitHud();

    if (game.lives > 0) {
      Future.delayed(const Duration(milliseconds: 600), reapareceer);
    } else {
      // Llama a la lógica global de Game Over para mostrar overlay y pausar el engine
      game.jugadorMurio();
    }
  }

  void reapareceer() {
    position = spawnPosition.clone();
    velocity = Vector2.zero();
    current = EstadoJugador.idle;
    _invulnerableTimer = 2.0;
    _continuousFallTimer = 0;
    enSuelo = false;
    aplastamientoActivo = false;
    if (!mirandoDerecha) {
      mirandoDerecha = true;
    }
  }

  void recibirDano(int damage) {
    if (esInvulnerable || current == EstadoJugador.muriendo) return;

    // Verificar inmunidad a bosses (si el daño viene de un boss)
    // Asumimos que daño > 0 es un golpe.
    // Podríamos pasar un flag 'isBossDamage' pero por ahora asumimos que los bosses hacen daño.
    // Si queremos ser estrictos, deberíamos saber la fuente.
    // Pero como 'Inmune a Bosses' dice '3 golpes de cualquier jefe', podemos usar el contador.
    // Si el daño es alto (ej. bosses hacen daño por contacto), lo mitigamos.
    // O simplemente mitigamos los primeros 3 daños recibidos si el flag está activo.
    
    if (_bossImmunityHits > 0) {
      _bossImmunityHits--;
      // Efecto visual de escudo bloqueando
      game.add(
        TextComponent(
          text: '¡BLOQUEADO!',
          position: position.clone()..y -= 30,
          textRenderer: TextPaint(
            style: const TextStyle(
              color: Colors.blue,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        )..anchor = Anchor.center,
      );
      
      // Pequeña invulnerabilidad post-bloqueo
      _invulnerableTimer = 1.0;
      return;
    }

    // Aplicar daño
    if (game.lives > 0) {
      game.lives -= damage;
      game.emitHud();
      
      if (game.lives <= 0) {
        morir();
      } else {
        // Invulnerabilidad temporal y feedback visual
        _invulnerableTimer = 1.5;
        // Opcional: Pequeño empuje o flash
        velocity.y = -200; // Pequeño salto de dolor
        if (mirandoDerecha) {
          velocity.x = -200;
        } else {
          velocity.x = 200;
        }
      }
    }
  }

  void entrarSuelo() {
    _contactosSuelo++;
    enSuelo = true;
    velocity.y = 0;
    if (aplastamientoActivo) {
      aplastamientoActivo = false;
      // Efecto visual de impacto
      if (spriteAplastamientoFinal != null) {
        // Create a temporary component for the impact effect
        final impact = SpriteComponent(
          sprite: spriteAplastamientoFinal,
          position: position.clone(),
          size: size * 1.5, // Slightly larger
          anchor: Anchor.center,
          priority: 10,
        );
        game.world.add(impact);
        // Remove after 0.3s
        Future.delayed(const Duration(milliseconds: 300), () {
          impact.removeFromParent();
        });
      }
      
      // Screen shake or particles could go here
    }
  }

  void salirSuelo() {
    _contactosSuelo--;
    if (_contactosSuelo <= 0) {
      enSuelo = false;
      _contactosSuelo = 0;
    }
  }

  void victoria() {
    if (current == EstadoJugador.victoria) return; // Prevent multiple triggers
    
    // Start celebration sequence
    game.isLevelCompleting = true;
    current = EstadoJugador.victoria;
    velocity = Vector2.zero();
    aplastamientoActivo = false;
    
    // Play victory music once
    AudioService.playMusicOnce('Victoria.mp3');
    
    // Show victory overlay immediately
    game.nivelCompletado();
  }

  void activarCheckpoint(Vector2 posicionCheckpoint) {
    spawnPosition.setFrom(posicionCheckpoint);
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is Saw && !esInvulnerable && !superpoderActivo && !aplastamientoActivo) {
      morir();
    }
  }
}
