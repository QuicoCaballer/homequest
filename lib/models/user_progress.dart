import 'package:hive/hive.dart';

part 'user_progress.g.dart';

@HiveType(typeId: 2)
class UserProgress extends HiveObject {
  @HiveField(0)
  int totalPoints;

  @HiveField(1)
  int currentLevel;

  @HiveField(2)
  List<String> unlockedBadges;

  @HiveField(3)
  int currentStreak;

  @HiveField(4)
  DateTime? lastMissionCompletedDate;

  @HiveField(5)
  Map<String, bool> dailyMissions;

  @HiveField(6)
  DateTime? lastDailyMissionReset;

  UserProgress({
    this.totalPoints = 0,
    this.currentLevel = 1,
    List<String>? unlockedBadges,
    this.currentStreak = 0,
    this.lastMissionCompletedDate,
    Map<String, bool>? dailyMissions,
    this.lastDailyMissionReset,
  })  : unlockedBadges = unlockedBadges ?? [],
        dailyMissions = dailyMissions ?? {};

  void addPoints(int points) {
    totalPoints += points;
    _checkLevelUp();
    save();
  }

  void _checkLevelUp() {
    int newLevel = (totalPoints ~/ 500) + 1;
    if (newLevel > currentLevel) {
      currentLevel = newLevel;
    }
  }

  void unlockBadge(String badgeId) {
    if (!unlockedBadges.contains(badgeId)) {
      unlockedBadges.add(badgeId);
      // Sumar 50 puntos por cada badge desbloqueado
      totalPoints += 50;
      save();
    }
  }

  String get levelName {
    if (currentLevel <= 2) return 'Principiante';
    if (currentLevel <= 5) return 'Organizador';
    if (currentLevel <= 10) return 'Experto';
    if (currentLevel <= 15) return 'Maestro del Orden';
    return 'Leyenda del Orden';
  }

  double get levelProgress {
    int pointsInCurrentLevel = totalPoints % 500;
    return pointsInCurrentLevel / 500.0;
  }

  void updateStreak(DateTime today) {
    if (lastMissionCompletedDate == null) {
      currentStreak = 1;
    } else {
      DateTime lastDate = DateTime(
        lastMissionCompletedDate!.year,
        lastMissionCompletedDate!.month,
        lastMissionCompletedDate!.day,
      );
      DateTime todayDate = DateTime(today.year, today.month, today.day);
      
      int daysDifference = todayDate.difference(lastDate).inDays;
      
      if (daysDifference == 1) {
        currentStreak++;
      } else if (daysDifference > 1) {
        currentStreak = 1;
      }
    }
    
    lastMissionCompletedDate = today;
    save();
  }

  void resetDailyMissions() {
    dailyMissions = {
      'add_3_items': false,
      'add_new_room': false,
      'complete_challenge': false,
    };
    lastDailyMissionReset = DateTime.now();
    save();
  }

  void completeMission(String missionId) {
    if (dailyMissions.containsKey(missionId)) {
      dailyMissions[missionId] = true;
      
      if (dailyMissions.values.every((completed) => completed)) {
        updateStreak(DateTime.now());
      }
      
      save();
    }
  }
}