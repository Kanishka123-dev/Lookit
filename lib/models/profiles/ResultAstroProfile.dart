import 'package:makkalcalendar/core/utils/Support.dart';

class ResultConnectedProfileList {
  bool status;
  String message;
  List<ResConnectedProfile> data;

  ResultConnectedProfileList({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ResultConnectedProfileList.fromJson(Map<String, dynamic> json) =>
      ResultConnectedProfileList(
        status: json["status"],
        message: json["message"],
        data: List<ResConnectedProfile>.from(
            json["data"].map((x) => ResConnectedProfile.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class ResultConnectedProfileInfo {
  bool status;
  String message;
  ResConnectedProfile? data;

  ResultConnectedProfileInfo({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ResultConnectedProfileInfo.fromJson(Map<String, dynamic> json) => ResultConnectedProfileInfo(
    status: json["status"],
    message: json["message"],
    data: ResConnectedProfile.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data?.toJson(),
  };
}


class ResConnectedProfile {
  String? id;
  String? userId;
  String? parentGuidance;
  String? childName;
  String? childPhone;
  String? childRelation;
  String? gender;
  String? isApproved;
  String? approvedBy;
  String? addedDate;
  String? talentProfileImg;
  String? imgApproved;
  String? fullImgPath;
  String? dob;
  String? time;
  String? birthLocation;
  String? lat;
  String? lng;

  ResConnectedProfile({
    this.id,
    this.userId,
    this.parentGuidance,
    this.childName,
    this.childPhone,
    this.childRelation,
    this.gender,
    this.isApproved,
    this.approvedBy,
    this.addedDate,
    this.talentProfileImg,
    this.imgApproved,
    this.fullImgPath,
    this.dob,
    this.time,
    this.birthLocation,
    this.lat,
    this.lng,
  });

  factory ResConnectedProfile.fromJson(Map<String, dynamic> json) =>
      ResConnectedProfile(
        id: formatResponseData(json["id"].toString()),
        userId: formatResponseData(json["user_id"].toString()),
        parentGuidance: formatResponseData(json["parent_guidance"].toString()),
        childName: formatResponseData(json["child_name"].toString()),
        childPhone: formatResponseData(json["child_phone"].toString()),
        childRelation: formatResponseData(json["child_relation"].toString()),
        gender: formatResponseData(json["gender"].toString()),
        isApproved: formatResponseData(json["is_approved"].toString()),
        approvedBy: formatResponseData(json["approved_by"].toString()),
        addedDate: formatResponseData(json["added_date"].toString()),
        talentProfileImg:
            formatResponseData(json["talent_profile_img"].toString()),
        imgApproved: formatResponseData(json["img_approved"].toString()),
        fullImgPath: formatResponseData(json["FullImgPath"].toString()),
        dob: formatResponseData(json["dob"].toString()),
        time: formatResponseData(json["time"].toString()),
        birthLocation: formatResponseData(json["birth_location"].toString()),
        lat: formatResponseData(json["lat"].toString()),
        lng: formatResponseData(json["lng"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "parent_guidance": parentGuidance,
        "child_name": childName,
        "child_phone": childPhone,
        "child_relation": childRelation,
        "gender": gender,
        "is_approved": isApproved,
        "approved_by": approvedBy,
        "added_date": addedDate,
        "talent_profile_img": talentProfileImg,
        "img_approved": imgApproved,
        "FullImgPath": fullImgPath,
        "dob": dob,
        "time": time,
        "birth_location": birthLocation,
        "lat": lat,
        "lng": lng,
      };
}
