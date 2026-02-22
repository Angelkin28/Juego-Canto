import 'package:flutter/material.dart';
import 'dart:ui' as ui;

/// Helper class to generate simple placeholder sprites
class PlaceholderAssets {
  /// Generate a simple red square for the player
  static Future<ui.Image> generatePlayerSprite(int size) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..color = Colors.red;

    // Draw red square
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
      paint,
    );

    // Draw eyes
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(size * 0.3, size * 0.4), size * 0.15, eyePaint);
    canvas.drawCircle(Offset(size * 0.7, size * 0.4), size * 0.15, eyePaint);

    // Draw pupils
    final pupilPaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(size * 0.3, size * 0.4), size * 0.08, pupilPaint);
    canvas.drawCircle(Offset(size * 0.7, size * 0.4), size * 0.08, pupilPaint);

    // Draw smile
    final smilePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawArc(
      Rect.fromLTWH(size * 0.3, size * 0.5, size * 0.4, size * 0.3),
      0,
      3.14,
      false,
      smilePaint,
    );

    final picture = recorder.endRecording();
    return await picture.toImage(size, size);
  }

  /// Generate a gray platform tile
  static Future<ui.Image> generatePlatformSprite(int width, int height) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Draw platform
    final paint = Paint()..color = const Color(0xFF808080);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      paint,
    );

    // Draw border
    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      borderPaint,
    );

    final picture = recorder.endRecording();
    return await picture.toImage(width, height);
  }

  /// Generate a circular saw
  static Future<ui.Image> generateSawSprite(int size) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = size / 2.0;

    // Draw outer circle
    final paint = Paint()..color = const Color(0xFF606060);
    canvas.drawCircle(Offset(center, center), center, paint);

    // Draw teeth (8 triangular teeth)
    final toothPaint = Paint()..color = const Color(0xFF404040);
    for (int i = 0; i < 8; i++) {
      final angle = (i * 3.14 * 2) / 8;
      final x1 = center + center * 0.8 * cos(angle);
      final y1 = center + center * 0.8 * sin(angle);
      final x2 = center + center * cos(angle);
      final y2 = center + center * sin(angle);

      final path = Path();
      path.moveTo(center, center);
      path.lineTo(x1, y1);
      path.lineTo(x2, y2);
      path.close();
      canvas.drawPath(path, toothPaint);
    }

    // Draw center circle
    final centerPaint = Paint()..color = const Color(0xFF303030);
    canvas.drawCircle(Offset(center, center), center * 0.3, centerPaint);

    final picture = recorder.endRecording();
    return await picture.toImage(size, size);
  }

  /// Generate spikes
  static Future<ui.Image> generateSpikeSprite(int width, int height) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final paint = Paint()..color = const Color(0xFF505050);

    // Draw 3 triangular spikes
    for (int i = 0; i < 3; i++) {
      final x = (width / 3) * i;
      final path = Path();
      path.moveTo(x, height.toDouble());
      path.lineTo(x + width / 6, 0);
      path.lineTo(x + width / 3, height.toDouble());
      path.close();
      canvas.drawPath(path, paint);
    }

    final picture = recorder.endRecording();
    return await picture.toImage(width, height);
  }

  /// Generate goal portal
  static Future<ui.Image> generateGoalSprite(int size) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = size / 2.0;

    // Draw glowing portal effect
    final gradient = ui.Gradient.radial(
      Offset(center, center),
      center,
      [
        const Color(0xFF00FFFF),
        const Color(0xFF0080FF),
        const Color(0xFF0040FF),
      ],
      [0.0, 0.5, 1.0],
    );

    final paint = Paint()..shader = gradient;
    canvas.drawCircle(Offset(center, center), center, paint);

    // Draw border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(Offset(center, center), center * 0.9, borderPaint);

    final picture = recorder.endRecording();
    return await picture.toImage(size, size);
  }
}

// Helper functions for trigonometry
double cos(double angle) => 0.0;
double sin(double angle) => 0.0;
