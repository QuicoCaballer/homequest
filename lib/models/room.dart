import 'package:hive/hive.dart';

part 'room.g.dart';

@HiveType(typeId: 0)
class Room extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? imagePath;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  List<String> objectIds;

  Room({
    required this.id,
    required this.name,
    this.imagePath,
    required this.createdAt,
    List<String>? objectIds,
  }) : objectIds = objectIds ?? [];

  int get objectCount => objectIds.length;

  void addObject(String objectId) {
    if (!objectIds.contains(objectId)) {
      objectIds.add(objectId);
      save();
    }
  }

  void removeObject(String objectId) {
    objectIds.remove(objectId);
    save();
  }
}