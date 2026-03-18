import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'package:audioplayers/audioplayers.dart';

/// Servicio sencillo para manejar música de fondo (BGM) y SFX.
class AudioService {
  static bool isMuted = false;
  static AudioPlayer? _oncePlayer;

  static void setMute(bool mute) {
    isMuted = mute;
    if (mute) {
      FlameAudio.bgm.audioPlayer.setVolume(0);
    } else {
      FlameAudio.bgm.audioPlayer.setVolume(0.8);
    }
  }

  /// Inicializa subsistemas de audio (bgm/sfx)
  static Future<void> init() async {
    // Initialize BGM subsystem and pre-load known music assets so playback
    // won't fail at the first play call.
    await FlameAudio.bgm.initialize();
    try {
      // Preload by checking they exist via rootBundle and warming the cache
      // FlameAudio expects paths relative to assets/audio/
      final files = [
        'music/Niveles.mp3',
        'music/Menuprincipal.mp3',
        'music/Historia.mp3',
        'music/Victoria.mp3',
        'music/Gameover.mp3',
        'music/Nivel.mp3',
        'music/Nivel_pelea_boss.mp3',
      ];
      for (final f in files) {
        try {
          // Verify existence using full path
          await rootBundle.load('assets/audio/$f');
          // Cache using relative path (FlameAudio adds assets/audio/)
          await FlameAudio.audioCache.load(f);
        } catch (e) {
          // ignore per-file errors
          // ignore: avoid_print
          print('[AudioService] preload missing asset: $f -> $e');
        }
      }
    } catch (e) {
      // Preload errors should not prevent the game from running; log for
      // debugging on devices.
      // ignore: avoid_print
      print('[AudioService] Preload error: $e');
    }
  }

  /// Reproduce una pista BGM en loop (archivo en `assets/audio/music/`).
  static Future<void> playBgm(String fileName, {double volume = 0.8}) async {
    FlameAudio.bgm.stop();
    _oncePlayer?.stop();

    // Ensure we have a clean filename without path prefixes if possible,
    // or handle if it already has "music/"
    String relativePath;
    if (fileName.contains('/')) {
      relativePath = fileName;
    } else {
      relativePath = 'music/$fileName';
    }

    final fullPath = 'assets/audio/$relativePath';

    try {
      // Verify asset exists
      await rootBundle.load(fullPath);
      // Play using the relative path
      FlameAudio.bgm.play(relativePath, volume: isMuted ? 0.0 : volume);
      // ignore: avoid_print
      print('[AudioService] Playing BGM: $relativePath');
    } catch (e) {
      // ignore: avoid_print
      print('[AudioService] Failed to play BGM "$fileName". Error: $e');
    }
  }

  /// Reproduce una pista de música una sola vez (sin loop).
  static Future<void> playMusicOnce(
    String fileName, {
    double volume = 0.8,
  }) async {
    FlameAudio.bgm.stop(); // Detener BGM actual
    _oncePlayer?.stop();

    String relativePath;
    if (fileName.contains('/')) {
      relativePath = fileName;
    } else {
      relativePath = 'music/$fileName';
    }

    try {
      await rootBundle.load('assets/audio/$relativePath');
      _oncePlayer = await FlameAudio.play(relativePath, volume: volume);
    } catch (e) {
      print('[AudioService] Failed to play music once: $e');
    }
  }

  /// Detiene la BGM actual.
  static void stopBgm() {
    FlameAudio.bgm.stop();
    _oncePlayer?.stop();
  }

  /// Reproduce un SFX (no loop).
  static Future<void> playSfx(String fileName, {double volume = 1.0}) async {
    // SFX are in assets/audio/sfx/
    // FlameAudio expects sfx/$fileName
    final relativePath = 'sfx/$fileName';
    final fullPath = 'assets/audio/$relativePath';

    try {
      await rootBundle.load(fullPath);
      await FlameAudio.play(relativePath, volume: volume);
    } catch (e) {
      // ignore: avoid_print
      print('[AudioService] SFX play failed: $relativePath -> $e');
    }
  }

  /// Mapea rutas a pistas BGM y las reproduce.
  static Future<void> playBgmForRoute(String? routeName, {int? level}) async {
    if (routeName == null || routeName.isEmpty) return;
    try {
      switch (routeName) {
        case '/':
        case '/menu':
          await playBgm('Menuprincipal.mp3');
          break;
        case '/niveles':
        case '/jugar':
          if (level != null &&
              (level == 4 || level == 7 || level == 9 || level == 10)) {
            await playBgm('Nivel_pelea_boss.mp3'); // Changed to loop boss music just in case, or use playBgm to avoid overlay
          } else {
            await playBgm('Niveles.mp3');
          }
          break;
        case '/historia':
          await playBgm('Historia.mp3');
          break;
        case '/tienda':
        case '/records':
        case '/login':
        case '/registro':
          await playBgm('Menuprincipal.mp3');
          break;
        default:
          // Ignore unknown/dialog routes, do nothing so background music keeps playing smoothly
          break;
      }
    } catch (e) {
      // Silence errors
    }
  }

  static Future<void> playVictory() async {
    await playMusicOnce('Victoria.mp3');
  }

  static Future<void> playGameOver() async {
    await playMusicOnce('Gameover.mp3');
  }

  static void stopMusic() {
    FlameAudio.bgm.stop();
    _oncePlayer?.stop();
  }
}

/// Observador de rutas que reproduce BGM según la ruta activa.
class AudioRouteObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    // Fire-and-forget (don't await) to avoid blocking navigation.
    AudioService.playBgmForRoute(route.settings.name);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    AudioService.playBgmForRoute(previousRoute?.settings.name);
  }
}

final audioRouteObserver = AudioRouteObserver();
