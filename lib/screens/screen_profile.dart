import 'package:flutter/material.dart';
import '../services/service_supabase.dart';

class ScreenProfile extends StatefulWidget {
  const ScreenProfile({super.key});
  @override
  State<ScreenProfile> createState() => _ScreenProfileState();
}

class _ScreenProfileState extends State<ScreenProfile>
    with SingleTickerProviderStateMixin {
  final _supabase = SupabaseService();
  String _username = 'Usuario';
  String _email = '';
  int _totalScore = 0;
  int _levelsPlayed = 0;
  int _coins = 0;

  late AnimationController _ctrl;
  late Animation<double> _fade;

  final _editCtrl = TextEditingController();
  bool _editingName = false;
  bool _savingName = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _cargar();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _editCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final user = _supabase.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final perfil = await _supabase.getProfile(user.id);
      // Fetch score stats from leaderboard
      final scores = await _supabase.client
          .from('leaderboard')
          .select('score, level_id')
          .eq('user_id', user.id);

      int total = 0;
      for (final row in scores) {
        total += (row['score'] as int? ?? 0);
      }

      if (mounted) {
        setState(() {
          _username =
              perfil?['username'] ?? user.email?.split('@')[0] ?? 'Usuario';
          _email = user.email ?? '';
          _totalScore = total;
          _levelsPlayed = scores.length;
          _coins = perfil?['coins'] ?? 0;
          _isLoading = false;
        });
        _ctrl.forward();
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _guardarNombre() async {
    final newName = _editCtrl.text.trim();
    if (newName.isEmpty || newName == _username) {
      setState(() => _editingName = false);
      return;
    }
    setState(() => _savingName = true);
    try {
      final user = _supabase.currentUser;
      if (user != null) {
        await _supabase.updateProfile(userId: user.id, username: newName);
        if (mounted)
          setState(() {
            _username = newName;
            _editingName = false;
            _savingName = false;
          });
      }
    } catch (_) {
      if (mounted) setState(() => _savingName = false);
    }
  }

  Color _avatarColor() {
    final colors = [
      const Color(0xFF7C4DFF),
      const Color(0xFF4CAF50),
      const Color(0xFF00BCD4),
      const Color(0xFFFF5722),
      const Color(0xFFE91E63),
    ];
    return colors[_username.codeUnitAt(0) % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A0F2E), Color(0xFF2D1B4E), Color(0xFF1A0F2E)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                top: -60,
                right: -60,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFD700).withValues(alpha: 0.04),
                  ),
                ),
              ),
              Positioned(
                bottom: -80,
                left: -40,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF7C4DFF).withValues(alpha: 0.06),
                  ),
                ),
              ),

              Column(
                children: [
                  // ── Header bar ────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_ios_rounded,
                            color: Color(0xFFFFD700),
                            size: 24,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'MI PERFIL',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFD700),
                              letterSpacing: 3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),

                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFFFD700),
                            ),
                          )
                        : FadeTransition(
                            opacity: _fade,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              child: Column(
                                children: [
                                  const SizedBox(height: 10),
                                  // ── Avatar + Name ────────────────────────────
                                  Row(
                                    children: [
                                      // Avatar
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _avatarColor(),
                                          border: Border.all(
                                            color: const Color(0xFFFFD700),
                                            width: 3,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: _avatarColor().withValues(
                                                alpha: 0.4,
                                              ),
                                              blurRadius: 16,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            _username.isNotEmpty
                                                ? _username[0].toUpperCase()
                                                : '?',
                                            style: const TextStyle(
                                              fontSize: 34,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      // Name + edit
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (!_editingName) ...[
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      _username,
                                                      style: const TextStyle(
                                                        fontSize: 24,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.white,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.edit_rounded,
                                                      color: Color(0xFFFFD700),
                                                      size: 20,
                                                    ),
                                                    onPressed: () {
                                                      _editCtrl.text =
                                                          _username;
                                                      setState(
                                                        () =>
                                                            _editingName = true,
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ] else ...[
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: TextField(
                                                      controller: _editCtrl,
                                                      autofocus: true,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 16,
                                                      ),
                                                      decoration: InputDecoration(
                                                        hintText:
                                                            'Nuevo nombre',
                                                        hintStyle: TextStyle(
                                                          color: Colors.white
                                                              .withValues(
                                                                alpha: 0.4,
                                                              ),
                                                        ),
                                                        filled: true,
                                                        fillColor: Colors.white
                                                            .withValues(
                                                              alpha: 0.07,
                                                            ),
                                                        contentPadding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 12,
                                                              vertical: 8,
                                                            ),
                                                        border: OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                          borderSide:
                                                              const BorderSide(
                                                                color: Color(
                                                                  0xFFFFD700,
                                                                ),
                                                              ),
                                                        ),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    8,
                                                                  ),
                                                              borderSide:
                                                                  const BorderSide(
                                                                    color: Color(
                                                                      0xFFFFD700,
                                                                    ),
                                                                    width: 2,
                                                                  ),
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  _savingName
                                                      ? const SizedBox(
                                                          width: 24,
                                                          height: 24,
                                                          child:
                                                              CircularProgressIndicator(
                                                                color: Color(
                                                                  0xFFFFD700,
                                                                ),
                                                                strokeWidth: 2,
                                                              ),
                                                        )
                                                      : IconButton(
                                                          icon: const Icon(
                                                            Icons
                                                                .check_circle_rounded,
                                                            color: Color(
                                                              0xFF4CAF50,
                                                            ),
                                                            size: 28,
                                                          ),
                                                          onPressed:
                                                              _guardarNombre,
                                                        ),
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.cancel_rounded,
                                                      color: Colors.redAccent,
                                                      size: 28,
                                                    ),
                                                    onPressed: () => setState(
                                                      () =>
                                                          _editingName = false,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                            Text(
                                              _email,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.white.withValues(
                                                  alpha: 0.5,
                                                ),
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 24),

                                  // ── Stats Grid ────────────────────────────────
                                  Row(
                                    children: [
                                      _StatCard(
                                        icon: Icons.star_rounded,
                                        color: const Color(0xFFFFD700),
                                        label: 'Puntuacion',
                                        value: _totalScore.toString(),
                                      ),
                                      const SizedBox(width: 12),
                                      _StatCard(
                                        icon: Icons.videogame_asset_rounded,
                                        color: const Color(0xFF4CAF50),
                                        label: 'Niveles',
                                        value: _levelsPlayed.toString(),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      _StatCard(
                                        icon: Icons.monetization_on_rounded,
                                        color: const Color(0xFFFFD700),
                                        label: 'Monedas',
                                        value: _coins.toString(),
                                      ),
                                      const SizedBox(width: 12),
                                      _StatCard(
                                        icon:
                                            Icons.local_fire_department_rounded,
                                        color: const Color(0xFFFF5722),
                                        label: 'Mejor racha',
                                        value: _levelsPlayed >= 3
                                            ? 'Fuego!'
                                            : 'En progreso',
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 24),

                                  // ── Progreso de mundo ──────────────────────────
                                  _WorldProgressCard(
                                    levelsPlayed: _levelsPlayed,
                                  ),

                                  const SizedBox(height: 24),

                                  // ── Poderes desbloqueados ──────────────────────
                                  _PowersCard(),

                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.15),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorldProgressCard extends StatelessWidget {
  final int levelsPlayed;
  const _WorldProgressCard({required this.levelsPlayed});

  @override
  Widget build(BuildContext context) {
    final worlds = [
      (
        name: 'Bosque',
        color: const Color(0xFF4CAF50),
        total: 3,
        icon: Icons.forest_rounded,
      ),
      (
        name: 'Fabrica',
        color: const Color(0xFFFF5722),
        total: 3,
        icon: Icons.factory_rounded,
      ),
      (
        name: 'Ruinas',
        color: const Color(0xFFFFD700),
        total: 3,
        icon: Icons.auto_awesome_rounded,
      ),
      (
        name: 'Jefe Final',
        color: const Color(0xFFE53935),
        total: 1,
        icon: Icons.whatshot_rounded,
      ),
    ];

    int remaining = levelsPlayed;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.map_rounded, color: Color(0xFFFFD700), size: 18),
              SizedBox(width: 8),
              Text(
                'Progreso por mundo',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...worlds.map((w) {
            final done = remaining.clamp(0, w.total);
            remaining = (remaining - w.total).clamp(0, 100);
            final pct = w.total > 0 ? done / w.total : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(w.icon, color: w.color, size: 16),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 70,
                    child: Text(
                      w.name,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct.toDouble(),
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation(w.color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$done/${w.total}',
                    style: TextStyle(
                      color: w.color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PowersCard extends StatelessWidget {
  const _PowersCard();

  @override
  Widget build(BuildContext context) {
    final powers = [
      (icon: Icons.flash_on, label: 'Dash', color: Colors.purple),
      (
        icon: Icons.arrow_downward,
        label: 'Aplastamiento',
        color: Colors.orange,
      ),
      (
        icon: Icons.shield_rounded,
        label: 'Escudo',
        color: const Color(0xFF2196F3),
      ),
      (
        icon: Icons.rocket_launch_rounded,
        label: 'Super Salto',
        color: const Color(0xFF9C27B0),
      ),
      (
        icon: Icons.hourglass_bottom_rounded,
        label: 'Tiempo Lento',
        color: const Color(0xFF00BCD4),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFFFFD700),
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'Habilidades',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: powers
                .map(
                  (p) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: p.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.color.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(p.icon, color: p.color, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          p.label,
                          style: TextStyle(
                            color: p.color,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
