import 'package:flutter/material.dart';

class PowerUp {
  final String id;
  final String name;
  final String description;
  final double price;
  final String icon; // Emoji from database
  final int? duration; // seconds, null = permanent
  final bool isAvailable;

  PowerUp({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
    this.duration,
    this.isAvailable = true,
  });

  factory PowerUp.fromMap(Map<String, dynamic> map) {
    return PowerUp(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(),
      icon: map['icon'] as String? ?? '⭐',
      duration: map['duration'] as int?,
      isAvailable: true,
    );
  }

  String get priceFormatted => 'MX\$ ${price.toStringAsFixed(2)}';

  String get durationText {
    if (duration == null) return 'Permanente';
    final minutes = duration! ~/ 60;
    return '$minutes min';
  }

  IconData get iconData {
    // Return a default icon based on the emoji/name
    if (icon.contains('⬆') || name.contains('Salto')) {
      return Icons.arrow_upward;
    } else if (icon.contains('⚡') || name.contains('Velocidad')) {
      return Icons.speed;
    } else if (icon.contains('🛡') || name.contains('Escudo')) {
      return Icons.shield;
    } else if (icon.contains('💨') || name.contains('Dash')) {
      return Icons.bolt;
    } else if (icon.contains('🧲') || name.contains('Magnet')) {
      return Icons.trip_origin;
    } else if (icon.contains('✨') || name.contains('Invenc')) {
      return Icons.auto_awesome;
    } else if (icon.contains('🎁') || name.contains('Pack')) {
      return Icons.card_giftcard;
    } else if (icon.contains('❤️') || name.contains('50 Vidas')) {
      return Icons.favorite;
    } else if (icon.contains('🔓') || name.contains('Niveles')) {
      return Icons.lock_open;
    } else if (icon.contains('📜') || name.contains('Historia')) {
      return Icons.menu_book;
    } else if (icon.contains('🛡️') || name.contains('Inmune')) {
      return Icons.security;
    }
    return Icons.shopping_bag;
  }

  Color get color {
    // Return color based on emoji/name
    if (icon.contains('⬆') || name.contains('Salto')) {
      return const Color(0xFF4CAF50); // Green
    } else if (icon.contains('⚡') || name.contains('Velocidad')) {
      return const Color(0xFF00BCD4); // Cyan
    } else if (icon.contains('🛡') || name.contains('Escudo')) {
      return const Color(0xFF2196F3); // Blue
    } else if (icon.contains('💨') || name.contains('Dash')) {
      return const Color(0xFF9C27B0); // Purple
    } else if (icon.contains('🧲') || name.contains('Magnet')) {
      return const Color(0xFFFF9800); // Orange
    } else if (icon.contains('✨') || name.contains('Invenc')) {
      return const Color(0xFFFFD700); // Gold
    } else if (icon.contains('🎁') || name.contains('Pack')) {
      return const Color(0xFFF44336); // Red
    } else if (icon.contains('❤️') || name.contains('50 Vidas')) {
      return const Color(0xFFE91E63); // Pink
    } else if (icon.contains('🔓') || name.contains('Niveles')) {
      return const Color(0xFF3F51B5); // Indigo
    } else if (icon.contains('📜') || name.contains('Historia')) {
      return const Color(0xFF795548); // Brown
    } else if (icon.contains('🛡️') || name.contains('Inmune')) {
      return const Color(0xFF607D8B); // Blue Grey
    }
    return const Color(0xFF757575); // Grey
  }
}
