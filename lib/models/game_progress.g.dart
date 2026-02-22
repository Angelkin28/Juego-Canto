// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_progress.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GameProgressAdapter extends TypeAdapter<GameProgress> {
  @override
  final int typeId = 0;

  @override
  GameProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GameProgress()
      ..currentWorld = fields[0] as int
      ..currentLevel = fields[1] as int
      ..levelStats = (fields[2] as Map).cast<String, LevelStats>()
      ..unlockedLevels = (fields[3] as List).cast<String>()
      ..unlockedCharacters = (fields[4] as List).cast<String>()
      ..currentCharacter = fields[5] as String
      ..soundEnabled = fields[6] as bool
      ..musicEnabled = fields[7] as bool
      ..soundVolume = fields[8] as double
      ..musicVolume = fields[9] as double;
  }

  @override
  void write(BinaryWriter writer, GameProgress obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.currentWorld)
      ..writeByte(1)
      ..write(obj.currentLevel)
      ..writeByte(2)
      ..write(obj.levelStats)
      ..writeByte(3)
      ..write(obj.unlockedLevels)
      ..writeByte(4)
      ..write(obj.unlockedCharacters)
      ..writeByte(5)
      ..write(obj.currentCharacter)
      ..writeByte(6)
      ..write(obj.soundEnabled)
      ..writeByte(7)
      ..write(obj.musicEnabled)
      ..writeByte(8)
      ..write(obj.soundVolume)
      ..writeByte(9)
      ..write(obj.musicVolume);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameProgressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LevelStatsAdapter extends TypeAdapter<LevelStats> {
  @override
  final int typeId = 1;

  @override
  LevelStats read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LevelStats(
      bestTime: fields[0] as double,
      bestDeaths: fields[1] as int,
      completed: fields[2] as bool,
      collectiblesFound: fields[3] as int,
      totalCollectibles: fields[4] as int,
      stars: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, LevelStats obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.bestTime)
      ..writeByte(1)
      ..write(obj.bestDeaths)
      ..writeByte(2)
      ..write(obj.completed)
      ..writeByte(3)
      ..write(obj.collectiblesFound)
      ..writeByte(4)
      ..write(obj.totalCollectibles)
      ..writeByte(5)
      ..write(obj.stars);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LevelStatsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
