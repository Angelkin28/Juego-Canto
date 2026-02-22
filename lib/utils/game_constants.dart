import 'dart:math' as math;

/// Game constants
class GameConstants {
  // Screen and camera
  static const double gameWidth = 640;
  static const double gameHeight = 360;

  // Tile size for Tiled maps
  static const double tileSize = 32;

  // Physics
  static const double gravity = 980.0;
  static const double maxFallSpeed = 400.0;

  // Player movement
  static const double playerMoveSpeed = 150.0;
  static const double playerJumpForce = -400.0;
  static const double wallSlideSpeed = 50.0;

  // Player size
  static const double playerWidth = 32.0;
  static const double playerHeight = 32.0;
}

/// Helper functions
class GameHelpers {
  /// Convert angle to radians
  static double degToRad(double degrees) {
    return degrees * math.pi / 180;
  }

  /// Convert radians to degrees
  static double radToDeg(double radians) {
    return radians * 180 / math.pi;
  }

  /// Clamp a value between min and max
  static double clamp(double value, double min, double max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  /// Linear interpolation
  static double lerp(double a, double b, double t) {
    return a + (b - a) * t;
  }
}
