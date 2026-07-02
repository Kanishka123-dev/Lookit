// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProfileModelAdapter extends TypeAdapter<UserProfileModel> {
  @override
  final int typeId = 10;

  @override
  UserProfileModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfileModel(
      id: fields[0] as dynamic,
      name: fields[1] as dynamic,
      mobile: fields[2] as dynamic,
      email: fields[3] as dynamic,
      dob: fields[4] as dynamic,
      referalCode: fields[5] as dynamic,
      couponExist: fields[6] as dynamic,
      userRights: fields[7] as dynamic,
      contentRequest: fields[8] as dynamic,
      userRole: fields[9] as dynamic,
      profileImage: fields[10] as dynamic,
      gender: fields[11] as dynamic,
      marriagestatus: fields[12] as dynamic,
      district: fields[13] as dynamic,
      city: fields[14] as dynamic,
      rasi: fields[15] as dynamic,
      natchathiram: fields[16] as dynamic,
      isCreater: fields[17] as dynamic,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfileModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.mobile)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.dob)
      ..writeByte(5)
      ..write(obj.referalCode)
      ..writeByte(6)
      ..write(obj.couponExist)
      ..writeByte(7)
      ..write(obj.userRights)
      ..writeByte(8)
      ..write(obj.contentRequest)
      ..writeByte(9)
      ..write(obj.userRole)
      ..writeByte(10)
      ..write(obj.profileImage)
      ..writeByte(11)
      ..write(obj.gender)
      ..writeByte(12)
      ..write(obj.marriagestatus)
      ..writeByte(13)
      ..write(obj.district)
      ..writeByte(14)
      ..write(obj.city)
      ..writeByte(15)
      ..write(obj.rasi)
      ..writeByte(16)
      ..write(obj.natchathiram)
      ..writeByte(17)
      ..write(obj.isCreater);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
