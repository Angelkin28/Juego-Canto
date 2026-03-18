import 'dart:ui';

/// Límites explícitos de cada nivel (rectángulo jugable total)
class LevelBounds {
  static Rect getRect(int level) {
    switch (level) {
      case 1: // ForestLevel1 - bounds ajustados al contenido real
        return const Rect.fromLTWH(-32, -220, 1264, 680);
      case 2: // ForestLevel2
        return const Rect.fromLTWH(-32, 0, 3264, 2300);
      case 3: // ForestLevel3
        return const Rect.fromLTWH(-32, 0, 5564, 2700); // (-32 .. 5500+32)
      case 4: // ForestBossLevel
        // Floor at Y=2000, arena height 600. Camera half-height = 90.
        // Top = 1400 (floor-600), Bottom = 2120 (floor+32+88 margen for death zone)
        return const Rect.fromLTWH(-32, 1400, 1264, 720);
      // Mundo 2 (Factory)
      case 5: // FactoryLevel1
        return const Rect.fromLTWH(-32, 0, 5200, 2600);
      case 6: // FactoryLevel2
        return const Rect.fromLTWH(-32, 0, 6000, 3000);
      case 7: // FactoryBossLevel
        // Floor at Y=2000. Camera half-height = 90.
        return const Rect.fromLTWH(-32, 1400, 1300, 720);
      // Mundo 3
      case 8: // RuinsLevel1
        // Spawn 3000, Walls 3100, Width ~5800
        return const Rect.fromLTWH(-32, 0, 3400, 3200);
      case 9: // RuinsBossLevel
        return const Rect.fromLTWH(-32, 1400, 1300, 720);
      case 10: // FinalBossLevel
        return const Rect.fromLTWH(-32, 1400, 1300, 720);
      default:
        return const Rect.fromLTWH(-32, 0, 3664, 1900);
    }
  }
}
