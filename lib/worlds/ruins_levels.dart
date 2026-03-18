import 'package:flame/components.dart';
import '../components/jugador.dart';
import '../components/platform.dart';
import '../components/obstacles.dart';
import '../components/collectibles.dart';
import '../components/enemies.dart';
import '../utils/parallax_helper.dart';
import '../squishy_dash_game.dart';

/// NIVEL 8: Templo Ancestral - Mapa extremadamente difícil
class RuinsLevel1 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 8
    await addParallaxForLevel(this, 8);

    final spawnPoint = Vector2(100, 3000);
    add(Jugador(spawnPosition: spawnPoint));

    add(Platform(position: Vector2(0, 3050), size: Vector2(200, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(300, 2950), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(220, 3000),
        movePattern: MovePattern.horizontal,
        speed: 90,
      ),
    );
    add(Spike(position: Vector2(340, 2934)));

    add(Platform(position: Vector2(500, 2850), size: Vector2(100, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(430, 2900),
        movePattern: MovePattern.circular,
        speed: 80,
      ),
    );
    add(Platform(position: Vector2(700, 2750), size: Vector2(120, 32), type: PlatformType.ruinas));

    add(Wall(position: Vector2(900, 2650), height: 150));
    add(Platform(position: Vector2(1000, 2650), size: Vector2(150, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(1070, 2600),
        movePattern: MovePattern.vertical,
        speed: 95,
      ),
    );

    add(Platform(position: Vector2(1300, 2550), size: Vector2(100, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(1550, 2450), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(1470, 2500),
        movePattern: MovePattern.horizontal,
        speed: 90,
      ),
    );

    add(Platform(position: Vector2(1800, 2350), size: Vector2(150, 32), type: PlatformType.ruinas));
    add(Spike(position: Vector2(1850, 2334)));
    add(Spike(position: Vector2(1910, 2334)));

    add(Platform(position: Vector2(2100, 2250), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(2020, 2300),
        movePattern: MovePattern.circular,
        speed: 85,
      ),
    );
    add(Platform(position: Vector2(2350, 2150), size: Vector2(150, 32), type: PlatformType.ruinas));
    add(Checkpoint(position: Vector2(2360, 2120)));
    
    // Nota de Historia (Nivel 8)
    add(StoryNote(position: Vector2(2360, 2050), levelIndex: 8));

    add(Wall(position: Vector2(2550, 2050), height: 150));
    add(Platform(position: Vector2(2650, 2050), size: Vector2(180, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(2740, 2000),
        movePattern: MovePattern.vertical,
        speed: 95,
      ),
    );

    add(Platform(position: Vector2(2950, 1950), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(3200, 1850), size: Vector2(150, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(3120, 1900),
        movePattern: MovePattern.horizontal,
        speed: 90,
      ),
    );

    add(Platform(position: Vector2(3500, 1750), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(3750, 1650), size: Vector2(150, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(3670, 1700),
        movePattern: MovePattern.circular,
        speed: 80,
      ),
    );

    add(Platform(position: Vector2(4050, 1550), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(Spike(position: Vector2(4080, 1534)));
    add(Platform(position: Vector2(4300, 1450), size: Vector2(150, 32), type: PlatformType.ruinas));

    add(Wall(position: Vector2(4500, 1350), height: 150));
    add(Platform(position: Vector2(4600, 1350), size: Vector2(180, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(4690, 1300),
        movePattern: MovePattern.vertical,
        speed: 95,
      ),
    );

    add(Platform(position: Vector2(4950, 1250), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(5200, 1150), size: Vector2(150, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(5120, 1200),
        movePattern: MovePattern.horizontal,
        speed: 90,
      ),
    );

    add(Platform(position: Vector2(5500, 1050), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(5300, 950), size: Vector2(150, 32), type: PlatformType.ruinas));
    add(
      Saw(
        position: Vector2(5390, 1000),
        movePattern: MovePattern.circular,
        speed: 85,
      ),
    );

    add(Platform(position: Vector2(5000, 850), size: Vector2(180, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(4700, 750), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(4400, 650), size: Vector2(150, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(4100, 550), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(3800, 450), size: Vector2(180, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(3500, 350), size: Vector2(150, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(3200, 250), size: Vector2(120, 32), type: PlatformType.ruinas));
    add(Platform(position: Vector2(2900, 150), size: Vector2(200, 32), type: PlatformType.ruinas));

    add(StoryNote(position: Vector2(2950, 100), levelIndex: 8));
    add(Goal(position: Vector2(3000, 100)));

    add(Wall(position: Vector2(-32, 0), height: 3100));
    add(Wall(position: Vector2(3200, 0), height: 3100));
  }
}


/// NIVEL 9 (BOSS): Golem Guardián - Arena 1 vs 1
class RuinsBossLevel extends World with HasGameReference<SquishyDashGame> {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 9 (boss)
    await addParallaxForLevel(this, 9);
    
    // Enable Boss Health Bar
    game.showBossHealth = true;
    game.bossHealth = 5;

    // Arena plana simple (misma estructura que otros bosses)
    final floorY = 2000.0;
    final arenaWidth = 1200.0;
    
    // Suelo
    add(Platform(position: Vector2(0, floorY), size: Vector2(arenaWidth, 32), type: PlatformType.ruinas));
    
    // Paredes
    add(Wall(position: Vector2(-32, floorY - 600), height: 600));
    add(Wall(position: Vector2(arenaWidth, floorY - 600), height: 600));

    // Jugador (Izquierda)
    add(Jugador(spawnPosition: Vector2(100, floorY - 50)));
    
    // BOSS: Golem Guardián (Derecha)
    add(GolemGuardian(position: Vector2(arenaWidth - 200, floorY - 50)));

    // Nota de Historia (Nivel 9)
    add(StoryNote(position: Vector2(600, floorY - 200), levelIndex: 9));

    // Fragmento se añade tras derrotar al boss
  }
}

/// NIVEL 10 (FINAL): Enfrentamiento con Dr. Angulus - Arena 1 vs 1
class FinalBossLevel extends World with HasGameReference<SquishyDashGame> {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 10 (final)
    await addParallaxForLevel(this, 10);
    
    // Enable Boss Health Bar
    game.showBossHealth = true;
    game.bossHealth = 13;

    // Arena plana simple (misma estructura que otros bosses)
    final floorY = 2000.0;
    final arenaWidth = 1200.0;
    
    // Suelo
    add(Platform(position: Vector2(0, floorY), size: Vector2(arenaWidth, 32), type: PlatformType.templo));
    
    // Paredes
    add(Wall(position: Vector2(-32, floorY - 600), height: 600));
    add(Wall(position: Vector2(arenaWidth, floorY - 600), height: 600));

    // Jugador (Izquierda)
    add(Jugador(spawnPosition: Vector2(100, floorY - 50)));
    
    // BOSS: Dr. Angulus (Derecha)
    add(DrAngulus(position: Vector2(arenaWidth - 200, floorY - 50)));
    
    // Nota de Historia (Nivel 10) - Flotando en el centro
    add(StoryNote(position: Vector2(600, floorY - 200), levelIndex: 10));
  }
}
