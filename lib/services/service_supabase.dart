import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient get client => Supabase.instance.client;

  // Local cache for session-based progress (fallback if offline/not logged in)
  final Set<int> _localUnlockedLevels = {1};
  Set<int> get localUnlockedLevels => _localUnlockedLevels;

  // Initialize local persistence
  Future<void> initLocalPersistence() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLevels = prefs.getStringList('unlocked_levels');
      if (savedLevels != null) {
        _localUnlockedLevels.addAll(
          savedLevels.map((e) => int.tryParse(e) ?? 0),
        );
      }
      final savedHistory = prefs.getStringList('unlocked_history');
      if (savedHistory != null) {
        _localUnlockedHistory.addAll(
          savedHistory.map((e) => int.tryParse(e) ?? 0),
        );
      }
    } catch (e) {
      debugPrint('Error initializing local persistence: $e');
    }
  }

  // Auth
  User? get currentUser => client.auth.currentUser;
  bool get isAuthenticated => currentUser != null;
  String? get userId => currentUser?.id;

  // Sign Up - registro directo sin verificacion de email
  // IMPORTANTE: En Supabase Dashboard > Authentication > Settings
  // desactiva "Enable email confirmations" para que funcione sin OTP
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {'username': username},
    );

    if (response.user != null) {
      // Forzar la creación/actualización del perfil con el email
      try {
        await client.from('profiles').upsert({
          'id': response.user!.id,
          'username': username,
          'email': email,
          'updated_at': DateTime.now().toIso8601String(),
        });
        debugPrint('✅ Perfil creado/actualizado exitosamente para $username');
      } catch (e) {
        debugPrint('⚠️ Error al crear perfil manual: $e');
        // No throw here, maybe the trigger already handled it or the table differs
      }
    }
    
    return response;
  }

  // Sign In
  Future<AuthResponse> signIn({
    required String emailOrUsername,
    required String password,
  }) async {
    String loginEmail = emailOrUsername;

    if (!emailOrUsername.contains('@')) {
      try {
        final profile = await client
            .from('profiles')
            .select('email, id')
            .ilike('username', emailOrUsername.trim())
            .maybeSingle();
            
        if (profile != null) {
          if (profile['email'] != null && (profile['email'] as String).isNotEmpty) {
            loginEmail = profile['email'] as String;
          } else {
            throw Exception('El usuario existe pero no tiene un correo asociado. Por favor contacta a soporte.');
          }
        } else {
          throw Exception('No se encontró el usuario "$emailOrUsername".');
        }
      } catch (e) {
        if (e is Exception) rethrow; // Desplazar nuestra excepcion personalizada
        throw Exception('Error al buscar el usuario: $e');
      }
    }

    return await client.auth.signInWithPassword(
      email: loginEmail,
      password: password,
    );
  }

  // Sign Out
  Future<void> signOut() async {
    await client.auth.signOut();
  }

  // Get Profile
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      final response = await client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return response;
    } catch (e) {
      return null;
    }
  }

  // Update Profile
  Future<void> updateProfile({
    required String userId,
    String? username,
    String? avatarUrl,
  }) async {
    await client
        .from('profiles')
        .update({
          if (username != null) 'username': username,
          if (avatarUrl != null) 'avatar_url': avatarUrl,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', userId);
  }

  // Submit Score
  Future<void> submitScore({
    required String userId,
    required String levelId,
    required int score,
    required double time,
    required int deaths,
    required int collectibles,
  }) async {
    await client.from('leaderboard').upsert({
      'user_id': userId,
      'level_id': levelId,
      'score': score,
      'time': time,
      // 'deaths': deaths, // Removed as column does not exist
      // 'collectibles': collectibles, // Removed as column does not exist
      'submitted_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id,level_id');
  }

  // Unlock Level
  Future<void> unlockLevel(String userId, int levelId) async {
    // Update local cache immediately
    _localUnlockedLevels.add(levelId);

    // Persist to SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _localUnlockedLevels.map((e) => e.toString()).toList();
      await prefs.setStringList('unlocked_levels', list);
    } catch (e) {
      debugPrint('Error saving local progress: $e');
    }

    // If user is logged in, sync with DB
    if (userId != 'local_session' && userId.isNotEmpty) {
      try {
        await client.from('user_progress').upsert({
          'user_id': userId,
          'level_id': levelId,
          'unlocked_at': DateTime.now().toIso8601String(),
        }, onConflict: 'user_id,level_id');
      } catch (e) {
        debugPrint('Error unlocking level in DB: $e');
      }
    }
  }

  // Reset Local Progress
  Future<void> resetLocalProgress() async {
    _localUnlockedLevels.clear();
    _localUnlockedLevels.add(1); // Always keep level 1 unlocked
    _localUnlockedHistory.clear();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('unlocked_levels');
      await prefs.remove('unlocked_history');
    } catch (e) {
      debugPrint('Error resetting local progress: $e');
    }
  }

  // History Unlocking
  final Set<int> _localUnlockedHistory = {};
  Set<int> get localUnlockedHistory => _localUnlockedHistory;

  Future<void> unlockHistory(int levelId) async {
    _localUnlockedHistory.add(levelId);
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _localUnlockedHistory.map((e) => e.toString()).toList();
      await prefs.setStringList('unlocked_history', list);
    } catch (e) {
      debugPrint('Error saving history progress: $e');
    }

    // Sync with DB if logged in (TODO: Add table for history progress if needed)
  }

  bool isHistoryUnlocked(int levelId) {
    return _localUnlockedHistory.contains(levelId);
  }

  // Get Global Leaderboard
  Future<List<Map<String, dynamic>>> getGlobalLeaderboard({
    int limit = 100,
  }) async {
    try {
      final response = await client.rpc(
        'get_global_leaderboard',
        params: {'limit_count': limit},
      );
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  // Get Level Leaderboard
  Future<List<Map<String, dynamic>>> getLevelLeaderboard({
    required String levelId,
    int limit = 100,
  }) async {
    try {
      final response = await client
          .from('leaderboard')
          .select('''
          *,
          profiles:user_id (username, avatar_url)
        ''')
          .eq('level_id', levelId)
          .order('score', ascending: false)
          .limit(limit);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  // Get list of level_ids that this user has submitted scores for
  Future<List<String>> getUserCompletedLevels(String userId) async {
    try {
      final response = await client
          .from('leaderboard')
          .select('level_id')
          .eq('user_id', userId);
      final list = List<Map<String, dynamic>>.from(response);
      final levelIds = list
          .map((e) => e['level_id']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
      return levelIds;
    } catch (e) {
      return [];
    }
  }

  // Get User Inventory (power-ups purchased)
  Future<List<Map<String, dynamic>>> getUserInventory(String userId) async {
    try {
      final response = await client
          .from('user_inventory')
          .select()
          .eq('user_id', userId);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  // Purchase Power-up
  Future<bool> purchasePowerUp({
    required String userId,
    required String powerUpId,
    required String transactionId,
  }) async {
    try {
      final response = await client.from('user_inventory').insert({
        'user_id': userId,
        'power_up_id': powerUpId,
        'transaction_id': transactionId,
        'quantity': 1,
      }).select();

      debugPrint('✅ Compra guardada exitosamente: $response');
      return response.isNotEmpty;
    } catch (e) {
      debugPrint('❌ Error al guardar en user_inventory: $e');
      rethrow;
    }
  }

  // Get Available Power-ups
  Future<List<Map<String, dynamic>>> getAvailablePowerUps() async {
    try {
      final response = await client
          .from('power_ups')
          .select()
          .order('price', ascending: true);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  // Create Lobby Room
  Future<Map<String, dynamic>?> createLobbyRoom({
    required String name,
    required String hostId,
    required String hostUsername,
    required String levelId,
    int maxPlayers = 4,
  }) async {
    try {
      final response = await client
          .from('lobby_rooms')
          .insert({
            'name': name,
            'host_id': hostId,
            'host_username': hostUsername,
            'level_id': levelId,
            'max_players': maxPlayers,
            'status': 'waiting',
          })
          .select()
          .single();
      return response;
    } catch (e) {
      return null;
    }
  }

  // Get Available Rooms
  Future<List<Map<String, dynamic>>> getAvailableRooms() async {
    try {
      final response = await client
          .from('lobby_rooms')
          .select()
          .eq('status', 'waiting')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  // Join Room
  Future<bool> joinRoom({
    required String roomId,
    required String userId,
  }) async {
    try {
      await client.from('lobby_players').insert({
        'room_id': roomId,
        'user_id': userId,
        'is_ready': false,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // Leave Room
  Future<void> leaveRoom({
    required String roomId,
    required String userId,
  }) async {
    await client
        .from('lobby_players')
        .delete()
        .eq('room_id', roomId)
        .eq('user_id', userId);
  }

  // Toggle Ready Status
  Future<void> toggleReady({
    required String roomId,
    required String userId,
    required bool isReady,
  }) async {
    await client
        .from('lobby_players')
        .update({'is_ready': isReady})
        .eq('room_id', roomId)
        .eq('user_id', userId);
  }

  // Subscribe to Room Updates (Realtime)
  RealtimeChannel subscribeToRoom(
    String roomId,
    void Function(Map<String, dynamic>) onUpdate,
  ) {
    final channel = client
        .channel('room:$roomId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'lobby_players',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_id',
            value: roomId,
          ),
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .subscribe();
    return channel;
  }
}
