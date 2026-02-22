import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'servicio_supabase.dart';

/// Lobby room model
class LobbyRoom {
  final String id;
  final String name;
  final String hostId;
  final String hostUsername;
  final int maxPlayers;
  final int currentPlayers;
  final String levelId;
  final String status; // waiting, starting, in_progress
  final List<LobbyPlayer> players;

  LobbyRoom({
    required this.id,
    required this.name,
    required this.hostId,
    required this.hostUsername,
    required this.maxPlayers,
    required this.currentPlayers,
    required this.levelId,
    required this.status,
    required this.players,
  });

  factory LobbyRoom.fromJson(Map<String, dynamic> json) {
    return LobbyRoom(
      id: json['id'],
      name: json['name'],
      hostId: json['host_id'],
      hostUsername: json['host_username'] ?? 'Unknown',
      maxPlayers: json['max_players'],
      currentPlayers: json['current_players'],
      levelId: json['level_id'],
      status: json['status'],
      players:
          (json['players'] as List?)
              ?.map((p) => LobbyPlayer.fromJson(p))
              .toList() ??
          [],
    );
  }
}

/// Lobby player model
class LobbyPlayer {
  final String id;
  final String username;
  final String? avatarUrl;
  final bool isReady;

  LobbyPlayer({
    required this.id,
    required this.username,
    this.avatarUrl,
    required this.isReady,
  });

  factory LobbyPlayer.fromJson(Map<String, dynamic> json) {
    return LobbyPlayer(
      id: json['id'],
      username: json['username'],
      avatarUrl: json['avatar_url'],
      isReady: json['is_ready'] ?? false,
    );
  }
}

/// Lobby service for multiplayer rooms
class LobbyService {
  final _supabase = SupabaseService().client;
  RealtimeChannel? _roomChannel;

  /// Create a new lobby room
  Future<String> createRoom({
    required String name,
    required String levelId,
    int maxPlayers = 4,
  }) async {
    final userId = SupabaseService().userId;
    if (userId == null) throw Exception('No user logged in');

    final profile = await _supabase
        .from('profiles')
        .select('username')
        .eq('id', userId)
        .single();

    final response = await _supabase
        .from('lobby_rooms')
        .insert({
          'name': name,
          'host_id': userId,
          'host_username': profile['username'],
          'max_players': maxPlayers,
          'level_id': levelId,
          'status': 'waiting',
        })
        .select()
        .single();

    final roomId = response['id'];

    // Add host as first player
    await joinRoom(roomId);

    return roomId;
  }

  /// Get all available rooms
  Future<List<LobbyRoom>> getAvailableRooms() async {
    final response = await _supabase
        .from('lobby_rooms')
        .select('''
          *,
          lobby_players (
            user_id,
            is_ready,
            profiles (
              username,
              avatar_url
            )
          )
        ''')
        .eq('status', 'waiting')
        .order('created_at', ascending: false);

    return response.map<LobbyRoom>((room) {
      final players = (room['lobby_players'] as List).map((p) {
        return LobbyPlayer(
          id: p['user_id'],
          username: p['profiles']['username'],
          avatarUrl: p['profiles']['avatar_url'],
          isReady: p['is_ready'],
        );
      }).toList();

      return LobbyRoom(
        id: room['id'],
        name: room['name'],
        hostId: room['host_id'],
        hostUsername: room['host_username'],
        maxPlayers: room['max_players'],
        currentPlayers: players.length,
        levelId: room['level_id'],
        status: room['status'],
        players: players,
      );
    }).toList();
  }

  /// Join a room
  Future<void> joinRoom(String roomId) async {
    final userId = SupabaseService().userId;
    if (userId == null) throw Exception('No user logged in');

    await _supabase.from('lobby_players').insert({
      'room_id': roomId,
      'user_id': userId,
      'is_ready': false,
    });
  }

  /// Leave a room
  Future<void> leaveRoom(String roomId) async {
    final userId = SupabaseService().userId;
    if (userId == null) throw Exception('No user logged in');

    await _supabase
        .from('lobby_players')
        .delete()
        .eq('room_id', roomId)
        .eq('user_id', userId);

    // If host left, delete room
    final room = await _supabase
        .from('lobby_rooms')
        .select('host_id')
        .eq('id', roomId)
        .single();

    if (room['host_id'] == userId) {
      await _supabase.from('lobby_rooms').delete().eq('id', roomId);
    }
  }

  /// Toggle ready status
  Future<void> toggleReady(String roomId) async {
    final userId = SupabaseService().userId;
    if (userId == null) throw Exception('No user logged in');

    final current = await _supabase
        .from('lobby_players')
        .select('is_ready')
        .eq('room_id', roomId)
        .eq('user_id', userId)
        .single();

    await _supabase
        .from('lobby_players')
        .update({'is_ready': !current['is_ready']})
        .eq('room_id', roomId)
        .eq('user_id', userId);
  }

  /// Start the game (host only)
  Future<void> startGame(String roomId) async {
    final userId = SupabaseService().userId;
    if (userId == null) throw Exception('No user logged in');

    // Verify user is host
    final room = await _supabase
        .from('lobby_rooms')
        .select('host_id')
        .eq('id', roomId)
        .single();

    if (room['host_id'] != userId) {
      throw Exception('Only host can start the game');
    }

    await _supabase
        .from('lobby_rooms')
        .update({'status': 'starting'})
        .eq('id', roomId);
  }

  /// Subscribe to room updates
  RealtimeChannel subscribeToRoom(String roomId, Function(LobbyRoom) onUpdate) {
    _roomChannel = _supabase.channel('room:$roomId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'lobby_players',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'room_id',
          value: roomId,
        ),
        callback: (payload) async {
          // Fetch updated room data
          final rooms = await getAvailableRooms();
          final room = rooms.firstWhere((r) => r.id == roomId);
          onUpdate(room);
        },
      )
      ..subscribe();

    return _roomChannel!;
  }

  /// Unsubscribe from room updates
  void unsubscribeFromRoom() {
    _roomChannel?.unsubscribe();
    _roomChannel = null;
  }
}
