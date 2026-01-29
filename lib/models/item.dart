import 'package:hive/hive.dart';

part 'item.g.dart';

enum ItemType {
  object,
  container,
}

@HiveType(typeId: 1)
class Item extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String? imagePath;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  String roomId;

  @HiveField(6)
  int itemType;

  @HiveField(7)
  String? parentContainerId;

  @HiveField(8)
  List<String> containedItemIds;

  // Nuevos campos estructurados
  @HiveField(9)
  String? color;

  @HiveField(10)
  int? purchaseYear;

  @HiveField(11)
  String? condition; // Nuevo, Usado, Deteriorado, etc.

  @HiveField(12)
  String? specifications; // Especificaciones adicionales

  Item({
    required this.id,
    required this.name,
    this.description,
    this.imagePath,
    required this.createdAt,
    required this.roomId,
    this.itemType = 0,
    this.parentContainerId,
    List<String>? containedItemIds,
    this.color,
    this.purchaseYear,
    this.condition,
    this.specifications,
  }) : containedItemIds = containedItemIds ?? [];

  ItemType get type => ItemType.values[itemType];
  
  bool get isContainer => itemType == 1;
  
  int get containedCount => containedItemIds.length;

  void addItem(String itemId) {
    if (isContainer && !containedItemIds.contains(itemId)) {
      containedItemIds.add(itemId);
      save();
    }
  }

  void removeItem(String itemId) {
    containedItemIds.remove(itemId);
    save();
  }
}