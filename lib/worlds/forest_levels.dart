import 'package:flame/components.dart';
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
      add(
        Platform(
          position: Vector2(0, 200),
          size: Vector2(1000, 128),
          type: PlatformType.bosque,
        ),
      );

      // Jugador
      final spawnPoint = Vector2(100, 180);
      add(Jugador(spawnPosition: spawnPoint));

      // Obstáculos iniciales
      add(Spike(position: Vector2(300, 184)));
      add(Spike(position: Vector2(450, 184)));

      // Plataformas elevadas
      add(
        Platform(
          position: Vector2(550, 120),
          size: Vector2(150, 80),
          type: PlatformType.bosque,
        ),
      );
      add(
        Saw(
          position: Vector2(625, 100),
          movePattern: MovePattern.horizontal,
          speed: 60,
        ),
      );

      // Más obstáculos
      add(
        Platform(
          position: Vector2(800, 200),
          size: Vector2(300, 400),
          type: PlatformType.bosque,
        ),
      );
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

/// NIVEL 2: Bosque Corrupto — Dificultad baja-media, diseño accesible
class ForestLevel2 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await addParallaxForLevel(this, 2);

    // Spawn en la plataforma base
    final spawnPoint = Vector2(100, 2150);
    add(Jugador(spawnPosition: spawnPoint));

    // ── ZONA INICIAL ───────────────────────────────────────────
    // Suelo largo para que el jugador se oriente
    add(
      Platform(
        position: Vector2(0, 2200),
        size: Vector2(400, 32),
        type: PlatformType.bosque,
      ),
    );

    // Primera sierra: horizontal simple, lenta
    add(
      Saw(
        position: Vector2(320, 2160),
        movePattern: MovePattern.horizontal,
        speed: 50,
      ),
    );

    // Salto a plataforma ancha
    add(
      Platform(
        position: Vector2(480, 2110),
        size: Vector2(280, 32),
        type: PlatformType.bosque,
      ),
    );

    // Plataforma con salto cómodo
    add(
      Platform(
        position: Vector2(820, 2020),
        size: Vector2(280, 32),
        type: PlatformType.bosque,
      ),
    );
    add(Spike(position: Vector2(860, 2004)));

    // Sierra lenta horizontal
    add(
      Saw(
        position: Vector2(1000, 1990),
        movePattern: MovePattern.horizontal,
        speed: 55,
      ),
    );
    add(
      Platform(
        position: Vector2(1160, 1930),
        size: Vector2(300, 32),
        type: PlatformType.bosque,
      ),
    );

    // ── ZONA MEDIA — Checkpoint ────────────────────────────────
    add(
      Platform(
        position: Vector2(1520, 1840),
        size: Vector2(280, 32),
        type: PlatformType.bosque,
      ),
    );
    add(Checkpoint(position: Vector2(1540, 1810)));

    add(
      Platform(
        position: Vector2(1860, 1760),
        size: Vector2(280, 32),
        type: PlatformType.bosque,
      ),
    );
    add(
      Saw(
        position: Vector2(1950, 1730),
        movePattern: MovePattern.horizontal,
        speed: 60,
      ),
    );

    // Nota de Historia (Nivel 2)
    add(StoryNote(position: Vector2(1870, 1690), levelIndex: 2));

    // ── ZONA FINAL ─────────────────────────────────────────────
    add(
      Platform(
        position: Vector2(2200, 1680),
        size: Vector2(260, 32),
        type: PlatformType.bosque,
      ),
    );
    add(Spike(position: Vector2(2240, 1664)));
    add(Spike(position: Vector2(2280, 1664)));

    add(
      Platform(
        position: Vector2(2520, 1600),
        size: Vector2(280, 32),
        type: PlatformType.bosque,
      ),
    );
    add(
      Saw(
        position: Vector2(2600, 1570),
        movePattern: MovePattern.horizontal,
        speed: 55,
      ),
    );

    add(
      Platform(
        position: Vector2(2860, 1520),
        size: Vector2(300, 32),
        type: PlatformType.bosque,
      ),
    );

    // Meta
    add(Goal(position: Vector2(2960, 1480)));

    // Paredes límite
    add(Wall(position: Vector2(-32, 1400), height: 900));
    add(Wall(position: Vector2(3232, 1400), height: 900));
  }
}

/// NIVEL 3: La Selva de los Monos - Dificultad Alta
/// Plataformas pequenas, saltos largos, muchas sierras y pinchos
class ForestLevel3 extends World {
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await addParallaxForLevel(this, 3);

    final spawnPoint = Vector2(100, 2350);
    add(Jugador(spawnPosition: spawnPoint));

    // ZONA INICIAL
    add(Platform(position: Vector2(0, 2400), size: Vector2(220, 32), type: PlatformType.bosque));
    add(Saw(position: Vector2(180, 2360), movePattern: MovePattern.horizontal, speed: 80));

    add(Platform(position: Vector2(320, 2310), size: Vector2(110, 32), type: PlatformType.bosque));
    add(Spike(position: Vector2(380, 2294)));

    add(Platform(position: Vector2(530, 2240), size: Vector2(90, 32), type: PlatformType.bosque));
    add(Saw(position: Vector2(460, 2290), movePattern: MovePattern.vertical, speed: 85));

    add(Platform(position: Vector2(720, 2170), size: Vector2(130, 32), type: PlatformType.bosque));
    add(Spike(position: Vector2(740, 2154)));
    add(Spike(position: Vector2(800, 2154)));
    add(Saw(position: Vector2(870, 2220), movePattern: MovePattern.circular, speed: 70));

    // CHECKPOINT A MITAD
    add(Platform(position: Vector2(1020, 2100), size: Vector2(160, 32), type: PlatformType.bosque));
    add(Checkpoint(position: Vector2(1040, 2070)));
    add(StoryNote(position: Vector2(1040, 2000), levelIndex: 3));

    // ZONA MEDIA
    add(Saw(position: Vector2(1250, 2060), movePattern: MovePattern.horizontal, speed: 95));
    add(Platform(position: Vector2(1380, 2020), size: Vector2(100, 32), type: PlatformType.bosque));
    add(Spike(position: Vector2(1420, 2004)));

    add(Platform(position: Vector2(1580, 1940), size: Vector2(90, 32), type: PlatformType.bosque));
    add(Saw(position: Vector2(1510, 1990), movePattern: MovePattern.vertical, speed: 90));

    add(Platform(position: Vector2(1770, 1870), size: Vector2(110, 32), type: PlatformType.bosque));
    add(Saw(position: Vector2(1820, 1820), movePattern: MovePattern.circular, speed: 75));

    add(Platform(position: Vector2(1980, 1800), size: Vector2(100, 32), type: PlatformType.bosque));
    add(Spike(position: Vector2(2000, 1784)));
    add(Spike(position: Vector2(2040, 1784)));
    add(Saw(position: Vector2(2160, 1850), movePattern: MovePattern.horizontal, speed: 100));

    // ZONA FINAL
    add(Platform(position: Vector2(2280, 1730), size: Vector2(150, 32), type: PlatformType.bosque));
    add(Spike(position: Vector2(2300, 1714)));
    add(Spike(position: Vector2(2340, 1714)));
    add(Spike(position: Vector2(2380, 1714)));
    add(Saw(position: Vector2(2500, 1780), movePattern: MovePattern.vertical, speed: 90));

    add(Platform(position: Vector2(2610, 1660), size: Vector2(120, 32), type: PlatformType.bosque));
    add(Saw(position: Vector2(2680, 1610), movePattern: MovePattern.circular, speed: 80));

    add(Platform(position: Vector2(2750, 1630), size: Vector2(200, 32), type: PlatformType.bosque));
    add(Goal(position: Vector2(2820, 1600)));

    // Limites
    add(Wall(position: Vector2(-32, 1500), height: 1000));
    add(Wall(position: Vector2(3050, 1500), height: 1000));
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
    add(
      Platform(
        position: Vector2(0, floorY),
        size: Vector2(arenaWidth, 32),
        type: PlatformType.bosque,
      ),
    );

    // Paredes
    add(Wall(position: Vector2(-32, floorY - 600), height: 600));
    add(Wall(position: Vector2(arenaWidth, floorY - 600), height: 600));

    // Jugador (Izquierda) — spawn justo encima del suelo (floorY - halfSize)
    add(Jugador(spawnPosition: Vector2(100, floorY - 20)));

    // BOSS: Guardian del Bosque (Derecha)
    add(ForestGuardian(position: Vector2(arenaWidth - 200, floorY - 40)));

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
