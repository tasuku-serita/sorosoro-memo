// GENERATED CODE - DO NOT MODIFY BY HAND
// Run: flutter pub run build_runner build

part of 'consumable.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ConsumableAdapter extends TypeAdapter<Consumable> {
  @override
  final int typeId = 0;

  @override
  Consumable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Consumable(
      id: fields[0] as String,
      name: fields[1] as String,
      cycleDays: fields[2] as int,
      lastReplacedAt: fields[3] as DateTime,
      priceYen: fields[4] as int?,
      replacementCount: fields[5] as int,
      iconKey: fields[6] as String,
      createdAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Consumable obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.cycleDays)
      ..writeByte(3)
      ..write(obj.lastReplacedAt)
      ..writeByte(4)
      ..write(obj.priceYen)
      ..writeByte(5)
      ..write(obj.replacementCount)
      ..writeByte(6)
      ..write(obj.iconKey)
      ..writeByte(7)
      ..write(obj.createdAt);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConsumableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}
