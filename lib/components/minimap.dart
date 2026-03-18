import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../squishy_dash_game.dart';
import '../worlds/world_bounds.dart';
import 'platform.dart';
import 'obstacles.dart';
import 'collectibles.dart';
import 'enemies.dart';

class MiniMap extends PositionComponent with HasGameReference<SquishyDashGame> {
  MiniMap({this.widthPx = 140, this.heightPx = 90})
    : super(size: Vector2(widthPx.toDouble(), heightPx.toDouble())) {
    priority = 10000; // Always on top
  }

  bool _debugPrinted = false;

  final int widthPx;
  final int heightPx;

  final double _padding = 6.0;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    // Top-left corner with small margin
    position = Vector2(8, 8);
  }

  Rect _currentWorldBounds() => LevelBounds.getRect(game.currentLevel);

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (!_debugPrinted) {
      // Debug print once to confirm minimap added
      // ignore: avoid_print
      print(
        '[MiniMap] render inicial. world children=${game.world.children.length}',
      );
      _debugPrinted = true;
    }

    final bounds = _currentWorldBounds();

    // Background panel
    final panelRect = Rect.fromLTWH(0, 0, size.x, size.y);
    final bg = Paint()
      ..color = const Color(0xDD1E293B); // Slightly lighter for visibility
    canvas.drawRRect(
      RRect.fromRectAndRadius(panelRect, const Radius.circular(6)),
      bg,
    );
    final border = Paint()
      ..color = Colors.tealAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(panelRect, const Radius.circular(6)),
      border,
    );

    // Compute scale to fit bounds into inner area
    final inner = Rect.fromLTWH(
      _padding,
      _padding,
      size.x - 2 * _padding,
      size.y - 2 * _padding,
    );

    final scaleX = inner.width / bounds.width;
    final scaleY = inner.height / bounds.height;
    final scale = scaleX < scaleY ? scaleX : scaleY;

    // Offset to center inside inner rect
    final contentW = bounds.width * scale;
    final contentH = bounds.height * scale;
    final offsetX = inner.left + (inner.width - contentW) / 2;
    final offsetY = inner.top + (inner.height - contentH) / 2;

    Offset worldToMini(Offset p) {
      final x = (p.dx - bounds.left) * scale + offsetX;
      final y = (p.dy - bounds.top) * scale + offsetY;
      return Offset(x, y);
    }

    // Draw level contents
    final platformPaint = Paint()..color = const Color(0xFF6B7280);
    final wallPaint = Paint()..color = const Color(0xFF4B5563);
    final sawPaint = Paint()..color = const Color(0xFFEF4444);
    final spikePaint = Paint()..color = const Color(0xFFF59E0B);
    final goalPaint = Paint()..color = const Color(0xFF22D3EE);
    final goalBorder = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final c in game.world.children) {
      if (c is Platform || c is Wall || c is Spike) {
        final pc = c as PositionComponent;
        final r = Rect.fromLTWH(
          pc.position.x - pc.size.x * pc.anchor.x,
          pc.position.y - pc.size.y * pc.anchor.y,
          pc.size.x,
          pc.size.y,
        );
        final tl = worldToMini(r.topLeft);
        final br = worldToMini(r.bottomRight);
        canvas.drawRect(
          Rect.fromPoints(tl, br),
          c is Platform ? platformPaint : (c is Wall ? wallPaint : spikePaint),
        );
      } else if (c is Saw) {
        final p = worldToMini(Offset(c.position.x, c.position.y));
        canvas.drawCircle(p, 2.5, sawPaint);
      } else if (c is Goal) {
        final p = worldToMini(Offset(c.position.x, c.position.y));
        canvas.drawCircle(p, 3.0, goalPaint);
        canvas.drawCircle(p, 3.0, goalBorder);
      } else if (c is Checkpoint) {
        final p = worldToMini(Offset(c.position.x, c.position.y));
        canvas.drawCircle(p, 3.0, Paint()..color = Colors.pinkAccent);
      } else if (c is StoryNote) {
        final p = worldToMini(Offset(c.position.x, c.position.y));
        canvas.drawCircle(p, 3.0, Paint()..color = Colors.amber);
      } else if (c is BandageGirl) {
        final p = worldToMini(Offset(c.position.x, c.position.y));
        canvas.drawCircle(p, 3.0, Paint()..color = Colors.pinkAccent);
      } else if (c is CoreFragment) {
        final p = worldToMini(Offset(c.position.x, c.position.y));
        canvas.drawCircle(p, 3.5, Paint()..color = Colors.cyanAccent);
      } else if (c is ForestGuardian ||
          c is MegaPistonBot ||
          c is GolemGuardian ||
          c is DrAngulus) {
        final pc = c as PositionComponent;
        final p = worldToMini(Offset(pc.position.x, pc.position.y));
        // Boss Icon (Red Circle with White Border)
        canvas.drawCircle(p, 6.0, Paint()..color = Colors.redAccent);
        canvas.drawCircle(
          p,
          6.0,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
    }

    // Draw player
    final j = game.jugador;
    if (j != null) {
      final p = worldToMini(Offset(j.position.x, j.position.y));
      final playerPaint = Paint()..color = const Color(0xFF10B981);
      canvas.drawCircle(p, 3.0, playerPaint);
    }

    // Draw camera view rectangle
    final cam = game.camera.viewfinder;
    final halfW = 160.0;
    final halfH = 90.0;
    final camRectWorld = Rect.fromCenter(
      center: Offset(cam.position.x, cam.position.y),
      width: halfW * 2,
      height: halfH * 2,
    );
    final camTL = worldToMini(camRectWorld.topLeft);
    final camBR = worldToMini(camRectWorld.bottomRight);
    final camPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(Rect.fromPoints(camTL, camBR), camPaint);

    // Draw world bounds outline
    final boundsTL = worldToMini(bounds.topLeft);
    final boundsBR = worldToMini(bounds.bottomRight);
    final boundsRect = Rect.fromPoints(boundsTL, boundsBR);
    canvas.drawRect(
      boundsRect,
      Paint()
        ..color = Colors.white.withAlpha(64)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }
}
