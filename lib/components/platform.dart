import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../squishy_dash_game.dart';
import 'jugador.dart';

enum PlatformType {
  bosque,
  fabrica,
  templo,
  ruinas,
  relleno // For walls or generic
}

/// Ground/Platform component
class Platform extends PositionComponent with HasGameReference<SquishyDashGame>, CollisionCallbacks {
  final bool isFloor;
  final PlatformType type;

  Platform({
    required Vector2 position,
    required Vector2 size,
    this.isFloor = true,
    this.type = PlatformType.relleno, // Default to relleno if not specified
  }) : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());

    // Determine sprite path based on type
    String spritePath = 'Componentes/suelo_relleno.png';
    switch (type) {
      case PlatformType.bosque:
        spritePath = 'Componentes/Bosque_Suelo.png';
        break;
      case PlatformType.fabrica:
        spritePath = 'Componentes/Fabrica_suelo.png';
        break;
      case PlatformType.templo:
        spritePath = 'Componentes/Templo_Suelo.png';
        break;
      case PlatformType.ruinas:
        spritePath = 'Componentes/Ruinas_suelo.png';
        break;
      case PlatformType.relleno:
        spritePath = 'Componentes/suelo_relleno.png';
        break;
    }

    try {
      final texture = await game.loadSprite(spritePath);
      final tileW = 32.0;
      final tileH = 32.0;

      // Dibujar textura en mosaico (Tiling) en X e Y
      for (double y = 0; y < size.y; y += tileH) {
        final h = (y + tileH > size.y) ? size.y - y : tileH;
        for (double x = 0; x < size.x; x += tileW) {
          final w = (x + tileW > size.x) ? size.x - x : tileW;
          
          add(SpriteComponent(
            sprite: texture,
            position: Vector2(x, y),
            size: Vector2(w, h),
          ));
        }
      }
    } catch (e) {
      print('Error cargando textura suelo ($spritePath): $e');
      // Fallback visual (rectángulo gris)
      add(RectangleComponent(
        size: size,
        paint: Paint()..color = const Color(0xFF4B5563),
      ));
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Jugador) {
      if (isFloor) {
        final playerRect = other.toRect();
        final platformRect = toRect();
        final intersect = playerRect.intersect(platformRect);

        if (intersect.width > intersect.height) {
           // Vertical collision
           // Only land if falling and hitting top
           if (other.velocity.y >= 0 && other.position.y < position.y + size.y / 2) {
             other.entrarSuelo();
             other.position.y = position.y - other.size.y / 2;
             other.velocity.y = 0;
           } else if (other.velocity.y < 0 && other.position.y > position.y + size.y / 2) {
             // Hit head on bottom
             other.position.y = position.y + size.y + other.size.y / 2;
             other.velocity.y = 0;
           }
        } else {
           // Horizontal collision (Solid block behavior)
           if (other.position.x < position.x + size.x / 2) {
             // Hit left side
             other.position.x = position.x - other.size.x / 2;
           } else {
             // Hit right side
             other.position.x = position.x + size.x + other.size.x / 2;
           }
           other.velocity.x = 0;
        }
      }
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is Jugador && isFloor) {
      final playerRect = other.toRect();
      final platformRect = toRect();
      final intersect = playerRect.intersect(platformRect);

      if (intersect.width > intersect.height) {
         // Vertical collision
         if (other.velocity.y >= 0 && other.position.y < position.y + size.y / 2) {
           other.position.y = position.y - other.size.y / 2;
           other.velocity.y = 0;
           if (!other.enSuelo) {
             other.entrarSuelo();
           }
         }
      } else {
         // Horizontal collision correction (prevent passing through)
         if (other.position.x < position.x + size.x / 2) {
           other.position.x = position.x - other.size.x / 2;
         } else {
           other.position.x = position.x + size.x + other.size.x / 2;
         }
         other.velocity.x = 0;
      }
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is Jugador && isFloor) {
      other.salirSuelo();
    }
  }
}

/// Wall component for wall sliding
class Wall extends Platform {
  Wall({required Vector2 position, required double height})
      : super(
          position: position, 
          size: Vector2(32, height), // Width 32 for walls to match tile size
          isFloor: false,
          type: PlatformType.relleno // Walls use relleno
        );

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    // Llamamos a super pero como isFloor es false, no hará lógica de suelo
    super.onCollisionStart(intersectionPoints, other);

    if (other is Jugador) {
      // Solid Wall Logic
      final playerRect = other.toRect();
      final wallRect = toRect();
      final intersect = playerRect.intersect(wallRect);
      
      // Prevent passing through
      if (other.position.x < position.x + size.x / 2) {
        other.position.x = position.x - other.size.x / 2;
        other.tocandoParedDerecha = true;
      } else {
        other.position.x = position.x + size.x + other.size.x / 2;
        other.tocandoParedIzquierda = true;
      }
      other.velocity.x = 0;
    }
  }
  
  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is Jugador) {
       // Continuous correction
       if (other.position.x < position.x + size.x / 2) {
        other.position.x = position.x - other.size.x / 2;
      } else {
        other.position.x = position.x + size.x + other.size.x / 2;
      }
      other.velocity.x = 0;
    }
  }


  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);

    if (other is Jugador) {
      other.tocandoParedDerecha = false;
      other.tocandoParedIzquierda = false;
    }
  }
}
