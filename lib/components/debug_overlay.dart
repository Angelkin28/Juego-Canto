import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../squishy_dash_game.dart';

class DebugOverlay extends PositionComponent with HasGameReference<SquishyDashGame> {
  late TextComponent _debugText;
  final _textPaint = TextPaint(
    style: const TextStyle(
      color: Colors.white,
      fontSize: 10,
      fontFamily: 'Monospace',
      shadows: [
        Shadow(blurRadius: 2, color: Colors.black, offset: Offset(1, 1)),
      ],
    ),
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    position = Vector2(10, 10);
    priority = 1000; // Ensure it's on top
    
    _debugText = TextComponent(
      text: 'Debug Info',
      textRenderer: _textPaint,
    );
    add(_debugText);
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    final player = game.jugador;
    final camPos = game.camera.viewfinder.position;
    final worldChildren = game.world.children.length;
    
    final info = StringBuffer();
    info.writeln('FPS: ${(1 / dt).toStringAsFixed(1)}');
    info.writeln('World Children: $worldChildren');
    info.writeln('Camera: ${camPos.x.toStringAsFixed(1)}, ${camPos.y.toStringAsFixed(1)}');

    if (player == null) {
      info.writeln('PLAYER: NULL / NOT FOUND');
      // Try to find any component
      final comps = game.world.children.map((e) => e.runtimeType).join(', ');
      info.writeln('Types: $comps');
    } else {
      info.writeln('Player Pos: ${player.position.x.toStringAsFixed(1)}, ${player.position.y.toStringAsFixed(1)}');
      info.writeln('Player Vel: ${player.velocity.x.toStringAsFixed(1)}, ${player.velocity.y.toStringAsFixed(1)}');
      info.writeln('State: ${player.current.toString().split('.').last}');
      info.writeln('Grounded: ${player.enSuelo}');
      info.writeln('Wall: L:${player.tocandoParedIzquierda} R:${player.tocandoParedDerecha}');
    }
    
    _debugText.text = info.toString();
  }
}
