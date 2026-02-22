import 'dart:ui';

/// Límites explícitos de cada nivel (rectángulo jugable total)
class LevelBounds {
  static Rect getRect(int level) {
    switch (level) {
      case 1: // ForestLevel1 extendido
        return const Rect.fromLTWH(-32, -400, 2752, 1000); // Expanded vertical bounds
      case 2: // ForestLevel2
        return const Rect.fromLTWH(-32, 0, 4664, 2300); // (-32 .. 4600+32)
      case 3: // ForestLevel3
        return const Rect.fromLTWH(-32, 0, 5564, 2700); // (-32 .. 5500+32)
      case 4: // ForestBossLevel
        // Arena is at Y=2000, width 1200. Restrict bounds to this area.
        return const Rect.fromLTWH(-32, 1400, 1264, 700);
      // Mundo 2 (Factory)
      case 5: // FactoryLevel1
        return const Rect.fromLTWH(-32, 0, 5200, 2600);
      case 6: // FactoryLevel2
        return const Rect.fromLTWH(-32, 0, 6000, 3000);
      case 7: // FactoryBossLevel
        // Arena width 1200, Floor 2000
        return const Rect.fromLTWH(-32, 1400, 1300, 700);
      // Mundo 3
      case 8: // RuinsLevel1
        // Spawn 3000, Walls 3100, Width ~5800
        return const Rect.fromLTWH(-32, 0, 3400, 3200);
      case 9: // RuinsBossLevel
        // Arena width 1200, Floor 2000
        return const Rect.fromLTWH(-32, 1400, 1300, 700);
      case 10: // FinalBossLevel
        // Arena width 1200, Floor 2000 (Same as other bosses for consistency)
        return const Rect.fromLTWH(-32, 1400, 1300, 700);
      default:
        return const Rect.fromLTWH(-32, 0, 3664, 1900);
    }
  }
}
