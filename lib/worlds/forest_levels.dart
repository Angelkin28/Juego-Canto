import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../components/jugador.dart';
import '../components/platform.dart';
import '../components/obstacles.dart';
import '../components/collectibles.dart';
import '../components/enemies.dart';
import '../utils/parallax_helper.dart';
import '../squishy_dash_game.dart';

/// NIVEL 1: El Escape - Mapa extenso que introduce la historia
class ForestLevel1 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 1
    await addParallaxForLevel(this, 1);

    try {
      // Suelo base (Visualmente son bloques, físicamente es una sola pieza para evitar atascos)
      add(Platform(position: Vector2(0, 200), size: Vector2(1000, 128), type: PlatformType.bosque));
      
      // Jugador
      final spawnPoint = Vector2(100, 180);
      add(Jugador(spawnPosition: spawnPoint));

      // Obstáculos iniciales
      add(Spike(position: Vector2(300, 184)));
      add(Spike(position: Vector2(450, 184)));
      
      // Plataformas elevadas
      add(Platform(position: Vector2(550, 120), size: Vector2(150, 80), type: PlatformType.bosque));
      add(
        Saw(
          position: Vector2(625, 100),
          movePattern: MovePattern.horizontal,
          speed: 60,
        ),
      );

      // Más obstáculos
      add(Platform(position: Vector2(800, 200), size: Vector2(300, 400), type: PlatformType.bosque));
      add(Spike(position: Vector2(850, 184)));
      add(Spike(position: Vector2(950, 184)));

      // Sierra que sigue
      add(
        Saw(
          position: Vector2(200, 50),
          movePattern: MovePattern.follow,
          speed: 40,
        ),
      );

      // Meta
      add(Goal(position: Vector2(1050, 150)));

      // Nota de Historia (Nivel 1)
      add(StoryNote(position: Vector2(800, 150), levelIndex: 1));

      // Paredes límite
      add(Wall(position: Vector2(-32, -200), height: 600));
      add(Wall(position: Vector2(1150, -200), height: 600));
    } catch (e) {
      print('Error loading level 1: $e');
    }
  }
}

/// NIVEL 2: Bosque Corrupto - Mapa muy extenso
class ForestLevel2 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 2
    await addParallaxForLevel(this, 2);

    print('LOADING FOREST LEVEL 2');
    final spawnPoint = Vector2(100, 2200);
    print('Spawn Point Level 2: $spawnPoint');
    add(Jugador(spawnPosition: spawnPoint));

    add(Platform(position: Vector2(0, 2250), size: Vector2(250, 32), type: PlatformType.bosque));
    add(Platform(position: Vector2(350, 2150), size: Vector2(180, 32), type: PlatformType.bosque));
    add(
      Saw(
        position: Vector2(270, 2200),
        movePattern: MovePattern.horizontal,
        speed: 60,
      ),
    );

    add(Platform(position: Vector2(650, 2050), size: Vector2(150, 32), type: PlatformType.bosque));
    add(
      Saw(
        position: Vector2(550, 2100),
        movePattern: MovePattern.circular,
        speed: 55,
      ),
    );
    add(Spike(position: Vector2(690, 2034)));

    add(Platform(position: Vector2(900, 1950), size: Vector2(180, 32), type: PlatformType.bosque));
    add(Wall(position: Vector2(1150, 1850), height: 150));
    add(Platform(position: Vector2(1250, 1850), size: Vector2(200, 32), type: PlatformType.bosque));

    add(
      Saw(
        position: Vector2(1350, 1800),
        movePattern: MovePattern.vertical,
        speed: 65,
      ),
    );
    add(Platform(position: Vector2(1550, 1750), size: Vector2(150, 32), type: PlatformType.bosque));
    add(Platform(position: Vector2(1800, 1650), size: Vector2(180, 32), type: PlatformType.bosque));

    add(
      Saw(
        position: Vector2(1720, 1700),
        movePattern: MovePattern.horizontal,
        speed: 70,
      ),
    );
    // Sierra que sigue al jugador en nivel 2
    add(
      Saw(
        position: Vector2(1850, 1700),
        movePattern: MovePattern.follow,
        speed: 80,
      ),
    );
    add(Platform(position: Vector2(2100, 1550), size: Vector2(150, 32), type: PlatformType.bosque));
    add(Spike(position: Vector2(2130, 1534)));
    add(Spike(position: Vector2(2180, 1534)));

    add(Platform(position: Vector2(2350, 1450), size: Vector2(200, 32), type: PlatformType.bosque));
    add(Checkpoint(position: Vector2(2360, 1420)));
    
    // Nota de Historia (Nivel 2)
    add(StoryNote(position: Vector2(2360, 1350), levelIndex: 2));

    add(
      Saw(
        position: Vector2(2450, 1400),
        movePattern: MovePattern.circular,
        speed: 60,
      ),
    );
    add(Platform(position: Vector2(2650, 1350), size: Vector2(180, 32), type: PlatformType.bosque));

    add(Platform(position: Vector2(2950, 1250), size: Vector2(150, 32), type: PlatformType.bosque));
    add(Platform(position: Vector2(3200, 1150), size: Vector2(180, 32), type: PlatformType.bosque));
    add(
      Saw(
        position: Vector2(3120, 1200),
        movePattern: MovePattern.vertical,
        speed: 70,
      ),
    );

    add(Wall(position: Vector2(3450, 1050), height: 150));
    add(Platform(position: Vector2(3550, 1050), size: Vector2(200, 32), type: PlatformType.bosque));
    add(Platform(position: Vector2(3850, 1150), size: Vector2(150, 32), type: PlatformType.bosque));

    add(
      Saw(
        position: Vector2(3770, 1100),
        movePattern: MovePattern.horizontal,
        speed: 75,
      ),
    );
    add(Platform(position: Vector2(4100, 1050), size: Vector2(180, 32), type: PlatformType.bosque));
    add(Platform(position: Vector2(4400, 950), size: Vector2(150, 32), type: PlatformType.bosque));

    add(Platform(position: Vector2(4200, 850), size: Vector2(200, 32), type: PlatformType.bosque));
    add(
      Saw(
        position: Vector2(4300, 800),
        movePattern: MovePattern.circular,
        speed: 65,
      ),
    );
    add(Platform(position: Vector2(3900, 750), size: Vector2(180, 32), type: PlatformType.bosque));

    add(Platform(position: Vector2(3600, 650), size: Vector2(150, 32), type: PlatformType.bosque));
    add(Platform(position: Vector2(3300, 550), size: Vector2(180, 32), type: PlatformType.bosque));
    add(Spike(position: Vector2(3350, 534)));
    add(Platform(position: Vector2(3000, 450), size: Vector2(200, 32), type: PlatformType.bosque));

    add(Wall(position: Vector2(2800, 350), height: 150));
    add(Platform(position: Vector2(2500, 350), size: Vector2(200, 32), type: PlatformType.bosque));
    add(Platform(position: Vector2(2200, 250), size: Vector2(180, 32), type: PlatformType.bosque));
    add(Platform(position: Vector2(1900, 150), size: Vector2(200, 32), type: PlatformType.bosque));

    add(Goal(position: Vector2(2000, 100)));

    add(Wall(position: Vector2(-32, 0), height: 2300));
    add(Wall(position: Vector2(4600, 0), height: 2300));
  }
}

/// NIVEL 3: La Selva de los Monos - Dificultad Media/Alta
/// Más enemigos y plataformas más pequeñas
class ForestLevel3 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await addParallaxForLevel(this, 3);

    final spawnPoint = Vector2(100, 180);
    add(Jugador(spawnPosition: spawnPoint));

    // Suelo seguro
    add(Platform(position: Vector2(0, 200), size: Vector2(300, 400), type: PlatformType.bosque));

    // -- SECCIÓN 1: Patrulla Rápida --
    add(Platform(position: Vector2(400, 200), size: Vector2(250, 32), type: PlatformType.bosque));

    // -- SECCIÓN 2: Saltos de Fe --
    add(Platform(position: Vector2(750, 250), size: Vector2(150, 32), type: PlatformType.bosque));
    add(Spike(position: Vector2(825, 234))); // Pincho al borde

    add(Platform(position: Vector2(1000, 200), size: Vector2(150, 32), type: PlatformType.bosque));

    // -- SECCIÓN 3: Plataformas Elevadas --
    add(Platform(position: Vector2(1250, 100), size: Vector2(200, 32), type: PlatformType.bosque));
    
    // Nota de Historia (Nivel 3)
    add(StoryNote(position: Vector2(1250, 50), levelIndex: 3));

    add(Platform(position: Vector2(1550, 150), size: Vector2(150, 32), type: PlatformType.bosque));
    
    // -- SECCIÓN 4: Zona de Peligro --
    add(Platform(position: Vector2(1800, 200), size: Vector2(400, 32), type: PlatformType.bosque));
    add(Spike(position: Vector2(2000, 184)));

    // Meta
    add(Goal(position: Vector2(2300, 150)));

    // Límites
    add(Wall(position: Vector2(-32, -200), height: 600));
    add(Wall(position: Vector2(2400, -200), height: 600));
  }
}

/// NIVEL 4 (BOSS): Árbol Mecánico - Arena extensa con fragmento verde
class ForestBossLevel extends World with HasGameReference<SquishyDashGame> {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 4 (boss)
    await addParallaxForLevel(this, 4);
    
    // Enable Boss Health Bar
    game.showBossHealth = true;
    game.bossHealth = 5;

    // Arena plana simple
    final floorY = 2000.0;
    final arenaWidth = 1200.0;
    
    // Suelo
    add(Platform(position: Vector2(0, floorY), size: Vector2(arenaWidth, 32), type: PlatformType.bosque));
    
    // Paredes
    add(Wall(position: Vector2(-32, floorY - 600), height: 600));
    add(Wall(position: Vector2(arenaWidth, floorY - 600), height: 600));

    // Jugador (Izquierda)
    add(Jugador(spawnPosition: Vector2(100, floorY - 50)));
    
    // BOSS: Guardian del Bosque (Derecha)
    add(ForestGuardian(position: Vector2(arenaWidth - 200, floorY - 50)));

    // Nota de Historia (Nivel 4)
    add(StoryNote(position: Vector2(600, floorY - 200), levelIndex: 4));

    // Fragmento (Centro-Derecha, detrás del boss o protegido)
    // Fragmento se añade al derrotar al boss
    // add(
    //   CoreFragment(
    //     position: Vector2(arenaWidth - 100, floorY - 100),
    //     color: const Color(0xFF00FF00),
    //   ),
    // );
  }
}
