import 'package:hive_flutter/hive_flutter.dart';
import '../models/room.dart';
import '../models/item.dart';
import '../models/user_progress.dart';
import '../models/daily_challenge.dart';

class DatabaseService {
  // Nombres de las cajas de Hive
  static const String _roomsBoxName = 'rooms';
  static const String _itemsBoxName = 'items';
  static const String _userProgressBoxName = 'userProgress';
  static const String _dailyChallengeBoxName = 'dailyChallenge';

  // Inicializar Hive
  static Future<void> init() async {
    await Hive.initFlutter();

    // Registrar adaptadores
    Hive.registerAdapter(RoomAdapter());
    Hive.registerAdapter(ItemAdapter());
    Hive.registerAdapter(UserProgressAdapter());
    Hive.registerAdapter(DailyChallengeAdapter());

    // Abrir boxes
    await Hive.openBox<Room>(_roomsBoxName);
    await Hive.openBox<Item>(_itemsBoxName);
    await Hive.openBox<UserProgress>(_userProgressBoxName);
    await Hive.openBox<DailyChallenge>(_dailyChallengeBoxName);

    // Inicializar progreso de usuario si no existe
    await _initUserProgress();
    await _initDailyChallenge();
  }

  static Future<void> _initUserProgress() async {
    final box = Hive.box<UserProgress>(_userProgressBoxName);
    if (box.isEmpty) {
      final progress = UserProgress();
      // Primero guardamos en el box
      await box.put('progress', progress);
      // Luego llamamos a resetDailyMissions que hace save()
      progress.resetDailyMissions();
    }
  }

  static Future<void> _initDailyChallenge() async {
    final box = Hive.box<DailyChallenge>(_dailyChallengeBoxName);
    if (box.isEmpty) {
      await box.put('challenge', DailyChallenge());
    }
  }

  // Obtener boxes
  static Box<Room> get roomsBox => Hive.box<Room>(_roomsBoxName);
  static Box<Item> get itemsBox => Hive.box<Item>(_itemsBoxName);
  static Box<UserProgress> get userProgressBox => Hive.box<UserProgress>(_userProgressBoxName);
  static Box<DailyChallenge> get dailyChallengeBox => Hive.box<DailyChallenge>(_dailyChallengeBoxName);

  // CRUD Rooms
  static Future<void> addRoom(Room room) async {
    await roomsBox.put(room.id, room);
  }

  static Future<void> updateRoom(Room room) async {
    await room.save();
  }

  static Future<void> deleteRoom(String roomId) async {
    final room = roomsBox.get(roomId);
    if (room != null) {
      for (var itemId in room.objectIds) {
        await itemsBox.delete(itemId);
      }
      await roomsBox.delete(roomId);
    }
  }

  static List<Room> getAllRooms() {
    return roomsBox.values.toList();
  }

  static Room? getRoom(String roomId) {
    return roomsBox.get(roomId);
  }

  // CRUD Items
  static Future<void> addItem(Item item) async {
    await itemsBox.put(item.id, item);
    
    // Añadir a la habitación
    final room = roomsBox.get(item.roomId);
    room?.addObject(item.id);
    
    // Si tiene contenedor padre, añadirlo al contenedor
    if (item.parentContainerId != null) {
      final container = itemsBox.get(item.parentContainerId);
      container?.addItem(item.id);
    }
  }

  static Future<void> updateItem(Item item) async {
    await item.save();
  }

  static Future<void> deleteItem(String itemId) async {
    final item = itemsBox.get(itemId);
    if (item != null) {
      final room = roomsBox.get(item.roomId);
      room?.removeObject(itemId);
      
      if (item.parentContainerId != null) {
        final container = itemsBox.get(item.parentContainerId);
        container?.removeItem(itemId);
      }
      
      if (item.isContainer) {
        for (var containedId in item.containedItemIds) {
          await itemsBox.delete(containedId);
        }
      }
      
      await itemsBox.delete(itemId);
    }
  }

  static List<Item> getAllItems() {
    return itemsBox.values.toList();
  }

  static Item? getItem(String itemId) {
    return itemsBox.get(itemId);
  }

  static List<Item> getItemsInRoom(String roomId) {
    return itemsBox.values.where((item) => item.roomId == roomId).toList();
  }

  // User Progress
  static UserProgress getUserProgress() {
    return userProgressBox.get('progress') ?? UserProgress();
  }

  static Future<void> updateUserProgress(UserProgress progress) async {
    await progress.save();
  }

  // Daily Challenge
  static DailyChallenge getDailyChallenge() {
    return dailyChallengeBox.get('challenge') ?? DailyChallenge();
  }

  static Future<void> updateDailyChallenge(DailyChallenge challenge) async {
    await challenge.save();
  }
}