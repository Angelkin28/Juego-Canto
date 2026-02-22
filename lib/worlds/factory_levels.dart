import 'package:flame/components.dart';
import '../components/jugador.dart';
import '../components/platform.dart';
import '../components/obstacles.dart';
import 'package:flutter/material.dart';
import '../components/collectibles.dart';
import '../components/enemies.dart';
import '../utils/parallax_helper.dart';
import '../squishy_dash_game.dart';

/// NIVEL 5: Entrada a la Fábrica - Mapa extenso con fuego
class FactoryLevel1 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 5
    await addParallaxForLevel(this, 5);

    final spawnPoint = Vector2(100, 2400);
    add(Jugador(spawnPosition: spawnPoint));

    add(Platform(position: Vector2(0, 2450), size: Vector2(250, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(350, 2350), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(270, 2400),
        movePattern: MovePattern.vertical,
        speed: 75,
      ),
    );

    add(Platform(position: Vector2(650, 2250), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(690, 2234)));
    add(
      Saw(
        position: Vector2(550, 2300),
        movePattern: MovePattern.horizontal,
        speed: 80,
      ),
    );

    add(Platform(position: Vector2(950, 2150), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(1250, 2050), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(1170, 2100),
        movePattern: MovePattern.circular,
        speed: 70,
      ),
    );

    add(Wall(position: Vector2(1500, 1950), height: 150));
    add(Platform(position: Vector2(1600, 1950), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(1700, 1900),
        movePattern: MovePattern.vertical,
        speed: 85,
      ),
    );

    add(Platform(position: Vector2(1950, 1850), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(2250, 1750), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(2170, 1800),
        movePattern: MovePattern.horizontal,
        speed: 90,
      ),
    );

    add(Platform(position: Vector2(2550, 1650), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Checkpoint(position: Vector2(2560, 1620)));
    
    // Nota de Historia (Nivel 5)
    add(StoryNote(position: Vector2(2560, 1550), levelIndex: 5));

    add(Spike(position: Vector2(2600, 1634)));
    add(Spike(position: Vector2(2670, 1634)));

    add(Platform(position: Vector2(2900, 1550), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(2990, 1500),
        movePattern: MovePattern.circular,
        speed: 75,
      ),
    );
    add(Platform(position: Vector2(3200, 1450), size: Vector2(150, 32), type: PlatformType.fabrica));

    add(Platform(position: Vector2(3500, 1350), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(3600, 1300),
        movePattern: MovePattern.vertical,
        speed: 80,
      ),
    );
    add(Platform(position: Vector2(3850, 1250), size: Vector2(180, 32), type: PlatformType.fabrica));

    add(Platform(position: Vector2(4150, 1150), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(Wall(position: Vector2(4350, 1050), height: 150));
    add(Platform(position: Vector2(4450, 1050), size: Vector2(200, 32), type: PlatformType.fabrica));

    add(
      Saw(
        position: Vector2(4550, 1000),
        movePattern: MovePattern.horizontal,
        speed: 85,
      ),
    );
    add(Platform(position: Vector2(4800, 950), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(4550, 850), size: Vector2(150, 32), type: PlatformType.fabrica));

    add(Platform(position: Vector2(4250, 750), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(4350, 700),
        movePattern: MovePattern.circular,
        speed: 70,
      ),
    );
    add(Platform(position: Vector2(3950, 650), size: Vector2(180, 32), type: PlatformType.fabrica));

    add(Platform(position: Vector2(3650, 550), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3350, 450), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3050, 350), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(2750, 250), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(2450, 150), size: Vector2(200, 32), type: PlatformType.fabrica));

    add(Goal(position: Vector2(2550, 100)));

    add(Wall(position: Vector2(-32, 0), height: 2500));
    add(Wall(position: Vector2(5100, 0), height: 2500));
  }
}

/// NIVEL 6: Corazón Industrial - Máxima dificultad con fuego y pistones
class FactoryLevel2 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 6
    await addParallaxForLevel(this, 6);

    final spawnPoint = Vector2(100, 2800);
    add(Jugador(spawnPosition: spawnPoint));

    add(Platform(position: Vector2(0, 2850), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(300, 2750), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(220, 2800),
        movePattern: MovePattern.horizontal,
        speed: 90,
      ),
    );
    add(
      Saw(
        position: Vector2(400, 2700),
        movePattern: MovePattern.vertical,
        speed: 85,
      ),
    );

    add(Platform(position: Vector2(550, 2650), size: Vector2(120, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(480, 2700),
        movePattern: MovePattern.circular,
        speed: 75,
      ),
    );
    add(
      Saw(
        position: Vector2(650, 2700),
        movePattern: MovePattern.circular,
        speed: 75,
      ),
    );

    add(Platform(position: Vector2(800, 2550), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(850, 2534)));
    add(Spike(position: Vector2(920, 2534)));

    add(Platform(position: Vector2(1100, 2450), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(1020, 2500),
        movePattern: MovePattern.horizontal,
        speed: 95,
      ),
    );
    add(Platform(position: Vector2(1400, 2350), size: Vector2(180, 32), type: PlatformType.fabrica));

    add(Wall(position: Vector2(1650, 2250), height: 150));
    add(Platform(position: Vector2(1750, 2250), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(1850, 2200),
        movePattern: MovePattern.vertical,
        speed: 90,
      ),
    );

    add(Platform(position: Vector2(2100, 2150), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(2400, 2050), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(2320, 2100),
        movePattern: MovePattern.circular,
        speed: 80,
      ),
    );

    add(Platform(position: Vector2(2700, 1950), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Checkpoint(position: Vector2(2710, 1920)));
    
    // Nota de Historia (Nivel 6)
    add(StoryNote(position: Vector2(2710, 1850), levelIndex: 6));

    add(
      Saw(
        position: Vector2(2800, 1900),
        movePattern: MovePattern.horizontal,
        speed: 90,
      ),
    );
    add(Platform(position: Vector2(3050, 1850), size: Vector2(150, 32), type: PlatformType.fabrica));

    add(Platform(position: Vector2(3350, 1750), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(3400, 1734)));
    add(
      Saw(
        position: Vector2(3540, 1700),
        movePattern: MovePattern.vertical,
        speed: 85,
      ),
    );

    add(Platform(position: Vector2(3700, 1650), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(4000, 1550), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(
      Saw(
        position: Vector2(3920, 1600),
        movePattern: MovePattern.circular,
        speed: 75,
      ),
    );

    add(Wall(position: Vector2(4250, 1450), height: 150));
    add(Platform(position: Vector2(4350, 1450), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(4650, 1350), size: Vector2(150, 32), type: PlatformType.fabrica));

    add(
      Saw(
        position: Vector2(4540, 1400),
        movePattern: MovePattern.horizontal,
        speed: 95,
      ),
    );
    add(Platform(position: Vector2(4950, 1250), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(5250, 1150), size: Vector2(180, 32), type: PlatformType.fabrica));

    add(
      Saw(
        position: Vector2(5170, 1200),
        movePattern: MovePattern.vertical,
        speed: 90,
      ),
    );
    add(Platform(position: Vector2(5550, 1050), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(5300, 950), size: Vector2(180, 32), type: PlatformType.fabrica));

    add(
      Saw(
        position: Vector2(5390, 900),
        movePattern: MovePattern.circular,
        speed: 80,
      ),
    );
    add(Platform(position: Vector2(5000, 850), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(4700, 750), size: Vector2(150, 32), type: PlatformType.fabrica));

    add(Platform(position: Vector2(4400, 650), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(4100, 550), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3800, 450), size: Vector2(150, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3500, 350), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3200, 250), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(2900, 150), size: Vector2(180, 32), type: PlatformType.fabrica));

    add(Goal(position: Vector2(3000, 100)));

    add(Wall(position: Vector2(-32, 0), height: 2900));
    add(Wall(position: Vector2(5800, 0), height: 2900));
  }
}

/// NIVEL 7 (BOSS): Mega-Pistonbot 3000 - Arena extensa con fragmento rojo
class FactoryBossLevel extends World with HasGameReference<SquishyDashGame> {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 7 (boss)
    await addParallaxForLevel(this, 7);
    
    // Enable Boss Health Bar
    game.showBossHealth = true;
    game.bossHealth = 5;

    // Arena plana simple
    final floorY = 2000.0;
    final arenaWidth = 1200.0;
    
    // Suelo
    add(Platform(position: Vector2(0, floorY), size: Vector2(arenaWidth, 32), type: PlatformType.fabrica));
    
    // Paredes
    add(Wall(position: Vector2(-32, floorY - 600), height: 600));
    add(Wall(position: Vector2(arenaWidth, floorY - 600), height: 600));

    // Jugador (Izquierda)
    add(Jugador(spawnPosition: Vector2(100, floorY - 50)));
    
    // BOSS: Mega-Pistonbot (Derecha)
    add(MegaPistonBot(position: Vector2(arenaWidth - 200, floorY - 50)));

    // Nota de Historia (Nivel 7)
    add(StoryNote(position: Vector2(600, floorY - 200), levelIndex: 7));

    // Fragmento (Centro-Derecha)
    // Fragmento se añade tras derrotar al boss

  }
}
