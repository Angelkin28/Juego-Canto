import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'jugador.dart';
import '../squishy_dash_game.dart';

/// Deadly obstacle - Saw blade
class Saw extends SpriteAnimationComponent
    with CollisionCallbacks, HasGameReference<SquishyDashGame> {
  Saw({required Vector2 position, this.movePattern, this.speed = 100})
    : super(position: position, size: Vector2.all(32)); // Size 32x32

  final MovePattern? movePattern;
  final double speed;

  Vector2 _startPosition = Vector2.zero();
  double _elapsedTime = 0;
  double _followDisableTimer =
      0; // tiempo tras matar al jugador durante el cual no sigue

  void resetAfterKill() {
    position = _startPosition.clone();
    _followDisableTimer = 1.2; // ventana de reseteo
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    anchor = Anchor.center;
    _startPosition = position.clone();

    // Hitbox slightly smaller
    add(
      CircleHitbox(
        radius: size.x * 0.4,
        position: size * 0.1,
        anchor: Anchor.topLeft,
      ),
    );

    // Load saw sprite based on type
    // All saws use 'sierra.png' and have a decent size
    const String spriteName = 'Componentes/sierra.png';
    // Ensure size is set (though constructor sets it, good to be explicit if logic changed)
    size = Vector2.all(32);

    final sprite = await game.loadSprite(spriteName);
    animation = SpriteAnimation.spriteList([sprite], stepTime: 0.1);
  }

  @override
  void update(double dt) {
    if ((game as SquishyDashGame).isLevelCompleting) return;
    super.update(dt);

    _elapsedTime += dt;
    if (_followDisableTimer > 0) {
      _followDisableTimer -= dt;
    }

    final slowMult = game.isSlowTimeActive ? 0.3 : 1.0;
    if (movePattern != null) {
      switch (movePattern!) {
        case MovePattern.horizontal:
          position.x =
              _startPosition.x +
              speed * 2 * dt * slowMult * (_elapsedTime % 2 < 1 ? 1 : -1);
          break;
        case MovePattern.vertical:
          position.y =
              _startPosition.y +
              speed * 2 * dt * slowMult * (_elapsedTime % 2 < 1 ? 1 : -1);
          break;
        case MovePattern.circular:
          final angle = _elapsedTime * speed * slowMult / 50;
          position.x = _startPosition.x + 50 * math.cos(angle);
          position.y = _startPosition.y + 50 * math.sin(angle);
          break;
        case MovePattern.follow:
          if (_followDisableTimer <= 0) {
            final world = parent;
            final jugador = world?.children.whereType<Jugador>().firstOrNull;
            if (jugador != null) {
              final toPlayer = jugador.position - position;
              if (toPlayer.length2 > 1e-3) {
                final dir = toPlayer.normalized();
                position += dir * speed * slowMult * dt;
              }
            }
          }
          break;
      }
    }

    // Rotate saw
    angle += dt * 3;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is Jugador && !other.esInvulnerable) {
      other.morir(); // Sierra = muerte instantánea (no solo daño)
      if (movePattern == MovePattern.follow) {
        resetAfterKill();
      }
    }
  }
}

/// Spike trap
class Spike extends SpriteComponent
    with CollisionCallbacks, HasGameReference<SquishyDashGame> {
  Spike({required Vector2 position})
    : super(position: position, size: Vector2(32, 32)); // Size 32x32

  // Hit points: allow spikes to take damage from dash
  int hp = 1;

  void takeDamage(int dmg) {
    hp -= dmg;
    if (hp <= 0) {
      removeFromParent();
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Hitbox
    add(RectangleHitbox(size: Vector2(32, 16), position: Vector2(0, 16)));

    sprite = await game.loadSprite('Componentes/pinchos.png');
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is Jugador) {
      // If player is dashing, destroy spike instead of killing player
      if ((other).superpoderActivo) {
        takeDamage(1);
      } else if (!other.esInvulnerable) {
        other.morir();
      }
    }
  }
}

/// Goal/Finish line
class Goal extends SpriteAnimationComponent with CollisionCallbacks {
  Goal({required Vector2 position})
    : super(position: position, size: Vector2(48, 48));

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    anchor = Anchor.center;
    add(RectangleHitbox());

    // Create goal animation
    final sprite = await _createGoalSprite();
    animation = SpriteAnimation.spriteList([sprite], stepTime: 0.1);
  }

  Future<Sprite> _createGoalSprite() async {
    final image = await _createGoalImage();
    return Sprite(image);
  }

  Future<ui.Image> _createGoalImage() async {
    final goalSize = 48;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = goalSize / 2.0;

    // Draw glowing portal effect
    final gradient = ui.Gradient.radial(
      Offset(center, center),
      center,
      [
        const Color(0xFF00FFFF),
        const Color(0xFF0080FF),
        const Color(0xFF0040FF),
      ],
      [0.0, 0.5, 1.0],
    );

    final paint = Paint()..shader = gradient;
    canvas.drawCircle(Offset(center, center), center, paint);

    // Draw border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(Offset(center, center), center * 0.9, borderPaint);

    final picture = recorder.endRecording();
    return await picture.toImage(goalSize, goalSize);
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is Jugador) {
      other.victoria();
    }
  }
}

/// Movement patterns for obstacles
enum MovePattern { horizontal, vertical, circular, follow }
