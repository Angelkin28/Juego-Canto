import 'dart:async';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/services.dart';

class GifHelper {
  /// Carga un archivo .gif desde assets y lo convierte en una SpriteAnimation.
  static Future<SpriteAnimation> loadGif(String assetPath) async {
    final data = await rootBundle.load('assets/images/$assetPath');
    final bytes = Uint8List.view(data.buffer);
    final codec = await ui.instantiateImageCodec(bytes);
    
    final List<Sprite> sprites = [];
    final List<double> stepTimes = [];

    final int frameCount = codec.frameCount;
    for (int i = 0; i < frameCount; i++) {
      final frameInfo = await codec.getNextFrame();
      final sprite = Sprite(frameInfo.image);
      sprites.add(sprite);
      // La duración viene en milisegundos, convertir a segundos
      stepTimes.add(frameInfo.duration.inMilliseconds / 1000.0);
    }

    return SpriteAnimation.variableSpriteList(sprites, stepTimes: stepTimes);
  }
}
