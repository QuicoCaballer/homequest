import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/room.dart';
import '../models/item.dart';
import '../models/user_progress.dart';
import '../models/daily_challenge.dart';
import '../services/database_service.dart';
import '../services/gamification_service.dart';

// Provider de habitaciones
final roomsProvider = StateNotifierProvider<RoomsNotifier, List<Room>>((ref) {
  return RoomsNotifier();
});

class RoomsNotifier extends StateNotifier<List<Room>> {
  RoomsNotifier() : super([]) {
    loadRooms();
  }

  void loadRooms() {
    state = DatabaseService.getAllRooms();
  }

  Future<void> addRoom(Room room) async {
    await DatabaseService.addRoom(room);
    GamificationService.onRoomAdded();
    loadRooms();
  }

  Future<void> updateRoom(Room room) async {
    await DatabaseService.updateRoom(room);
    loadRooms();
  }

  Future<void> deleteRoom(String roomId) async {
    await DatabaseService.deleteRoom(roomId);
    loadRooms();
  }
}

// Provider de objetos
final itemsProvider = StateNotifierProvider<ItemsNotifier, List<Item>>((ref) {
  return ItemsNotifier();
});

class ItemsNotifier extends StateNotifier<List<Item>> {
  ItemsNotifier() : super([]) {
    loadItems();
  }

  void loadItems() {
    state = DatabaseService.getAllItems();
  }

  Future<void> addItem(Item item) async {
    await DatabaseService.addItem(item);
    GamificationService.onItemAdded();
    GamificationService.checkRoomMilestone(item.roomId);
    loadItems();
  }

  Future<void> updateItem(Item item) async {
    await DatabaseService.updateItem(item);
    loadItems();
  }

  Future<void> deleteItem(String itemId) async {
    await DatabaseService.deleteItem(itemId);
    loadItems();
  }

  List<Item> getItemsInRoom(String roomId) {
    return state.where((item) => item.roomId == roomId).toList();
  }
}

// Provider de progreso del usuario
final userProgressProvider = StateNotifierProvider<UserProgressNotifier, UserProgress>((ref) {
  return UserProgressNotifier();
});

class UserProgressNotifier extends StateNotifier<UserProgress> {
  UserProgressNotifier() : super(UserProgress()) {
    loadProgress();
    GamificationService.checkAndResetDailyMissions();
  }

  void loadProgress() {
    state = DatabaseService.getUserProgress();
  }

  void refresh() {
    loadProgress();
  }
}

// Provider del desafío diario
final dailyChallengeProvider = StateNotifierProvider<DailyChallengeNotifier, DailyChallenge>((ref) {
  return DailyChallengeNotifier();
});

class DailyChallengeNotifier extends StateNotifier<DailyChallenge> {
  DailyChallengeNotifier() : super(DailyChallenge()) {
    loadChallenge();
    checkAndGenerateChallenge();
  }

  void loadChallenge() {
    state = DatabaseService.getDailyChallenge();
  }

  void checkAndGenerateChallenge() {
    if (!state.isToday()) {
      final newItemId = GamificationService.generateDailyChallenge();
      if (newItemId != null) {
        loadChallenge();
      }
    }
  }

  void completeChallenge() {
    GamificationService.onDailyChallengeCompleted();
    loadChallenge();
  }
}

// Provider de estadísticas
final statsProvider = Provider<Map<String, dynamic>>((ref) {
  final rooms = ref.watch(roomsProvider);
  final items = ref.watch(itemsProvider);
  final progress = ref.watch(userProgressProvider);

  return {
    'totalRooms': rooms.length,
    'totalItems': items.length,
    'totalPoints': progress.totalPoints,
    'currentLevel': progress.currentLevel,
    'levelName': progress.levelName,
    'levelProgress': progress.levelProgress,
    'currentStreak': progress.currentStreak,
    'unlockedBadges': progress.unlockedBadges.length,
  };
});