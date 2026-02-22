import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../squishy_dash_game.dart';
import 'jugador.dart';

/// Fragmento del Núcleo - Coleccionable especial
class CoreFragment extends SpriteAnimationComponent with CollisionCallbacks, HasGameReference<SquishyDashGame> {
  CoreFragment({
    required Vector2 position,
    required this.color,
    this.isMainGoal = true,
  }) : super(position: position, size: Vector2(48, 48));

  final Color color;
  final bool isMainGoal;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    anchor = Anchor.center;
    add(RectangleHitbox());

    final sprite = await _createFragmentSprite();
    animation = SpriteAnimation.spriteList([sprite], stepTime: 0.1);
  }

  Future<Sprite> _createFragmentSprite() async {
    final image = await _createFragmentImage();
    return Sprite(image);
  }

  Future<ui.Image> _createFragmentImage() async {
    final size = 48;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = size / 2.0;

    // Dibujar el fragmento brillante
    final gradient = ui.Gradient.radial(
      Offset(center, center),
      center * 0.8,
      [
        color.withValues(alpha: 1.0),
        color.withValues(alpha: 0.6),
        color.withValues(alpha: 0.3),
      ],
      [0.0, 0.5, 1.0],
    );

    final paint = Paint()..shader = gradient;

    // Forma de cristal (diamante)
    final path = Path();
    path.moveTo(center, center * 0.2); // Top
    path.lineTo(center * 1.6, center); // Right
    path.lineTo(center, center * 1.8); // Bottom
    path.lineTo(center * 0.4, center); // Left
    path.close();

    canvas.drawPath(path, paint);

    // Borde brillante
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, borderPaint);

    final picture = recorder.endRecording();
    return await picture.toImage(size, size);
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Rotación suave del fragmento
    angle += dt * 2;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is Jugador) {
      if (isMainGoal) {
        // Registrar fragmento principal y activar victoria con transición
        other.current = EstadoJugador.victoria;
        other.velocity = Vector2.zero();
        game.registerFragmentCollected(main: true);
      } else {
        other.recogerFragmento();
        removeFromParent();
      }
    }
  }
}

/// Nota de Historia - Desbloquea historia del nivel
class StoryNote extends SpriteComponent with CollisionCallbacks, HasGameReference<SquishyDashGame> {
  StoryNote({required Vector2 position, required this.levelIndex})
    : super(position: position, size: Vector2(32, 32));

  final int levelIndex;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    anchor = Anchor.center;
    add(RectangleHitbox());
    
    try {
      sprite = await game.loadSprite('Componentes/Notas_Historia.png');
    } catch (e) {
      print('Error loading Notas_Historia.png: $e');
      // Fallback to yellow rect
      add(RectangleComponent(size: size, paint: Paint()..color = Colors.amber));
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is Jugador) {
      game.registerStoryNoteCollected(levelIndex);
      removeFromParent();
    }
  }
}

/// Bandage Girl - Personaje rescatable
class BandageGirl extends SpriteAnimationComponent with CollisionCallbacks {
  BandageGirl({required Vector2 position})
    : super(position: position, size: Vector2(32, 32));

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    anchor = Anchor.center;
    add(RectangleHitbox());

    final sprite = await _createBandageGirlSprite();
    animation = SpriteAnimation.spriteList([sprite], stepTime: 0.2);
  }

  Future<Sprite> _createBandageGirlSprite() async {
    final image = await _createBandageGirlImage();
    return Sprite(image);
  }

  Future<ui.Image> _createBandageGirlImage() async {
    final size = 32;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Cuerpo rosa
    final bodyPaint = Paint()..color = const Color(0xFFFF69B4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size * 0.15, size * 0.2, size * 0.7, size * 0.6),
        const Radius.circular(4),
      ),
      bodyPaint,
    );

    // Vendaje blanco en cruz
    final bandagePaint = Paint()..color = Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(size * 0.42, size * 0.25, size * 0.16, size * 0.5),
      bandagePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size * 0.25, size * 0.42, size * 0.5, size * 0.16),
      bandagePaint,
    );

    // Ojos
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(size * 0.35, size * 0.35), size * 0.08, eyePaint);
    canvas.drawCircle(Offset(size * 0.65, size * 0.35), size * 0.08, eyePaint);

    final pupilPaint = Paint()..color = Colors.black;
    canvas.drawCircle(
      Offset(size * 0.35, size * 0.35),
      size * 0.04,
      pupilPaint,
    );
    canvas.drawCircle(
      Offset(size * 0.65, size * 0.35),
      size * 0.04,
      pupilPaint,
    );

    final picture = recorder.endRecording();
    return await picture.toImage(size, size);
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is Jugador) {
      other.rescatarBandageGirl();
      removeFromParent();
    }
  }
}

/// Checkpoint - Guarda el progreso en el nivel
class Checkpoint extends SpriteAnimationComponent with CollisionCallbacks {
  Checkpoint({required Vector2 position})
    : super(position: position, size: Vector2(40, 60));

  bool activated = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    anchor = Anchor.center;
    add(RectangleHitbox());

    final sprite = await _createCheckpointSprite();
    animation = SpriteAnimation.spriteList([sprite], stepTime: 0.15);
  }

  Future<Sprite> _createCheckpointSprite() async {
    final image = await _createCheckpointImage();
    return Sprite(image);
  }

  Future<ui.Image> _createCheckpointImage() async {
    final width = 40.0;
    final height = 60.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Poste
    final postPaint = Paint()..color = const Color(0xFF8B4513);
    canvas.drawRect(
      Rect.fromLTWH(width * 0.4, height * 0.3, width * 0.2, height * 0.7),
      postPaint,
    );

    // Bandera
    final flagPaint = Paint()
      ..color = activated ? Colors.blue : const Color(0xFF90EE90);
    
    final flagPath = Path();
    flagPath.moveTo(width * 0.5, height * 0.3);
    flagPath.lineTo(width * 0.9, height * 0.45);
    flagPath.lineTo(width * 0.5, height * 0.6);
    flagPath.close();
    
    canvas.drawPath(flagPath, flagPaint);

    final picture = recorder.endRecording();
    return await picture.toImage(width.toInt(), height.toInt());
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is Jugador && !activated) {
      activated = true;
      other.activarCheckpoint(position);
      
      // Actualizar sprite para mostrar activado (azul)
      _createCheckpointSprite().then((sprite) {
        animation = SpriteAnimation.spriteList([sprite], stepTime: 0.15);
      });
    }
  }
}
