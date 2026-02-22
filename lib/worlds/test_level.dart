import 'package:flame/components.dart';
import '../components/jugador.dart';
import '../components/platform.dart';
import '../components/obstacles.dart';

/// Climbing level - player scales upward through platforms
class TestLevel extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Spawn point at the bottom
    final spawnPoint = Vector2(100, 1400);

    // Agregar jugador
    final jugador = Jugador(spawnPosition: spawnPoint);
    add(jugador);

    // Create a vertical climbing level (going upward)
    // Bottom section - Starting area
    add(Platform(position: Vector2(0, 1450), size: Vector2(600, 32))); // Ground
    add(Platform(position: Vector2(150, 1350), size: Vector2(200, 32)));
    add(Spike(position: Vector2(400, 1434)));
    add(Spike(position: Vector2(450, 1434)));

    // Section 2 - First climb
    add(Platform(position: Vector2(400, 1250), size: Vector2(150, 32)));
    add(
      Saw(
        position: Vector2(320, 1280),
        movePattern: MovePattern.horizontal,
        speed: 50,
      ),
    );
    add(Platform(position: Vector2(100, 1150), size: Vector2(180, 32)));
    add(Spike(position: Vector2(200, 1134)));

    // Section 3 - Wall climbing area
    add(Wall(position: Vector2(50, 1050), height: 150));
    add(Platform(position: Vector2(250, 1050), size: Vector2(200, 32)));
    add(
      Saw(
        position: Vector2(350, 1000),
        movePattern: MovePattern.vertical,
        speed: 60,
      ),
    );

    // Section 4 - Mid level
    add(Platform(position: Vector2(500, 950), size: Vector2(150, 32)));
    add(Platform(position: Vector2(200, 850), size: Vector2(180, 32)));
    add(Spike(position: Vector2(250, 834)));
    add(Spike(position: Vector2(280, 834)));
    add(Spike(position: Vector2(310, 834)));

    // Section 5 - Narrow platforms
    add(Platform(position: Vector2(450, 750), size: Vector2(100, 32)));
    add(
      Saw(
        position: Vector2(380, 780),
        movePattern: MovePattern.circular,
        speed: 40,
      ),
    );
    add(Platform(position: Vector2(150, 650), size: Vector2(120, 32)));

    // Section 6 - Wall slide challenge
    add(Wall(position: Vector2(550, 550), height: 200));
    add(Platform(position: Vector2(300, 550), size: Vector2(180, 32)));
    add(Spike(position: Vector2(350, 534)));
    add(
      Saw(
        position: Vector2(200, 600),
        movePattern: MovePattern.horizontal,
        speed: 70,
      ),
    );

    // Section 7 - Upper platforms
    add(Platform(position: Vector2(100, 450), size: Vector2(150, 32)));
    add(Platform(position: Vector2(400, 380), size: Vector2(150, 32)));
    add(Spike(position: Vector2(450, 364)));

    // Section 8 - Saw gauntlet
    add(Platform(position: Vector2(200, 280), size: Vector2(200, 32)));
    add(
      Saw(
        position: Vector2(250, 230),
        movePattern: MovePattern.vertical,
        speed: 50,
      ),
    );
    add(
      Saw(
        position: Vector2(350, 200),
        movePattern: MovePattern.vertical,
        speed: 55,
      ),
    );

    // Section 9 - Near top
    add(Platform(position: Vector2(450, 180), size: Vector2(180, 32)));
    add(Wall(position: Vector2(350, 100), height: 150));
    add(Spike(position: Vector2(500, 164)));
    add(Spike(position: Vector2(530, 164)));

    // Section 10 - Final stretch
    add(Platform(position: Vector2(150, 80), size: Vector2(150, 32)));
    add(
      Saw(
        position: Vector2(100, 30),
        movePattern: MovePattern.circular,
        speed: 45,
      ),
    );
    add(Platform(position: Vector2(350, 0), size: Vector2(200, 32)));

    // Add goal at the top
    add(Goal(position: Vector2(450, -50)));

    // Add side walls to prevent falling off
    add(Wall(position: Vector2(-32, 0), height: 1500));
    add(Wall(position: Vector2(640, 0), height: 1500));
  }
}
