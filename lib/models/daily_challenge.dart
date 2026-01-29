import 'package:hive/hive.dart';

part 'daily_challenge.g.dart';

@HiveType(typeId: 3)
class DailyChallenge extends HiveObject {
  @HiveField(0)
  String? itemId; // ID del objeto a encontrar

  @HiveField(1)
  DateTime? createdDate;

  @HiveField(2)
  bool completed;

  @HiveField(3)
  DateTime? completedAt;

  DailyChallenge({
    this.itemId,
    this.createdDate,
    this.completed = false,
    this.completedAt,
  });

  // Verificar si es del día de hoy
  bool isToday() {
    if (createdDate == null) return false;
    
    DateTime now = DateTime.now();
    return createdDate!.year == now.year &&
           createdDate!.month == now.month &&
           createdDate!.day == now.day;
  }

  // Completar desafío
  void complete() {
    completed = true;
    completedAt = DateTime.now();
    save();
  }

  // Crear nuevo desafío
  void setNewChallenge(String newItemId) {
    itemId = newItemId;
    createdDate = DateTime.now();
    completed = false;
    completedAt = null;
    save();
  }
}