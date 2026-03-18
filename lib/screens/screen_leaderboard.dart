import 'package:flutter/material.dart';
import '../services/service_supabase.dart';

class ScreenLeaderboard extends StatefulWidget {
  const ScreenLeaderboard({super.key});
  @override
  State<ScreenLeaderboard> createState() => _ScreenLeaderboardState();
}

class _ScreenLeaderboardState extends State<ScreenLeaderboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _supabase = SupabaseService();

  bool _loading = true;
  List<Map<String, dynamic>> _global = [];
  List<Map<String, dynamic>> _mine = [];
  String? _error;
  String? _myUserId;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _myUserId = _supabase.currentUser?.id;
    _loadData();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() { _loading = true; _error = null; });
    try {
      // Global: aggregated scores
      final globalRaw = await _supabase.getGlobalLeaderboard(limit: 50);
      // Per-level: my personal records
      List<Map<String, dynamic>> myRecords = [];
      if (_myUserId != null) {
        final raw = await _supabase.client
            .from('leaderboard')
            .select('level_id, score, time_seconds, deaths, collectibles, submitted_at')
            .eq('user_id', _myUserId!)
            .order('score', ascending: false);
        myRecords = List<Map<String, dynamic>>.from(raw);
      }
      if (mounted) {
        setState(() {
          _global = List<Map<String, dynamic>>.from(globalRaw);
          _mine = myRecords;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = 'Error cargando datos: $e'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A0F2E), Color(0xFF2D1B4E)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_rounded,
                          color: Color(0xFFFFD700), size: 24),
                    ),
                    const Expanded(
                      child: Text('RECORDS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w900,
                          color: Color(0xFFFFD700), letterSpacing: 3)),
                    ),
                    IconButton(
                      icon: _loading
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(color: Color(0xFFFFD700), strokeWidth: 2))
                          : const Icon(Icons.refresh_rounded, color: Color(0xFFFFD700), size: 24),
                      onPressed: _loading ? null : _loadData,
                    ),
                  ],
                ),
              ),

              // ── Tabs ─────────────────────────────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.2)),
                ),
                child: TabBar(
                  controller: _tabs,
                  indicator: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA000)]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.white54,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'GLOBAL', icon: Icon(Icons.public_rounded, size: 16)),
                    Tab(text: 'MIS RECORDS', icon: Icon(Icons.person_rounded, size: 16)),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ── Content ───────────────────────────────────────────────
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)))
                    : _error != null
                        ? _errorView()
                        : TabBarView(
                            controller: _tabs,
                            children: [
                              _GlobalTab(entries: _global, myUserId: _myUserId),
                              _MyRecordsTab(records: _mine),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, color: Colors.redAccent.withValues(alpha: 0.7), size: 48),
          const SizedBox(height: 12),
          Text(_error!,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
            textAlign: TextAlign.center),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFFD700)),
            label: const Text('Reintentar', style: TextStyle(color: Color(0xFFFFD700))),
          ),
        ],
      ),
    );
  }
}

// ── Global Leaderboard Tab ───────────────────────────────────────────────────
class _GlobalTab extends StatelessWidget {
  final List<Map<String, dynamic>> entries;
  final String? myUserId;
  const _GlobalTab({required this.entries, this.myUserId});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events_outlined,
                color: Colors.white.withValues(alpha: 0.3), size: 56),
            const SizedBox(height: 12),
            Text('Sin registros aun',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14)),
          ],
        ),
      );
    }

    // Top 3 podium
    final top3 = entries.take(3).toList();
    final rest = entries.skip(3).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        // Podium
        if (top3.isNotEmpty) ...[
          _PodiumWidget(top3: top3),
          const SizedBox(height: 16),
        ],
        // Rest of entries
        ...rest.asMap().entries.map((e) {
          final rank = e.key + 4;
          final entry = e.value;
          final isMe = entry['user_id'] == myUserId;
          return _LeaderboardRow(rank: rank, entry: entry, isMe: isMe);
        }),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _PodiumWidget extends StatelessWidget {
  final List<Map<String, dynamic>> top3;
  const _PodiumWidget({required this.top3});

  @override
  Widget build(BuildContext context) {
    const colors = [Color(0xFFFFD700), Color(0xFFB0BEC5), Color(0xFFBF8657)];
    const heights = [100.0, 80.0, 65.0];
    final order = top3.length >= 3 ? [1, 0, 2] : [0]; // 2nd, 1st, 3rd visual order

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: order.where((i) => i < top3.length).map((idx) {
          final entry = top3[idx];
          final color = colors[idx];
          final h = heights[idx];
          final username = entry['username'] as String? ?? '???';
          final score = entry['total_score'] ?? entry['score'] ?? 0;
          final rank = idx + 1;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Crown for #1
              if (rank == 1)
                Icon(Icons.emoji_events_rounded, color: color, size: 28),
              // Avatar circle
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.2),
                  border: Border.all(color: color, width: 2),
                ),
                child: Center(
                  child: Text(username[0].toUpperCase(),
                    style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 18)),
                ),
              ),
              const SizedBox(height: 4),
              Text(username.length > 8 ? '${username.substring(0, 8)}..' : username,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              Text('$score pts',
                style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Container(
                width: 70, height: h,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8), topRight: Radius.circular(8)),
                  border: Border.all(color: color.withValues(alpha: 0.4)),
                ),
                child: Center(
                  child: Text('#$rank',
                    style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final int rank;
  final Map<String, dynamic> entry;
  final bool isMe;
  const _LeaderboardRow({required this.rank, required this.entry, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final username = entry['username'] as String? ?? '???';
    final score = entry['total_score'] ?? entry['score'] ?? 0;
    final levels = entry['levels_played'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe
            ? const Color(0xFFFFD700).withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isMe
              ? const Color(0xFFFFD700).withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text('#$rank',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 13, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.07),
              border: Border.all(color: Colors.white24),
            ),
            child: Center(
              child: Text(username[0].toUpperCase(),
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(username,
                  style: TextStyle(
                    color: isMe ? const Color(0xFFFFD700) : Colors.white,
                    fontSize: 13, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis),
                Text('$levels niveles jugados',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 10)),
              ],
            ),
          ),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 14),
              const SizedBox(width: 4),
              Text('$score',
                style: const TextStyle(
                  color: Color(0xFFFFD700), fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.5)),
              ),
              child: const Text('TU', style: TextStyle(color: Color(0xFFFFD700), fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }
}

// ── My Records Tab ────────────────────────────────────────────────────────────
class _MyRecordsTab extends StatelessWidget {
  final List<Map<String, dynamic>> records;
  const _MyRecordsTab({required this.records});

  String _worldName(int level) {
    if (level <= 3) return 'Bosque';
    if (level <= 6) return 'Fabrica';
    if (level <= 9) return 'Ruinas';
    return 'Jefe Final';
  }

  Color _worldColor(int level) {
    if (level <= 3) return const Color(0xFF4CAF50);
    if (level <= 6) return const Color(0xFFFF5722);
    if (level <= 9) return const Color(0xFFFFD700);
    return const Color(0xFFE53935);
  }

  String _formatTime(dynamic t) {
    final secs = (t as num?)?.toDouble() ?? 0;
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toStringAsFixed(1).padLeft(4, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sports_esports_outlined,
                color: Colors.white.withValues(alpha: 0.3), size: 56),
            const SizedBox(height: 12),
            Text('Aun no tienes records.\n¡Juega para aparecer aqui!',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
              textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: records.length,
      itemBuilder: (ctx, i) {
        final r = records[i];
        final level = r['level_id'] as int? ?? 0;
        final color = _worldColor(level);
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              // Level badge
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.15),
                  border: Border.all(color: color, width: 2),
                ),
                child: Center(
                  child: Text('N$level',
                    style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nivel $level - ${_worldName(level)}',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _chip(Icons.timer_rounded, _formatTime(r['time_seconds']), Colors.blueAccent),
                        const SizedBox(width: 6),
                        _chip(Icons.close_rounded, '${r['deaths'] ?? 0} muertes', Colors.redAccent),
                        const SizedBox(width: 6),
                        _chip(Icons.diamond_rounded, '${r['collectibles'] ?? 0}', Colors.cyanAccent),
                      ],
                    ),
                  ],
                ),
              ),
              // Score
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 16),
                  Text('${r['score'] ?? 0}',
                    style: const TextStyle(color: Color(0xFFFFD700), fontSize: 16, fontWeight: FontWeight.w900)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _chip(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(color: color, fontSize: 10)),
      ],
    );
  }
}