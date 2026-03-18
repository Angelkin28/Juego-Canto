import 'package:flame/components.dart';
import '../components/jugador.dart';
import '../components/platform.dart';
import '../components/obstacles.dart';
import '../components/collectibles.dart';
import '../components/enemies.dart';
import '../utils/parallax_helper.dart';
import '../squishy_dash_game.dart';


/// NIVEL 5: Entrada a la Fabrica - Dificultad Baja (accesible)
/// Plataformas anchas, saltos cortos, sierras lentas, checkpoint temprano
class FactoryLevel1 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 5
    await addParallaxForLevel(this, 5);

    final spawnPoint = Vector2(100, 2400);
    add(Jugador(spawnPosition: spawnPoint));

    // ZONA 1: Inicio suave
    add(Platform(position: Vector2(0, 2450), size: Vector2(350, 32), type: PlatformType.fabrica));

    // Salto facil a plataforma grande
    add(Platform(position: Vector2(430, 2370), size: Vector2(280, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(500, 2330), movePattern: MovePattern.horizontal, speed: 50));

    // Plataforma comoda con un solo pincho
    add(Platform(position: Vector2(800, 2290), size: Vector2(260, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(870, 2274)));

    // Escalon sin obstaculo
    add(Platform(position: Vector2(1150, 2210), size: Vector2(300, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(1350, 2170), movePattern: MovePattern.vertical, speed: 55));

    // CHECKPOINT temprano (a 1/3 del nivel)
    add(Platform(position: Vector2(1540, 2130), size: Vector2(280, 32), type: PlatformType.fabrica));
    add(Checkpoint(position: Vector2(1560, 2100)));
    add(StoryNote(position: Vector2(1560, 2030), levelIndex: 5));

    // ZONA 2: Dificultad suave
    add(Platform(position: Vector2(1920, 2050), size: Vector2(260, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(2010, 2010), movePattern: MovePattern.horizontal, speed: 60));

    add(Platform(position: Vector2(2270, 1970), size: Vector2(280, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(2310, 1954)));

    add(Platform(position: Vector2(2640, 1890), size: Vector2(300, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(2780, 1850), movePattern: MovePattern.circular, speed: 55));

    // ZONA 3: Escalones simples sin obstaculos en algunos
    add(Platform(position: Vector2(3040, 1810), size: Vector2(260, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3390, 1730), size: Vector2(280, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(3440, 1714)));
    add(Saw(position: Vector2(3600, 1690), movePattern: MovePattern.vertical, speed: 60));

    add(Platform(position: Vector2(3760, 1650), size: Vector2(260, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(4120, 1570), size: Vector2(300, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(4250, 1530), movePattern: MovePattern.horizontal, speed: 65));

    // ZONA FINAL: Escalones directos a la meta
    add(Platform(position: Vector2(4520, 1490), size: Vector2(260, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(4380, 1410), size: Vector2(280, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(4120, 1330), size: Vector2(260, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3860, 1250), size: Vector2(280, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3600, 1170), size: Vector2(260, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3340, 1100), size: Vector2(300, 32), type: PlatformType.fabrica));

    add(Goal(position: Vector2(3430, 1050)));

    add(Wall(position: Vector2(-32, 0), height: 2500));
    add(Wall(position: Vector2(5100, 0), height: 2500));
  }
}

/// NIVEL 6: Corazon Industrial - Dificultad Media
/// Plataformas de tamaño medio, sierras moderadas, mas pinchos que nivel 5
class FactoryLevel2 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Parallax reutilizable nivel 6
    await addParallaxForLevel(this, 6);

    final spawnPoint = Vector2(100, 2600);
    add(Jugador(spawnPosition: spawnPoint));

    // ZONA 1: Inicio moderado
    add(Platform(position: Vector2(0, 2650), size: Vector2(280, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(250, 2610), movePattern: MovePattern.horizontal, speed: 70));

    add(Platform(position: Vector2(380, 2570), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(420, 2554)));
    add(Spike(position: Vector2(480, 2554)));

    add(Platform(position: Vector2(660, 2490), size: Vector2(160, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(590, 2540), movePattern: MovePattern.vertical, speed: 75));

    add(Platform(position: Vector2(920, 2410), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(960, 2394)));
    add(Saw(position: Vector2(1070, 2370), movePattern: MovePattern.circular, speed: 70));

    // CHECKPOINT a mitad del nivel
    add(Platform(position: Vector2(1220, 2330), size: Vector2(220, 32), type: PlatformType.fabrica));
    add(Checkpoint(position: Vector2(1240, 2300)));
    add(StoryNote(position: Vector2(1240, 2230), levelIndex: 6));

    // ZONA 2: Dificultad media-alta
    add(Saw(position: Vector2(1510, 2290), movePattern: MovePattern.horizontal, speed: 80));
    add(Platform(position: Vector2(1650, 2250), size: Vector2(170, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(1690, 2234)));

    add(Platform(position: Vector2(1920, 2170), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(1850, 2220), movePattern: MovePattern.vertical, speed: 82));
    add(Spike(position: Vector2(2020, 2154)));

    add(Platform(position: Vector2(2200, 2090), size: Vector2(160, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(2280, 2040), movePattern: MovePattern.circular, speed: 75));

    add(Platform(position: Vector2(2460, 2010), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(2490, 1994)));
    add(Spike(position: Vector2(2550, 1994)));
    add(Saw(position: Vector2(2680, 1970), movePattern: MovePattern.horizontal, speed: 85));

    // ZONA 3: Tramo final con mas obstaculos
    add(Platform(position: Vector2(2850, 1930), size: Vector2(170, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(2930, 1880), movePattern: MovePattern.vertical, speed: 80));

    add(Platform(position: Vector2(3110, 1850), size: Vector2(160, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(3140, 1834)));

    add(Platform(position: Vector2(3370, 1770), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(3450, 1720), movePattern: MovePattern.circular, speed: 78));
    add(Spike(position: Vector2(3500, 1754)));

    add(Platform(position: Vector2(3670, 1690), size: Vector2(170, 32), type: PlatformType.fabrica));
    add(Saw(position: Vector2(3780, 1650), movePattern: MovePattern.horizontal, speed: 85));

    // Escalada final hacia la meta
    add(Platform(position: Vector2(3960, 1610), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3750, 1530), size: Vector2(160, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3540, 1450), size: Vector2(180, 32), type: PlatformType.fabrica));
    add(Spike(position: Vector2(3560, 1434)));
    add(Platform(position: Vector2(3330, 1370), size: Vector2(200, 32), type: PlatformType.fabrica));
    add(Platform(position: Vector2(3120, 1290), size: Vector2(180, 32), type: PlatformType.fabrica));

    add(Goal(position: Vector2(3200, 1240)));

    add(Wall(position: Vector2(-32, 0), height: 2700));
    add(Wall(position: Vector2(4300, 0), height: 2700));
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
