import 'package:flutter/material.dart';
// import '../services/servicio_tabla_posiciones.dart';
import '../services/servicio_supabase.dart';

/// Pantalla de tabla de posiciones (leaderboard)
class PantallaTablaPosiciones extends StatefulWidget {
  const PantallaTablaPosiciones({super.key});

  @override
  State<PantallaTablaPosiciones> createState() =>
      _EstadoPantallaTablaPosiciones();
}

class _EstadoPantallaTablaPosiciones extends State<PantallaTablaPosiciones>
    with SingleTickerProviderStateMixin {
  // final _leaderboardService = LeaderboardService();
  late TabController _tabController;

  bool _isLoading = true;
  List<Map<String, dynamic>> _globalScores = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadGlobalLeaderboard();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadGlobalLeaderboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final sup = SupabaseService();
      // Fetch global leaderboard from Supabase
      // Note: SupabaseService.getGlobalLeaderboard returns List<Map<String, dynamic>>
      // We expect it to return aggregated scores or raw scores.
      // The user wants to see "what level has those points and time".
      // If we want to show a detailed list of user's scores per level, we might need a different view.
      // But for "Global Leaderboard", usually it's total score.
      // However, the user said: "en el records va aparecer que nivel tiene esos puntos y el tiempo, y cuanto score acumulo"
      // This implies a list of "My Records" or "All Records" with level details.
      
      // Let's modify this to show ALL records (global) with level info.
      // We'll use a simple query on 'leaderboard' table joining profiles.
      
      final response = await sup.client
          .from('leaderboard')
          .select('*, profiles:user_id(username, avatar_url)')
          .order('score', ascending: false)
          .limit(50);
          
      final List<Map<String, dynamic>> scores = List<Map<String, dynamic>>.from(response);

      setState(() {
        _globalScores = scores;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading leaderboard: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Global', icon: Icon(Icons.public)),
            Tab(text: 'Friends', icon: Icon(Icons.people)),
          ],
        ),
        actions: [
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadGlobalLeaderboard,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildGlobalLeaderboard(), _buildFriendsLeaderboard()],
      ),
    );
  }

  Widget _buildGlobalLeaderboard() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadGlobalLeaderboard,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_globalScores.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.leaderboard, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No scores yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'Be the first to complete a level!',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadGlobalLeaderboard,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _globalScores.length,
        itemBuilder: (context, index) {
          return _buildLeaderboardEntry(index, _globalScores[index]);
        },
      ),
    );
  }

  Widget _buildFriendsLeaderboard() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Friends leaderboard',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text('Coming soon!', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildLeaderboardEntry(int index, Map<String, dynamic> entry) {
    final rank = index + 1;
    final profile = entry['profiles'] as Map<String, dynamic>? ?? {};
    final username = profile['username'] ?? 'Unknown';
    final avatarUrl = profile['avatar_url'];
    final levelId = entry['level_id'] ?? '?';
    final time = entry['time'] ?? 0.0;
    final score = entry['score'] ?? 0;

    Color? rankColor;
    if (rank == 1) {
      rankColor = Colors.amber;
    } else if (rank == 2) {
      rankColor = Colors.grey[400];
    } else if (rank == 3) {
      rankColor = Colors.brown[300];
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Rank
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: rankColor ?? Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$rank',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: rankColor != null ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundImage: avatarUrl != null
                  ? NetworkImage(avatarUrl)
                  : null,
              child: avatarUrl == null
                  ? const Icon(Icons.person)
                  : null,
            ),

            const SizedBox(width: 16),

            // Username and stats
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Nivel: $levelId | Tiempo: ${time.toStringAsFixed(2)}s',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            // Score
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$score',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const Text(
                  'pts',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
