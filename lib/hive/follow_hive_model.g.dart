// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'follow_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FollowedChannelAdapter extends TypeAdapter<FollowedChannel> {
  @override
  final int typeId = 5;

  @override
  FollowedChannel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FollowedChannel(
      channelId: fields[0] as String,
      channelName: fields[1] as String,
      channelImageUrl: fields[2] as String?,
      followedAt: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, FollowedChannel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.channelId)
      ..writeByte(1)
      ..write(obj.channelName)
      ..writeByte(2)
      ..write(obj.channelImageUrl)
      ..writeByte(3)
      ..write(obj.followedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FollowedChannelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
