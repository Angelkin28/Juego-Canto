import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'dart:math' as math;
import '../squishy_dash_game.dart';
import '../utils/gif_helper.dart';
import 'jugador.dart';

import 'package:flutter/material.dart';
import 'collectibles.dart';

enum EnemyState { walking, attacking, casting, jumping }

/// Boss 1: Forest Guardian (Level 4)
class ForestGuardian extends SpriteAnimationComponent
    with CollisionCallbacks, HasGameReference<SquishyDashGame> {
  ForestGuardian({
    required Vector2 position,
    this.patrolDistance = 150,
    this.speed = 70,
  }) : super(
         position: position,
         size: Vector2(80, 80),
       ); // Double player size (40x2)

  final double patrolDistance;
  final double speed;

  Vector2 _startPosition = Vector2.zero();
  int _direction = 1; // 1 = Right, -1 = Left
  EnemyState _state = EnemyState.walking;

  late SpriteAnimation _walkRightAnim;
  late SpriteAnimation _walkLeftAnim;
  late SpriteAnimation _attackAnim;
  late SpriteAnimation _jumpAnim;

  double _stateTimer = 0;

  // Boss Stats
  int hp = 15;
  double _invulnerabilityTimer = 0;
  bool _attackDamageDealt = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    anchor = Anchor.center;
    _startPosition = position.clone();
    add(RectangleHitbox(size: size * 0.6, position: size * 0.2));

    try {
      _walkRightAnim = await GifHelper.loadGif(
        'Boss/GuardianDelBosque/Guardian_del_blosque_caminar_derecha.gif',
      );
      _walkLeftAnim = await GifHelper.loadGif(
        'Boss/GuardianDelBosque/Guardian_del_blosque_caminar_izquierda.gif',
      );
      _attackAnim = await GifHelper.loadGif(
        'Boss/GuardianDelBosque/Guardian_del_blosque_ataque.gif',
      );
      try {
        _jumpAnim = await GifHelper.loadGif(
          'Boss/GuardianDelBosque/Guardian_del_blosque_saltando.gif',
        );
      } catch (e) {
        print('Jump anim not found, using walk');
        _jumpAnim = _walkRightAnim;
      }
    } catch (e) {
      print('Error loading ForestGuardian GIFs: $e');
      final sprite = await game.loadSprite('Componentes/sierra.png');
      _walkRightAnim = SpriteAnimation.spriteList([sprite], stepTime: 1);
      _walkLeftAnim = _walkRightAnim;
      _attackAnim = _walkRightAnim;
      _jumpAnim = _walkRightAnim;
    }
    size = Vector2(90, 90);
    animation = _walkRightAnim;
    add(RectangleHitbox(size: size * 0.6, position: size * 0.2));

    // Initialize HUD for boss
    game.bossHealth = hp;
    game.maxBossHealth = 15;
    game.emitHud();
  }

  @override
  void update(double dt) {
    if ((game as SquishyDashGame).isLevelCompleting) return;
    super.update(dt);

    if (_invulnerabilityTimer > 0) {
      _invulnerabilityTimer -= dt;
      // Blink effect
      opacity = (_invulnerabilityTimer * 10).toInt() % 2 == 0 ? 1.0 : 0.5;
    } else {
      opacity = 1.0;
    }

    _stateTimer -= dt;
    final player = game.world.children.whereType<Jugador>().firstOrNull;

    // Salir del estado de ataque cuando el timer expira
    if (_state == EnemyState.attacking && _stateTimer <= 0) {
      _enterState(EnemyState.walking);
    }

    // Follow AI
    if (player != null && player.current != EstadoJugador.muriendo) {
      final dist = position.distanceTo(player.position);
      final horizontalDist = (player.position.x - position.x).abs();

      // Difficulty Scaling
      double currentSpeed = speed * (1.25 + (hp <= 5 ? 0.50 : (hp <= 10 ? 0.25 : 0.0)));
      final slowMult = (game as SquishyDashGame).isSlowTimeActive ? 0.3 : 1.0;
      final chaseSpeed = currentSpeed * slowMult;

      // Only follow if player is within 450 pixels
      if (horizontalDist < 450) {
        // Horizontal Movement with deadzone
        if (horizontalDist > 30) {
          if (player.position.x < position.x) {
            position.x -= chaseSpeed * dt;
            if (_direction != -1) {
              _direction = -1;
              _updateAnimation();
            }
          } else {
            position.x += chaseSpeed * dt;
            if (_direction != 1) {
              _direction = 1;
              _updateAnimation();
            }
          }
        }

        // Vertical Movement (Jumping/Chasing in air)
        if (player.position.y < position.y - 50) {
          position.y -= chaseSpeed * 1.5 * dt; // Jump up
          if (_state != EnemyState.jumping && _state != EnemyState.attacking) {
            _enterState(EnemyState.jumping);
          }
        } else if (position.y < _startPosition.y) {
          // Gravity/Return to ground
          position.y += chaseSpeed * 1.5 * dt;
          if (position.y >= _startPosition.y) {
            position.y = _startPosition.y;
            if (_state == EnemyState.jumping) {
              _enterState(EnemyState.walking);
            }
          }
        }
      } else if (position.y < _startPosition.y) {
        // Return to ground if too far
         position.y += chaseSpeed * 1.5 * dt;
         if (position.y >= _startPosition.y) position.y = _startPosition.y;
      }

      // Iniciar animación de ataque si está cerca
      if (dist < 80 && _state != EnemyState.attacking) {
        _enterState(EnemyState.attacking);
      } else if (_state != EnemyState.attacking &&
          _state != EnemyState.jumping &&
          _state != EnemyState.walking) {
        _enterState(EnemyState.walking);
      }
    }
  }

  void _updateAnimation() {
    if (_state == EnemyState.attacking) return;

    if (_state == EnemyState.jumping) {
      animation = _jumpAnim;
      return;
    }

    if (_direction == 1) {
      animation = _walkRightAnim;
    } else {
      animation = _walkLeftAnim;
    }
  }

  void _enterState(EnemyState newState) {
    _state = newState;
    switch (newState) {
      case EnemyState.walking:
        _updateAnimation();
        break;
      case EnemyState.jumping:
        _updateAnimation();
        break;
      case EnemyState.attacking:
        animation = _attackAnim;
        _stateTimer = 1.0;
        _attackDamageDealt = false;
        break;
      default:
        break;
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Jugador) {
      if (other.superpoderActivo || other.aplastamientoActivo) {
        if (_invulnerabilityTimer <= 0) {
          int damage = other.aplastamientoActivo ? 2 : 1;
          hp -= damage;
          game.bossHealth = hp;
          game.emitHud();
          _invulnerabilityTimer = 1.5; // Invulnerable for 1.5s

          if (hp <= 0) {
            final bossPosition = position.clone();
            removeFromParent();
            game.score += 2000; // Boss kill bonus
            game.emitHud();

            // Setup cinematic callback
            game.onCinematicFinishedAction = () {
              // Drop Crystal after cinematic
              game.world.add(
                CoreFragment(
                  position: bossPosition,
                  color: const Color(0xFF00FF00),
                ),
              );
            };

            // Trigger Cinematic
            game.cinematicPathNotifier.value =
                'assets/images/Videos/cinematica_guardian_bosque_derrotado.mp4';
            game.isCinematicPlaying = true;
            game.emitHud();
            game.pauseEngine();
            game.overlays.add('cinematic');
          }
        }
      } else if (!other.esInvulnerable) {
        // Contacto directo con el jefe: muerte instantánea
        other.morir();
      }
    }
  }
}

/// Boss 2: Mega Piston Bot (Level 7)
class MegaPistonBot extends SpriteAnimationComponent
    with CollisionCallbacks, HasGameReference<SquishyDashGame> {
  MegaPistonBot({
    required Vector2 position,
    this.patrolDistance = 150,
    this.speed = 60,
  }) : super(position: position, size: Vector2(80, 80));

  final double patrolDistance;
  final double speed;

  Vector2 _startPosition = Vector2.zero();
  int _direction = 1;
  EnemyState _state = EnemyState.walking;

  late SpriteAnimation _walkAnim;
  late SpriteAnimation _jumpAnim;
  late SpriteAnimation _attackPhase1Anim;
  late SpriteAnimation _attackPhase2Anim;
  late SpriteAnimation _attackFinalAnim;

  int hp = 20;
  double _invulnerabilityTimer = 0;
  double _stateTimer = 0;
  bool _attackDamageDealt = false;

  // Physics
  double verticalVelocity = 0;
  static const double gravity = 980.0;
  static const double jumpForce =
      -550.0; // Similar to player (-400) but adjusted for boss feel

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    anchor = Anchor.center;
    _startPosition = position.clone();
    
    // Size and Hitbox consistent with Level 4 Boss
    size = Vector2(90, 90);
    add(RectangleHitbox(size: size * 0.6, position: size * 0.2));

    try {
      // Load Static PNGs / Sprites
      _walkAnim = SpriteAnimation.spriteList([await game.loadSprite('Boss/Megapistobot/Megapiston_correr_derecha.png')], stepTime: 1);
      _jumpAnim = SpriteAnimation.spriteList([await game.loadSprite('Boss/Megapistobot/Megapiston_Saltando.png')], stepTime: 1);
      _attackPhase1Anim = SpriteAnimation.spriteList([await game.loadSprite('Boss/Megapistobot/Megapiston_atacando_fase1.png')], stepTime: 1);
      _attackPhase2Anim = SpriteAnimation.spriteList([await game.loadSprite('Boss/Megapistobot/Megapiston_atacando_fase2.png')], stepTime: 1);
      _attackFinalAnim = SpriteAnimation.spriteList([await game.loadSprite('Boss/Megapistobot/Megapiston_atacando_fase_final.png')], stepTime: 1);
    } catch (e) {
      print('Error loading MegaPistonBot Sprites: $e');
      final sprite = await game.loadSprite('Componentes/sierra.png');
      _walkAnim = SpriteAnimation.spriteList([sprite], stepTime: 1);
      _jumpAnim = _walkAnim;
      _attackPhase1Anim = _walkAnim;
      _attackPhase2Anim = _walkAnim;
      _attackFinalAnim = _walkAnim;
    }
    animation = _walkAnim;

    game.bossHealth = hp;
    game.maxBossHealth = 20;
    game.emitHud();
  }

  @override
  void update(double dt) {
    if ((game as SquishyDashGame).isLevelCompleting) return;
    super.update(dt);

    if (_invulnerabilityTimer > 0) {
      _invulnerabilityTimer -= dt;
      opacity = (_invulnerabilityTimer * 10).toInt() % 2 == 0 ? 1.0 : 0.5;
    } else {
      opacity = 1.0;
    }

    _stateTimer -= dt;
    final player = game.world.children.whereType<Jugador>().firstOrNull;

    // Apply Gravity
    verticalVelocity += gravity * dt;
    position.y += verticalVelocity * dt;

    // Ground Check
    if (position.y >= _startPosition.y) {
      position.y = _startPosition.y;
      verticalVelocity = 0;
      if (_state == EnemyState.jumping) {
        _enterState(EnemyState.walking);
      }
    }

    // Follow AI
    if (player != null && player.current != EstadoJugador.muriendo) {
      final dist = position.distanceTo(player.position);
      final horizontalDist = (player.position.x - position.x).abs();

      // Difficulty Scaling
      double currentSpeed = speed;
      if (hp <= 5)
        currentSpeed *= 1.5;
      else if (hp <= 10)
        currentSpeed *= 1.25;

      // Only follow if player is within 450 pixels
      if (horizontalDist < 450) {
         // Horizontal Movement with deadzone
        if (_state != EnemyState.attacking && horizontalDist > 30) {
          if (player.position.x < position.x) {
            position.x -= currentSpeed * dt;
            if (_direction == 1) {
              _direction = -1;
              flipHorizontallyAroundCenter();
            }
          } else {
            position.x += currentSpeed * dt;
            if (_direction == -1) {
              _direction = 1;
              flipHorizontallyAroundCenter();
            }
          }
        }

        // Jump Logic (Physics based)
        if (player.position.y < position.y - 120 &&
            position.y >= _startPosition.y && horizontalDist < 200) {
          verticalVelocity = jumpForce;
          _enterState(EnemyState.jumping);
        }
      }

      // Attack Logic
      if (dist < 80 && _state != EnemyState.attacking) {
        _enterState(EnemyState.attacking);
      } else if (_state == EnemyState.attacking && _stateTimer <= 0) {
        _enterState(EnemyState.walking);
      }

      // Deal damage mid-attack
      if (_state == EnemyState.attacking &&
          _stateTimer <= 0.4 &&
          !_attackDamageDealt &&
          dist < 100) {
        _attackDamageDealt = true;
        if (!player.esInvulnerable) {
          player.morir();
        }
      }
    }
  }

  void _enterState(EnemyState newState) {
    _state = newState;
    switch (newState) {
      case EnemyState.walking:
        animation = _walkAnim;
        break;
      case EnemyState.jumping:
        animation = _jumpAnim;
        break;
      case EnemyState.attacking:
        if (hp <= 5) {
          animation = _attackFinalAnim;
        } else if (hp <= 10) {
          animation = _attackPhase2Anim;
        } else {
          animation = _attackPhase1Anim;
        }
        _stateTimer = 0.8;
        _attackDamageDealt = false;
        break;
      default:
        break;
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Jugador) {
      if (other.superpoderActivo || other.aplastamientoActivo) {
        if (_invulnerabilityTimer <= 0) {
          int damage = other.aplastamientoActivo ? 2 : 1;
          hp -= damage;
          game.bossHealth = hp;
          game.emitHud();
          _invulnerabilityTimer = 1.5;

          if (hp <= 0) {
            final bossPosition = position.clone();
            removeFromParent();
            game.score += 2500;
            game.emitHud();

            // Setup cinematic callback
            game.onCinematicFinishedAction = () {
              // Drop Red Fragment
              game.world.add(
                CoreFragment(
                  position: bossPosition,
                  color: const Color(0xFFFF0000), // Red
                ),
              );
            };

            // Trigger Cinematic
            game.cinematicPathNotifier.value =
                'assets/images/Videos/cinematica_megapistonbot_derrotado.mp4';
            game.isCinematicPlaying = true;
            game.emitHud();
            game.pauseEngine();
            game.overlays.add('cinematic');
          }
        }
      } else if (!other.esInvulnerable) {
        // Contacto directo con el jefe: muerte instantánea
        other.morir();
      }
    }
  }
}

/// Boss 3: Golem Guardian (Level 9)
class GolemGuardian extends SpriteAnimationComponent
    with CollisionCallbacks, HasGameReference<SquishyDashGame> {
  GolemGuardian({
    required Vector2 position,
    this.patrolDistance = 100,
    this.speed = 60,
  }) : super(position: position, size: Vector2(80, 80));

  final double patrolDistance;
  final double speed;

  Vector2 _startPosition = Vector2.zero();
  int _direction = 1;
  EnemyState _state = EnemyState.walking;

  late SpriteAnimation _walkAnim;
  late SpriteAnimation _jumpAnim;
  late SpriteAnimation _attackPhase1Anim;
  late SpriteAnimation _attackPhase2Anim;
  late SpriteAnimation _attackFinalAnim;

  double _stateTimer = 0;
  int hp = 20;
  double _invulnerabilityTimer = 0;
  bool _attackDamageDealt = false;

  // Physics
  double verticalVelocity = 0;
  static const double gravity = 980.0;
  static const double jumpForce = -550.0; // Similar to player (-400)

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    anchor = Anchor.center;
    _startPosition = position.clone();
    
    // Size and Hitbox consistent with Level 4 Boss
    size = Vector2(90, 90);
    add(RectangleHitbox(size: size * 0.6, position: size * 0.2));

    try {
      // Load Animated PNGs / Sprites
      _walkAnim = SpriteAnimation.spriteList([await game.loadSprite('Boss/GolemGuardian/GolemGuardian_correr_derecha.png')], stepTime: 1);
      _jumpAnim = SpriteAnimation.spriteList([await game.loadSprite('Boss/GolemGuardian/GolemGuardian_Saltando.png')], stepTime: 1);
      _attackPhase1Anim = SpriteAnimation.spriteList([await game.loadSprite('Boss/GolemGuardian/GolemGuardian_atacando_fase1.png')], stepTime: 1);
      _attackPhase2Anim = SpriteAnimation.spriteList([await game.loadSprite('Boss/GolemGuardian/GolemGuardian_atacando_fase2.png')], stepTime: 1);
      _attackFinalAnim = SpriteAnimation.spriteList([await game.loadSprite('Boss/GolemGuardian/GolemGuardian_atacando_fase_final.png')], stepTime: 1);
    } catch (e) {
      print('Error loading GolemGuardian Sprites: $e');
      final sprite = await game.loadSprite('Componentes/sierra.png');
      _walkAnim = SpriteAnimation.spriteList([sprite], stepTime: 1);
      _jumpAnim = _walkAnim;
      _attackPhase1Anim = _walkAnim;
      _attackPhase2Anim = _walkAnim;
      _attackFinalAnim = _walkAnim;
    }
    animation = _walkAnim;

    game.bossHealth = hp;
    game.maxBossHealth = 20;
    game.emitHud();
  }

  @override
  void update(double dt) {
    if ((game as SquishyDashGame).isLevelCompleting) return;
    super.update(dt);

    if (_invulnerabilityTimer > 0) {
      _invulnerabilityTimer -= dt;
      opacity = (_invulnerabilityTimer * 10).toInt() % 2 == 0 ? 1.0 : 0.5;
    } else {
      opacity = 1.0;
    }

    _stateTimer -= dt;
    final player = game.world.children.whereType<Jugador>().firstOrNull;

    // Apply Gravity
    verticalVelocity += gravity * dt;
    position.y += verticalVelocity * dt;

    // Ground Check
    if (position.y >= _startPosition.y) {
      position.y = _startPosition.y;
      verticalVelocity = 0;
      if (_state == EnemyState.jumping) {
        _enterState(EnemyState.walking);
      }
    }

    // Follow AI
    if (player != null && player.current != EstadoJugador.muriendo) {
      final dist = position.distanceTo(player.position);
      final horizontalDist = (player.position.x - position.x).abs();

      // Difficulty Scaling
      double currentSpeed = speed;
      if (hp <= 5)
        currentSpeed *= 1.5;
      else if (hp <= 10)
        currentSpeed *= 1.25;

      // Only follow if player is within 450 pixels
      if (horizontalDist < 450) {
        // Horizontal Movement with deadzone
        if (_state != EnemyState.attacking && horizontalDist > 30) {
          if (player.position.x < position.x) {
            position.x -= currentSpeed * dt;
            if (_direction == 1) {
              _direction = -1;
              flipHorizontallyAroundCenter();
            }
          } else {
            position.x += currentSpeed * dt;
            if (_direction == -1) {
              _direction = 1;
              flipHorizontallyAroundCenter();
            }
          }
        }

        // Jump Logic (Physics based)
        if (player.position.y < position.y - 120 &&
            position.y >= _startPosition.y && horizontalDist < 200) {
          verticalVelocity = jumpForce;
          _enterState(EnemyState.jumping);
        }
      }

      // Attack Logic
      if (dist < 80 && _state != EnemyState.attacking) {
        _enterState(EnemyState.attacking);
      } else if (_state == EnemyState.attacking && _stateTimer <= 0) {
        _enterState(EnemyState.walking);
      }

      // Deal damage mid-attack
      if (_state == EnemyState.attacking &&
          _stateTimer <= 0.4 &&
          !_attackDamageDealt &&
          dist < 100) {
        _attackDamageDealt = true;
        if (!player.esInvulnerable) {
          player.morir();
        }
      }
    }
  }

  void _enterState(EnemyState newState) {
    _state = newState;
    switch (newState) {
      case EnemyState.walking:
        animation = _walkAnim;
        break;
      case EnemyState.jumping:
        animation = _jumpAnim;
        break;
      case EnemyState.attacking:
        if (hp <= 5) {
          animation = _attackFinalAnim;
        } else if (hp <= 10) {
          animation = _attackPhase2Anim;
        } else {
          animation = _attackPhase1Anim;
        }
        _stateTimer = 0.8;
        _attackDamageDealt = false;
        break;
      default:
        break;
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Jugador) {
      if (other.superpoderActivo || other.aplastamientoActivo) {
        if (_invulnerabilityTimer <= 0) {
          int damage = other.aplastamientoActivo ? 2 : 1;
          hp -= damage;
          game.bossHealth = hp;
          game.emitHud();
          _invulnerabilityTimer = 1.5;

          if (hp <= 0) {
            final bossPosition = position.clone();
            removeFromParent();
            game.score += 3000;
            game.emitHud();

            // Setup cinematic callback
            game.onCinematicFinishedAction = () {
              // Drop Gold Fragment
              game.world.add(
                CoreFragment(
                  position: bossPosition,
                  color: const Color(0xFFFFD700), // Gold
                ),
              );
            };

            // Trigger Cinematic
            game.cinematicPathNotifier.value =
                'assets/images/Videos/cinematica_golemguardian_derrotado.mp4';
            game.isCinematicPlaying = true;
            game.emitHud();
            game.pauseEngine();
            game.overlays.add('cinematic');
          }
        }
      } else if (!other.esInvulnerable) {
        // Contacto directo con el jefe: muerte instantánea
        other.morir();
      }
    }
  }
}

/// Boss 4: Dr. Angulus (Level 10)
class DrAngulus extends SpriteAnimationComponent
    with CollisionCallbacks, HasGameReference<SquishyDashGame> {
  DrAngulus({required Vector2 position})
    : super(position: position, size: Vector2(100, 100));

  Vector2 _startPosition = Vector2.zero();
  int _direction = 1;
  EnemyState _state = EnemyState.walking;

  late SpriteAnimation _walkRightAnim;
  late SpriteAnimation _walkLeftAnim;
  late SpriteAnimation _jumpAnim;
  late SpriteAnimation _attackPhase1Anim;
  late SpriteAnimation _attackPhase2Anim;
  late SpriteAnimation _attackFinalAnim;

  double _stateTimer = 0;
  int hp = 13;
  double _invulnerabilityTimer = 0;
  bool _attackDamageDealt = false;

  // Physics
  double verticalVelocity = 0;
  static const double gravity = 980.0;
  static const double jumpForce = -550.0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    anchor = Anchor.center;
    _startPosition = position.clone();
    
    // Size and Hitbox consistent with Level 4 Boss
    size = Vector2(90, 90);
    add(RectangleHitbox(size: size * 0.6, position: size * 0.2));

    try {
      _walkRightAnim = await GifHelper.loadGif(
        'Boss/DoctorTriangulus/DoctorTriangulus_correr_derecha.gif',
      );
      _walkLeftAnim = await GifHelper.loadGif(
        'Boss/DoctorTriangulus/DoctorTriangulus_correr_izquierda.gif',
      );
      _jumpAnim = await GifHelper.loadGif(
        'Boss/DoctorTriangulus/DoctorTriangulus_Saltando.gif',
      );
      _attackPhase1Anim = await GifHelper.loadGif(
        'Boss/DoctorTriangulus/DoctorTriangulus_atacando_fase1.gif',
      );
      _attackPhase2Anim = await GifHelper.loadGif(
        'Boss/DoctorTriangulus/DoctorTriangulus_atacando_fase2.gif',
      );
      _attackFinalAnim = await GifHelper.loadGif(
        'Boss/DoctorTriangulus/DoctorTriangulus_atacando_fase_final.gif',
      );
    } catch (e) {
      print('Error loading DrAngulus GIFs: $e');
      final sprite = await game.loadSprite('Componentes/sierra.png');
      _walkRightAnim = SpriteAnimation.spriteList([sprite], stepTime: 1);
      _walkLeftAnim = _walkRightAnim;
      _jumpAnim = _walkRightAnim;
      _attackPhase1Anim = _walkRightAnim;
      _attackPhase2Anim = _walkRightAnim;
      _attackFinalAnim = _walkRightAnim;
    }
    animation = _walkRightAnim;

    game.bossHealth = hp;
    game.maxBossHealth = 13;
    game.emitHud();
  }

  @override
  void update(double dt) {
    if ((game as SquishyDashGame).isLevelCompleting) return;
    super.update(dt);

    if (_invulnerabilityTimer > 0) {
      _invulnerabilityTimer -= dt;
      opacity = (_invulnerabilityTimer * 10).toInt() % 2 == 0 ? 1.0 : 0.5;
    } else {
      opacity = 1.0;
    }

    _stateTimer -= dt;
    final player = game.world.children.whereType<Jugador>().firstOrNull;

    // Apply Gravity
    verticalVelocity += gravity * dt;
    position.y += verticalVelocity * dt;

    // Ground Check
    if (position.y >= _startPosition.y) {
      position.y = _startPosition.y;
      verticalVelocity = 0;
      if (_state == EnemyState.jumping) {
        _enterState(EnemyState.walking);
      }
    }

    // Follow AI
    if (player != null && player.current != EstadoJugador.muriendo) {
      final dist = position.distanceTo(player.position);
      final horizontalDist = (player.position.x - position.x).abs();

      // Difficulty Scaling (faster as HP decreases)
      double currentSpeed = 100.0;
      if (hp <= 4)
        currentSpeed *= 1.5;
      else if (hp <= 8)
        currentSpeed *= 1.25;

      // Only follow if player is within 450 pixels
      if (horizontalDist < 450) {
        // Horizontal Movement with deadzone
        if (_state != EnemyState.attacking && horizontalDist > 30) {
          if (player.position.x < position.x) {
            position.x -= currentSpeed * dt;
            if (_direction == 1) {
              _direction = -1;
              _updateAnimation();
            }
          } else {
            position.x += currentSpeed * dt;
            if (_direction == -1) {
              _direction = 1;
              _updateAnimation();
            }
          }
        }

        // Jump Logic (Physics based)
        if (player.position.y < position.y - 120 &&
            position.y >= _startPosition.y && horizontalDist < 200) {
          verticalVelocity = jumpForce;
          _enterState(EnemyState.jumping);
        }
      }

      // Attack Logic
      if (dist < 80 && _state != EnemyState.attacking) {
        _enterState(EnemyState.attacking);
      } else if (_state == EnemyState.attacking && _stateTimer <= 0) {
        _enterState(EnemyState.walking);
      }

      // Deal damage mid-attack
      if (_state == EnemyState.attacking &&
          _stateTimer <= 0.4 &&
          !_attackDamageDealt &&
          dist < 100) {
        _attackDamageDealt = true;
        if (!player.esInvulnerable) {
          player.morir();
        }
      }
    }
  }

  void _updateAnimation() {
    if (_state == EnemyState.attacking) return;

    if (_state == EnemyState.jumping) {
      animation = _jumpAnim;
      return;
    }

    if (_direction == 1) {
      animation = _walkRightAnim;
    } else {
      animation = _walkLeftAnim;
    }
  }

  void _enterState(EnemyState newState) {
    _state = newState;
    switch (newState) {
      case EnemyState.walking:
        _updateAnimation();
        break;
      case EnemyState.jumping:
        _updateAnimation();
        break;
      case EnemyState.attacking:
        if (hp <= 4) {
          animation = _attackFinalAnim;
        } else if (hp <= 8) {
          animation = _attackPhase2Anim;
        } else {
          animation = _attackPhase1Anim;
        }
        _stateTimer = 0.8;
        _attackDamageDealt = false;
        break;
      default:
        break;
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Jugador) {
      if (other.superpoderActivo || other.aplastamientoActivo) {
        if (_invulnerabilityTimer <= 0) {
          int damage = other.aplastamientoActivo ? 2 : 1;
          hp -= damage;
          game.bossHealth = hp;
          game.emitHud();
          _invulnerabilityTimer = 1.5;

          if (hp <= 0) {
            removeFromParent();
            game.score += 5000; // Big bonus
            game.emitHud();

            // Store action to run after cinematic
            game.onCinematicFinishedAction = () {
              // Trigger victory (final boss defeated)
              game.nivelCompletado();
            };

            // Trigger Cinematic
            game.cinematicPathNotifier.value =
                'assets/images/Videos/cinematica_doctor_triangulus_derrotado.mp4';
            game.isCinematicPlaying = true;
            game.emitHud();
            game.pauseEngine();
            game.overlays.add('cinematic');
          }
        }
      } else if (!other.esInvulnerable) {
        // Contacto directo con el jefe: muerte instantánea
        other.morir();
      }
    }
  }
}
