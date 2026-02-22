import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../squishy_dash_game.dart';

/// Helper centralizado para cargar el fondo estático infinito.
Future<void> addParallaxForLevel(World world, int levelNumber) async {
  final _Assets assets = _Assets.forLevel(levelNumber);
  
  // Cargar solo la imagen principal para el fondo estático
  final sprite = await Sprite.load(assets.main);
  
  // Añadir fondo estático
  world.add(_StaticBackground(
    sprite: sprite,
    size: Vector2(320, 180), // Tamaño base de referencia
  ));
}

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

/// Agrupa rutas de assets para las diferentes capas y variantes.
class _Assets {
  final String? far;
  final String main;
  final String? near;

  _Assets({required this.main, this.far, this.near});

  /// Devuelve conjunto de assets correcto según número de nivel.
  factory _Assets.forLevel(int level) {
    // Mundo bosque (1-4)
    if (level >= 1 && level <= 4) {
      switch (level) {
        case 1: // Bosque de Sierras (día)
          return _Assets(
            far: 'fondoniveles/mundo1_bosque/Bosque_Parallax_Lejano.png',
            main: 'fondoniveles/mundo1_bosque/Bosque_de_Sierras.png',
            near: 'fondoniveles/mundo1_bosque/Bosque_Parallax_Cercano.png',
          );
        case 2: // Bosque Corrupto (usa mismo parallax día)
          return _Assets(
            far: 'fondoniveles/mundo1_bosque/Bosque_Parallax_Lejano.png',
            main: 'fondoniveles/mundo1_bosque/Bosque_Corrupto.png',
            near: 'fondoniveles/mundo1_bosque/Bosque_Parallax_Cercano.png',
          );
        case 3: // Bosque Noche
        case 4: // Boss también noche
          return _Assets(
            far: 'fondoniveles/mundo1_bosque/Bosque_Noche_Parallax_Lejano.png',
            main: 'fondoniveles/mundo1_bosque/Bosque_Noche.png',
            near:
                'fondoniveles/mundo1_bosque/Bosque_Noche_Parallax_Cercano.png',
          );
      }
    }

    // Mundo fábrica (5-7)
    if (level >= 5 && level <= 7) {
      switch (level) {
        case 5: // Entrada ardiente
          return _Assets(
            far: 'fondoniveles/mundo2_fabrica/Fabrica_Parallax_Lejano.png',
            main: 'fondoniveles/mundo2_fabrica/Fabrica_Ardiente.png',
            near: 'fondoniveles/mundo2_fabrica/Fabrica_Parallax_Cercano.png',
          );
        case 6: // Interior (usa lejano genérico, cercano interior)
          return _Assets(
            far: 'fondoniveles/mundo2_fabrica/Fabrica_Parallax_Lejano.png',
            main: 'fondoniveles/mundo2_fabrica/Fabrica_Interior.png',
            near:
                'fondoniveles/mundo2_fabrica/Fabrica_Interior_Parallax_Cercano.png',
          );
        case 7: // Fundición / Boss
          return _Assets(
            far: 'fondoniveles/mundo2_fabrica/Fabrica_Parallax_Lejano.png',
            main: 'fondoniveles/mundo2_fabrica/Fabrica_Fundicion.png',
            near: 'fondoniveles/mundo2_fabrica/Fabrica_Parallax_Cercano.png',
          );
      }
    }

    // Mundo ruinas (8-9)
    if (level >= 8 && level <= 9) {
      switch (level) {
        case 8: // Exterior / Olvidadas
          return _Assets(
            far: 'fondoniveles/mundo3_ruinas/Ruinas_Parallax_Lejano.png',
            main: 'fondoniveles/mundo3_ruinas/Ruinas_Olvidadas.png',
            near: 'fondoniveles/mundo3_ruinas/Ruinas_Parallax_Cercano.png',
          );
        case 9: // Cámara profunda (usa lejano genérico, cercano especial)
          return _Assets(
            far: 'fondoniveles/mundo3_ruinas/Ruinas_Parallax_Lejano.png',
            main: 'fondoniveles/mundo3_ruinas/Ruinas_Camara_Profunda.png',
            near:
                'fondoniveles/mundo3_ruinas/Ruinas_Camara_Profunda_Parallax_Cercano.png',
          );
      }
    }

    // Mundo templo núcleo (10)
    if (level == 10) {
      return _Assets(
        far:
            'fondoniveles/mundo4_templo_nucleo/Templo_Nucleo_Parallax_Lejano.png',
        main: 'fondoniveles/mundo4_templo_nucleo/Templo_Nucleo.png',
        near:
            'fondoniveles/mundo4_templo_nucleo/Templo_Nucleo_Parallax_Cercano.png',
      );
    }

    // Fallback genérico (bosque día)
    return _Assets(
      far: 'fondoniveles/mundo1_bosque/Bosque_Parallax_Lejano.png',
      main: 'fondoniveles/mundo1_bosque/Bosque_de_Sierras.png',
      near: 'fondoniveles/mundo1_bosque/Bosque_Parallax_Cercano.png',
    );
  }
}
