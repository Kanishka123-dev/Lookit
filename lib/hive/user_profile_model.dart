import 'package:hive/hive.dart';

part 'user_profile_model.g.dart';

@HiveType(typeId: 10)
class UserProfileModel extends HiveObject {
  @HiveField(0)
  dynamic id;

  @HiveField(1)
  dynamic name;

  @HiveField(2)
  dynamic mobile;

  @HiveField(3)
  dynamic email;

  @HiveField(4)
  dynamic dob;

  @HiveField(5)
  dynamic referalCode;

  @HiveField(6)
  dynamic couponExist;

  @HiveField(7)
  dynamic userRights;

  @HiveField(8)
  dynamic contentRequest;

  @HiveField(9)
  dynamic userRole;

  @HiveField(10)
  dynamic profileImage;

  @HiveField(11)
  dynamic gender;

  @HiveField(12)
  dynamic marriagestatus;

  @HiveField(13)
  dynamic district;

  @HiveField(14)
  dynamic city;

  @HiveField(15)
  dynamic rasi;

  @HiveField(16)
  dynamic natchathiram;

  @HiveField(17)
  dynamic isCreater;

  UserProfileModel({
    this.id,
    this.name,
    this.mobile,
    this.email,
    this.dob,
    this.referalCode,
    this.couponExist,
    this.userRights,
    this.contentRequest,
    this.userRole,
    this.profileImage,
    this.gender,
    this.marriagestatus,
    this.district,
    this.city,
    this.rasi,
    this.natchathiram,
    this.isCreater,
  });

  factory UserProfileModel.fromApi(dynamic user) {
    return UserProfileModel(
      id: user.id,
      name: user.name,
      mobile: user.mobile,
      email: user.email,
      dob: user.dob,
      referalCode: user.referalCode,
      couponExist: user.couponExist,
      userRights: user.userRights,
      contentRequest: user.contentRequest,
      userRole: user.userRole,
      profileImage: user.profileImage,
      gender: user.gender,
      marriagestatus: user.marriagestatus,
      district: user.district,
      city: user.city,
      rasi: user.rasi,
      natchathiram: user.natchathiram,
      isCreater: user.isCreater,
    );
  }
}