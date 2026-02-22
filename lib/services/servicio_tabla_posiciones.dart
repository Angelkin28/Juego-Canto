import 'servicio_supabase.dart';

/// Leaderboard service for managing scores
class LeaderboardService {
  final _supabase = SupabaseService().client;

  /// Submit score for a level
  Future<void> submitScore({
    required String levelId,
    required double time,
    required int deaths,
    required int collectibles,
  }) async {
    final userId = SupabaseService().userId;
    if (userId == null) throw Exception('No user logged in');

    // Calculate score (lower time and deaths = better score)
    final score = _calculateScore(time, deaths, collectibles);

    // Check if user has existing score for this level
    final existingScore = await _supabase
        .from('leaderboard')
        .select()
        .eq('user_id', userId)
        .eq('level_id', levelId)
        .maybeSingle();

    if (existingScore == null || score > existingScore['score']) {
      // Insert or update with better score
      await _supabase.from('leaderboard').upsert({
        'user_id': userId,
        'level_id': levelId,
        'score': score,
        'time': time,
        'deaths': deaths,
        'collectibles': collectibles,
        'submitted_at': DateTime.now().toIso8601String(),
      });
    }
  }

  /// Get top scores for a level
  Future<List<Map<String, dynamic>>> getTopScores({
    required String levelId,
    int limit = 100,
  }) async {
    final response = await _supabase
        .from('leaderboard')
        .select('''
          *,
          profiles (
            username,
            avatar_url
          )
        ''')
        .eq('level_id', levelId)
        .order('score', ascending: false)
        .limit(limit);

    return List<Map<String, dynamic>>.from(response);
  }

  /// Get user's rank for a level
  Future<int?> getUserRank({required String levelId}) async {
    final userId = SupabaseService().userId;
    if (userId == null) return null;

    final userScore = await _supabase
        .from('leaderboard')
        .select('score')
        .eq('user_id', userId)
        .eq('level_id', levelId)
        .maybeSingle();

    if (userScore == null) return null;

    final betterScores = await _supabase
        .from('leaderboard')
        .select('id')
        .eq('level_id', levelId)
        .gt('score', userScore['score']);

    return betterScores.length + 1;
  }

  /// Get global leaderboard (all levels combined)
  Future<List<Map<String, dynamic>>> getGlobalLeaderboard({
    int limit = 100,
  }) async {
    final response = await _supabase.rpc(
      'get_global_leaderboard',
      params: {'limit_count': limit},
    );

    return List<Map<String, dynamic>>.from(response);
  }

  /// Calculate score from stats
  int _calculateScore(double time, int deaths, int collectibles) {
    // Base score of 10000
    int score = 10000;

    // Deduct points for time (1 point per second)
    score -= time.round();

    // Deduct points for deaths (100 points per death)
    score -= deaths * 100;

    // Add bonus for collectibles (50 points each)
    score += collectibles * 50;

    // Ensure score is not negative
    return score > 0 ? score : 0;
  }
}
