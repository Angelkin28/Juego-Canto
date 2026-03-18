import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../squishy_dash_game.dart';
import 'screen_level_select.dart';
import '../services/audio_service.dart';

Color _worldColor(int level) {
  if (level <= 3) return const Color(0xFF4CAF50);
  if (level <= 6) return const Color(0xFFFF5722);
  if (level <= 9) return const Color(0xFFFFD700);
  return const Color(0xFFE53935);
}

String _worldName(int level) {
  if (level <= 3) return 'Bosque Mistico';
  if (level <= 6) return 'Fabrica Infernal';
  if (level <= 9) return 'Ruinas Antiguas';
  return 'Templo del Caos';
}

class OverlayVictory extends StatefulWidget {
  final SquishyDashGame game;
  const OverlayVictory({super.key, required this.game});

  @override
  State<OverlayVictory> createState() => _OverlayVictoryState();
}

class _OverlayVictoryState extends State<OverlayVictory>
    with TickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final AnimationController _starsCtrl;
  late final Animation<double> _enterAnim;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _starsAnim;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _starsCtrl = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _enterAnim = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(
      begin: 0.6,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.elasticOut));
    _starsAnim = CurvedAnimation(parent: _starsCtrl, curve: Curves.easeOutBack);
    _enterCtrl.forward().then((_) => _starsCtrl.forward());
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _starsCtrl.dispose();
    super.dispose();
  }

  String _formatTime(double time) {
    final m = (time ~/ 60).toString().padLeft(2, '0');
    final s = (time % 60).toStringAsFixed(1).padLeft(4, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final level = widget.game.currentLevel;
    final hud = widget.game.hudNotifier.value;
    final worldColor = _worldColor(level);
    final worldName = _worldName(level);
    final isLastLevel = level >= 10;

    return FadeTransition(
      opacity: _enterAnim,
      child: Container(
        color: Colors.black.withValues(alpha: 0.75),
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              width: math.min(MediaQuery.of(context).size.width * 0.88, 560.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1A0F2E), Color(0xFF2D1B4E)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: worldColor, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: worldColor.withValues(alpha: 0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Header ──────────────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            worldColor.withValues(alpha: 0.3),
                            worldColor.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            isLastLevel ? '🏆 JUEGO COMPLETO!' : '⭐ VICTORIA!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: worldColor,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              shadows: [
                                Shadow(
                                  color: worldColor.withValues(alpha: 0.8),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$worldName — Nivel $level',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 13,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
              
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                      child: Column(
                        children: [
                          // ── Stars ──────────────────────────────────────
                          ScaleTransition(
                            scale: _starsAnim,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                3,
                                (i) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Icon(
                                    Icons.star_rounded,
                                    color: worldColor,
                                    size: 44,
                                    shadows: [
                                      Shadow(
                                        color: worldColor.withValues(alpha: 0.8),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
              
                          // ── Stats ──────────────────────────────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _StatCard(
                                icon: Icons.star_rounded,
                                label: 'PUNTOS',
                                value: '${hud.score}',
                                color: const Color(0xFFFFD700),
                              ),
                              _StatCard(
                                icon: Icons.timer_rounded,
                                label: 'TIEMPO',
                                value: _formatTime(hud.time),
                                color: const Color(0xFF00BCD4),
                              ),
                              _StatCard(
                                icon: Icons.favorite_rounded,
                                label: 'VIDAS',
                                value: '${hud.lives}',
                                color: const Color(0xFFE91E63),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
              
                          // ── Primary button ────────────────────────────
                          if (!isLastLevel)
                            _VictoryButton(
                              label: 'Continuar - Nivel ${level + 1}',
                              icon: Icons.arrow_forward_rounded,
                              color: worldColor,
                              onTap: () async {
                                widget.game.overlays.remove('victory');
                                await AudioService.playBgm('Niveles.mp3');
                                await widget.game.loadLevel(level + 1);
                              },
                            )
                          else
                            _VictoryButton(
                              label: '🏆 Creditos Finales!',
                              icon: Icons.emoji_events_rounded,
                              color: const Color(0xFFFFD700),
                              onTap: () {
                                widget.game.overlays.remove('victory');
                                widget.game.resumeEngine();
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) => const ScreenLevelSelect(),
                                  ),
                                  (route) => false,
                                );
                              },
                            ),
              
                          const SizedBox(height: 10),
              
                          // ── Secondary buttons ─────────────────────────
                          Row(
                            children: [
                              Expanded(
                                child: _VictoryButton(
                                  label: 'Reintentar',
                                  icon: Icons.refresh_rounded,
                                  color: const Color(0xFFFF9800),
                                  filled: false,
                                  onTap: () async {
                                    widget.game.overlays.remove('victory');
                                    await widget.game.loadLevel(level);
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _VictoryButton(
                                  label: 'Menu',
                                  icon: Icons.home_rounded,
                                  color: Colors.white54,
                                  filled: false,
                                  onTap: () {
                                    widget.game.overlays.remove('victory');
                                    widget.game.resumeEngine();
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (_) => const ScreenLevelSelect(),
                                      ),
                                      (route) => false,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Stat card widget ────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 10,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Animated button widget ──────────────────────────────────────────────────
class _VictoryButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool filled;
  final VoidCallback onTap;
  const _VictoryButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.filled = true,
  });

  @override
  State<_VictoryButton> createState() => _VictoryButtonState();
}

class _VictoryButtonState extends State<_VictoryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 120),
      vsync: this,
      lowerBound: 0.93,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            gradient: widget.filled
                ? LinearGradient(
                    colors: [widget.color, widget.color.withValues(alpha: 0.7)],
                  )
                : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.filled ? Colors.transparent : widget.color,
              width: 1.5,
            ),
            boxShadow: widget.filled
                ? [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.35),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                color: widget.filled ? Colors.white : widget.color,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.filled ? Colors.white : widget.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
