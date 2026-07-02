import 'package:makkalcalendar/core/utils/Support.dart';

class ResultServiceProviderList {
  bool status;
  String message;
  List<ResServiceProvider> data;

  ResultServiceProviderList({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ResultServiceProviderList.fromJson(Map<String, dynamic> json) =>
      ResultServiceProviderList(
        status: json["status"],
        message: json["message"],
        data: List<ResServiceProvider>.from(
            json["data"].map((x) => ResServiceProvider.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class ResultServiceProviderInfo {
  bool status;
  String message;
  ResServiceProvider? data;

  ResultServiceProviderInfo({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ResultServiceProviderInfo.fromJson(Map<String, dynamic> json) =>
      ResultServiceProviderInfo(
        status: json["status"],
        message: json["message"],
        data: json["data"]!=null?ResServiceProvider.fromJson(json["data"]):null,
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class ResServiceProvider {
  String? id;
  String? userId;
  String? name;
  String? phonenumber;
  String? dob;
  String? gender;
  String? address;
  String? profileImg;
  String? experience;
  String? approved;
  String? expDesc;
  String? shortDesc;
  String? conslutingCoins;
  String? earnedCoins;
  String? ratting;
  String? serviceTypeId;
  String? aadharNumber;
  String? fullImgPath;

  ResServiceProvider({
    this.id,
    this.userId,
    this.name,
    this.phonenumber,
    this.dob,
    this.gender,
    this.address,
    this.profileImg,
    this.experience,
    this.approved,
    this.expDesc,
    this.shortDesc,
    this.ratting,
    this.conslutingCoins,
    this.earnedCoins,
    this.serviceTypeId,
    this.aadharNumber,
    this.fullImgPath,
  });

  factory ResServiceProvider.fromJson(Map<String, dynamic> json) =>
      ResServiceProvider(
        id: formatResponseData(json["id"].toString()),
        userId: formatResponseData(json["user_id"].toString()),
        name: formatResponseData(json["name"].toString()),
        phonenumber: formatResponseData(json["phonenumber"].toString()),
        dob: formatResponseData(json["dob"].toString()),
        gender: formatResponseData(json["gender"].toString()),
        address: formatResponseData(json["address"].toString()),
        profileImg: formatResponseData(json["profile_img"].toString()),
        experience: formatResponseData(json["experience"].toString()),
        approved: formatResponseData(json["approved"].toString()),
        ratting: formatResponseData(json["ratting"].toString()),
        expDesc: formatResponseData(json["exp_desc"].toString()),
        shortDesc: formatResponseData(json["short_desc"].toString()),
        conslutingCoins:
            formatResponseData(json["consluting_coins"].toString()),
        earnedCoins: formatResponseData(json["earned_coins"].toString()),
        serviceTypeId: formatResponseData(json["service_type_id"].toString()),
        aadharNumber: formatResponseData(json["aadhar_number"].toString()),
        fullImgPath: formatResponseData(json["FullImgPath"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "name": name,
        "phonenumber": phonenumber,
        "dob": dob,
        "gender": gender,
        "address": address,
        "profile_img": profileImg,
        "experience": experience,
        "approved": approved,
        "ratting": ratting,
        "exp_desc": expDesc,
        "short_desc": shortDesc,
        "consluting_coins": conslutingCoins,
        "earned_coins": earnedCoins,
        "service_type_id": serviceTypeId,
        "aadhar_number": aadharNumber,
        "FullImgPath": fullImgPath,
      };
}
