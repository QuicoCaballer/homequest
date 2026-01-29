// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ItemAdapter extends TypeAdapter<Item> {
  @override
  final int typeId = 1;

  @override
  Item read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Item(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String?,
      imagePath: fields[3] as String?,
      createdAt: fields[4] as DateTime,
      roomId: fields[5] as String,
      itemType: fields[6] as int,
      parentContainerId: fields[7] as String?,
      containedItemIds: (fields[8] as List?)?.cast<String>(),
      color: fields[9] as String?,
      purchaseYear: fields[10] as int?,
      condition: fields[11] as String?,
      specifications: fields[12] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Item obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.imagePath)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.roomId)
      ..writeByte(6)
      ..write(obj.itemType)
      ..writeByte(7)
      ..write(obj.parentContainerId)
      ..writeByte(8)
      ..write(obj.containedItemIds)
      ..writeByte(9)
      ..write(obj.color)
      ..writeByte(10)
      ..write(obj.purchaseYear)
      ..writeByte(11)
      ..write(obj.condition)
      ..writeByte(12)
      ..write(obj.specifications);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
