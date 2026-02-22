# Guía de Implementación: Enemigos y Fondos "Squishy Dash"

Este documento resume los cambios técnicos realizados para implementar el sistema de enemigos animados con GIFs y el sistema de fondo infinito (Tiled Background).

## 1. Configuración de Assets (GIFs)

Para que los enemigos funcionen, primero aseguramos que los archivos GIF sean detectados por Flutter.

**Archivo modificado:** `pubspec.yaml`

```yaml
flutter:
  assets:
    # ... otros assets ...
    - assets/images/enemigo1/
    - assets/images/enemigo2/
```

## 2. Helper para Cargar GIFs

Flame no carga GIFs animados nativamente como `SpriteAnimation` de forma directa sin configuración extra. Creamos un helper para esto.

**Nuevo Archivo:** `lib/utils/gif_helper.dart`

```dart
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
```

## 3. Lógica de Enemigos (`Enemigo1` y `Enemigo2`)

Implementamos los enemigos con máquinas de estados (Caminar, Atacar, Poder) y carga de GIFs usando el helper.

**Archivo:** `lib/components/enemies.dart`

*Resumen del código:*
- **Enemigo1:** Patrulla, detecta al jugador. Carga `caminar.gif`, `pegar.gif`, `poder.gif`.
- **Enemigo2:** Patrulla, golpea cuerpo a cuerpo. Carga `caminar.gif`, `golpear.gif`.
- **Lógica:** Usan `GifHelper.loadGif(...)` en el método `onLoad`.

## 4. Sistema de Fondo Infinito (Tiled Background)

Para solucionar los problemas de fondos grises y mareos, implementamos un fondo que se "pega" al mundo y se repite infinitamente (mosaico), sin moverse con la cámara (efecto estático natural).

**Archivo:** `lib/utils/parallax_helper.dart`

**Código Clave (`_StaticBackground`):**

```dart
class _StaticBackground extends PositionComponent with HasGameReference<SquishyDashGame> {
  final Sprite sprite;
  late Vector2 tileSize;
  
  _StaticBackground({
    required this.sprite, 
    required Vector2 size,
  }) : super(priority: -1000); // Prioridad muy baja para estar al fondo

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Escalar la imagen a una altura fija (360) para mantener calidad
    final double targetH = 360.0;
    final double scale = targetH / sprite.srcSize.y;
    tileSize = Vector2(sprite.srcSize.x * scale, targetH);
  }

  @override
  void render(Canvas canvas) {
    // Renderizado inteligente: Solo dibuja los tiles visibles por la cámara
    final viewport = game.camera.viewport;
    final camPos = game.camera.viewfinder.position;
    final double zoom = game.camera.viewfinder.zoom;
    final Vector2 camSize = viewport.size / zoom;
    
    // Calcular límites visibles
    final double left = camPos.x - camSize.x / 2;
    final double top = camPos.y - camSize.y / 2;
    final double right = camPos.x + camSize.x / 2;
    final double bottom = camPos.y + camSize.y / 2;
    
    final double w = tileSize.x;
    final double h = tileSize.y;
    
    // Índices de cuadrícula
    final int startCol = (left / w).floor() - 1;
    final int endCol = (right / w).ceil() + 1;
    final int startRow = (top / h).floor() - 1;
    final int endRow = (bottom / h).ceil() + 1;
    
    // Dibujar bucle
    for (int col = startCol; col < endCol; col++) {
      for (int row = startRow; row < endRow; row++) {
        sprite.render(
          canvas,
          position: Vector2(col * w, row * h),
          size: tileSize,
        );
      }
    }
  }
}
```

## 5. Prompts Utilizados (Para referencia)

Si necesitas pedir cambios similares a una IA en el futuro, aquí tienes ejemplos de "Prompts" efectivos:

**Para los Enemigos:**
> "Crea un archivo `enemies.dart` con dos clases: `Enemigo1` y `Enemigo2`. Ambos deben heredar de `SpriteAnimationComponent`. Necesito que carguen sus animaciones desde archivos .gif ('caminar.gif', 'pegar.gif') ubicados en 'assets/images/enemigo1/'. Usa un helper para cargar los GIFs frame a frame. Implementa una máquina de estados simple: patrullar (caminar de un lado a otro) y atacar si el jugador está cerca."

**Para el Fondo:**
> "Modifica el sistema de fondos en `parallax_helper.dart`. No quiero efecto parallax que se mueva con la cámara porque marea. Quiero que el fondo sea una imagen estática fija en el mundo (World Coordinate Space) que se repita infinitamente (tiling) en todas direcciones. Debe cubrir todo el nivel sin dejar espacios grises. Asegúrate de que tenga prioridad de renderizado baja (-1000) para que quede detrás de las plataformas."

---
**Pasos para aplicar en un nuevo proyecto:**
1. Copiar `gif_helper.dart` a `lib/utils/`.
2. Copiar `enemies.dart` a `lib/components/`.
3. Actualizar `parallax_helper.dart` con la clase `_StaticBackground` de renderizado en mosaico.
4. Registrar carpetas de assets en `pubspec.yaml`.
5. Instanciar enemigos en los niveles (`add(Enemigo1(...))`).
