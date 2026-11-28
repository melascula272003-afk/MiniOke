import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/room.dart';
import '../services/supabase_service.dart';
import 'auth_provider.dart';

final roomStreamProvider = StreamProvider.family<Room, String>((ref, roomId) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return const Stream<Room>.empty();
  return client
      .from('rooms')
      .stream(primaryKey: ['id'])
      .eq('id', roomId)
      .where((list) => list.isNotEmpty)
      .map((list) => Room.fromJson(list.first));
});

final roomParticipantsStreamProvider =
    StreamProvider.family<List<RoomParticipant>, String>((ref, roomId) {
      final client = ref.watch(supabaseClientProvider);
      if (client == null) return const Stream<List<RoomParticipant>>.empty();
      return client
          .from('room_participants')
          .stream(primaryKey: ['room_id', 'user_id'])
          .eq('room_id', roomId)
          .order('slot')
          .map((list) => list.map((e) => RoomParticipant.fromJson(e)).toList());
    });

final activeRoomsProvider = FutureProvider<List<Room>>((ref) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getActiveRooms();
});

final casualRoomsProvider = FutureProvider<List<Room>>((ref) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getActiveRooms(type: RoomType.casual());
});

final competitiveRoomsProvider = FutureProvider<List<Room>>((ref) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getActiveRooms(type: RoomType.competitive());
});

class RoomNotifier extends AsyncNotifier<Room?> {
  @override
  Future<Room?> build() async => null;

  Future<Room> createCasualRoom({
    required String songId,
    int maxPlayers = 2,
    RoomSettings? settings,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) throw Exception('Not authenticated');

    state = const AsyncLoading();
    try {
      final service = ref.read(supabaseServiceProvider);
      final room = await service.createRoom(
        hostId: user.id,
        songId: songId,
        type: RoomType.casual(),
        maxPlayers: maxPlayers,
        settings: settings,
      );
      state = AsyncData(room);
      return room;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<Room> createCompetitiveRoom({
    required String songId,
    RoomSettings? settings,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) throw Exception('Not authenticated');

    state = const AsyncLoading();
    try {
      final service = ref.read(supabaseServiceProvider);
      final room = await service.createRoom(
        hostId: user.id,
        songId: songId,
        type: RoomType.competitive(),
        maxPlayers: 2,
        settings: settings,
      );
      state = AsyncData(room);
      return room;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<Room?> joinRoom(String roomCode) async {
    final user = ref.read(currentUserProvider);
    if (user == null) throw Exception('Not authenticated');

    final service = ref.read(supabaseServiceProvider);
    final room = await service.getRoomByCode(roomCode);
    if (room == null) return null;

    final participants = await service.getRoomParticipants(room.id);
    if (participants.length >= room.maxPlayers) {
      throw Exception('Room is full');
    }

    final occupiedSlots = participants
        .map((participant) => participant.slot)
        .toSet();
    final nextSlot = List<int>.generate(
      room.maxPlayers,
      (index) => index,
    ).firstWhere((slot) => !occupiedSlots.contains(slot));
    await service.joinRoom(room.id, nextSlot);
    state = AsyncData(room);
    return room;
  }

  Future<void> leaveRoom() async {
    final room = state.value;
    final user = ref.read(currentUserProvider);
    if (room == null || user == null) return;

    final service = ref.read(supabaseServiceProvider);
    await service.leaveRoom(room.id, user.id);
    state = const AsyncData(null);
  }

  Future<void> setReady(bool ready) async {
    final room = state.value;
    final user = ref.read(currentUserProvider);
    if (room == null || user == null) return;

    final service = ref.read(supabaseServiceProvider);
    await service.setReady(room.id, ready);
  }

  Future<void> startRoom() async {
    final room = state.value;
    final user = ref.read(currentUserProvider);
    if (room == null) throw StateError('No active room to start.');
    if (user == null) throw StateError('Sign in before starting a room.');
    if (room.hostId != user.id) {
      throw StateError('Only the host can start this room.');
    }

    final service = ref.read(supabaseServiceProvider);
    await service.startRoom(room.id);
  }
}

final roomNotifierProvider = AsyncNotifierProvider<RoomNotifier, Room?>(
  RoomNotifier.new,
);
