import 'dart:math';
import 'database_service.dart';
import '../models/user_progress.dart';
import '../models/item.dart';
import '../models/room.dart';
import '../models/daily_challenge.dart';

class GamificationService {
  // Constantes de puntos
  static const int pointsPerItem = 10;
  static const int pointsPerRoom = 50;
  static const int pointsPer50Items = 100;
  static const int pointsPerDailyChallenge = 20;
  static const int pointsPerMission = 30;

  // Sistema de badges
  static const Map<String, Map<String, dynamic>> badges = {
    'first_item': {
      'name': 'Primer Paso',
      'description': 'Añade tu primer objeto',
      'icon': '🎯',
      'requirement': 1,
    },
    'collector_10': {
      'name': 'Coleccionista',
      'description': 'Alcanza 10 objetos',
      'icon': '📦',
      'requirement': 10,
    },
    'collector_50': {
      'name': 'Acumulador',
      'description': 'Alcanza 50 objetos',
      'icon': '📚',
      'requirement': 50,
    },
    'collector_100': {
      'name': 'Maestro Coleccionista',
      'description': 'Alcanza 100 objetos',
      'icon': '🏆',
      'requirement': 100,
    },
    'room_5': {
      'name': 'Constructor',
      'description': 'Crea 5 habitaciones',
      'icon': '🏠',
      'requirement': 5,
    },
    'room_10': {
      'name': 'Arquitecto',
      'description': 'Crea 10 habitaciones',
      'icon': '🏛️',
      'requirement': 10,
    },
    'streak_7': {
      'name': 'Constante',
      'description': 'Mantén una racha de 7 días',
      'icon': '🔥',
      'requirement': 7,
    },
    'streak_30': {
      'name': 'Imparable',
      'description': 'Mantén una racha de 30 días',
      'icon': '⚡',
      'requirement': 30,
    },
    'organized_room': {
      'name': 'Habitación Perfecta',
      'description': '50 objetos en una habitación',
      'icon': '✨',
      'requirement': 50,
    },
  };

  // Añadir puntos por objeto nuevo
  static void onItemAdded() {
    final progress = DatabaseService.getUserProgress();
    progress.addPoints(pointsPerItem);
    
    final totalItems = DatabaseService.getAllItems().length;
    
    // Verificar badges de objetos
    _checkItemBadges(progress, totalItems);
    
    // Verificar misión diaria "añadir 3 objetos" - SOLO si no está completada
    _checkDailyMissionProgress(progress);
  }

  // Añadir puntos por habitación nueva
  static void onRoomAdded() {
    final progress = DatabaseService.getUserProgress();
    progress.addPoints(pointsPerRoom);
    
    final totalRooms = DatabaseService.getAllRooms().length;
    
    // Verificar badges de habitaciones
    _checkRoomBadges(progress, totalRooms);
    
    // Completar misión "añadir habitación nueva" - SOLO si no está completada
    if (progress.dailyMissions['add_new_room'] == false) {
      progress.completeMission('add_new_room');
      progress.addPoints(pointsPerMission);
    }
  }

  // Verificar si una habitación alcanzó 50 objetos
  static void checkRoomMilestone(String roomId) {
    final room = DatabaseService.getRoom(roomId);
    if (room != null && room.objectCount == 50) {
      final progress = DatabaseService.getUserProgress();
      progress.addPoints(pointsPer50Items);
      progress.unlockBadge('organized_room');
    }
  }

  // Completar desafío diario
  static void onDailyChallengeCompleted() {
    final progress = DatabaseService.getUserProgress();
    progress.addPoints(pointsPerDailyChallenge);
    
    // Completar misión - SOLO si no está completada
    if (progress.dailyMissions['complete_challenge'] == false) {
      progress.completeMission('complete_challenge');
      progress.addPoints(pointsPerMission);
    }
    
    final challenge = DatabaseService.getDailyChallenge();
    challenge.complete();
  }

  // Generar nuevo desafío diario
  static String? generateDailyChallenge() {
    final items = DatabaseService.getAllItems();
    
    if (items.isEmpty) return null;
    
    // Seleccionar objeto aleatorio
    final random = Random();
    final randomItem = items[random.nextInt(items.length)];
    
    final challenge = DatabaseService.getDailyChallenge();
    challenge.setNewChallenge(randomItem.id);
    
    return randomItem.id;
  }

  // Verificar y resetear misiones diarias
  static void checkAndResetDailyMissions() {
    final progress = DatabaseService.getUserProgress();
    final now = DateTime.now();
    
    if (progress.lastDailyMissionReset == null) {
      progress.resetDailyMissions();
      return;
    }
    
    final lastReset = progress.lastDailyMissionReset!;
    final daysDifference = DateTime(now.year, now.month, now.day)
        .difference(DateTime(lastReset.year, lastReset.month, lastReset.day))
        .inDays;
    
    if (daysDifference >= 1) {
      progress.resetDailyMissions();
    }
  }

  // Verificar badges de objetos
  static void _checkItemBadges(UserProgress progress, int totalItems) {
    if (totalItems >= 1) progress.unlockBadge('first_item');
    if (totalItems >= 10) progress.unlockBadge('collector_10');
    if (totalItems >= 50) progress.unlockBadge('collector_50');
    if (totalItems >= 100) progress.unlockBadge('collector_100');
  }

  // Verificar badges de habitaciones
  static void _checkRoomBadges(UserProgress progress, int totalRooms) {
    if (totalRooms >= 5) progress.unlockBadge('room_5');
    if (totalRooms >= 10) progress.unlockBadge('room_10');
  }

  // Verificar progreso de misión diaria "añadir 3 objetos" - SOLO si no está completada
  static void _checkDailyMissionProgress(UserProgress progress) {
    // Si ya está completada, no hacer nada
    if (progress.dailyMissions['add_3_items'] == true) {
      return;
    }
    
    // Contar objetos añadidos hoy
    final today = DateTime.now();
    final todayItems = DatabaseService.getAllItems().where((item) {
      return item.createdAt.year == today.year &&
             item.createdAt.month == today.month &&
             item.createdAt.day == today.day;
    }).length;
    
    if (todayItems >= 3) {
      progress.completeMission('add_3_items');
      progress.addPoints(pointsPerMission);
    }
  }

  // Obtener misiones del día con estado
  static Map<String, Map<String, dynamic>> getDailyMissionsStatus() {
    final progress = DatabaseService.getUserProgress();
    
    return {
      'add_3_items': {
        'title': 'Añade 3 objetos hoy',
        'description': 'Registra al menos 3 objetos nuevos',
        'points': pointsPerMission,
        'completed': progress.dailyMissions['add_3_items'] ?? false,
        'icon': '📦',
      },
      'add_new_room': {
        'title': 'Fotografía una habitación nueva',
        'description': 'Crea una nueva habitación',
        'points': pointsPerMission,
        'completed': progress.dailyMissions['add_new_room'] ?? false,
        'icon': '🏠',
      },
      'complete_challenge': {
        'title': 'Completa el desafío del día',
        'description': 'Encuentra el objeto del desafío',
        'points': pointsPerMission,
        'completed': progress.dailyMissions['complete_challenge'] ?? false,
        'icon': '🎯',
      },
    };
  }
}