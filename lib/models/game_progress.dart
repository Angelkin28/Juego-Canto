import 'package:hive/hive.dart';

part 'game_progress.g.dart';

/// Model for storing game progress
@HiveType(typeId: 0)
class GameProgress extends HiveObject {
  @HiveField(0)
  int currentWorld = 1;

  @HiveField(1)
  int currentLevel = 1;

  @HiveField(2)
  Map<String, LevelStats> levelStats = {};

  @HiveField(3)
  List<String> unlockedLevels = ['1-1'];

  @HiveField(4)
  List<String> unlockedCharacters = ['Squishy'];

  @HiveField(5)
  String currentCharacter = 'Squishy';

  @HiveField(6)
  bool soundEnabled = true;

  @HiveField(7)
  bool musicEnabled = true;

  @HiveField(8)
  double soundVolume = 0.7;

  @HiveField(9)
  double musicVolume = 0.5;
}

/// Statistics for a level
@HiveType(typeId: 1)
class LevelStats {
  @HiveField(0)
  double bestTime = 0.0;

  @HiveField(1)
  int bestDeaths = 9999;

  @HiveField(2)
  bool completed = false;

  @HiveField(3)
  int collectiblesFound = 0;

  @HiveField(4)
  int totalCollectibles = 0;

  @HiveField(5)
  int stars = 0; // 0-3 stars based on performance

  LevelStats({
    this.bestTime = 0.0,
    this.bestDeaths = 9999,
    this.completed = false,
    this.collectiblesFound = 0,
    this.totalCollectibles = 0,
    this.stars = 0,
  });
}
