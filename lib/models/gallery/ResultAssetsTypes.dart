import 'package:makkalcalendar/core/utils/Support.dart';

class ResultAssetsTypeList {
  List<ResAssetsType> masterdat;

  ResultAssetsTypeList({
    required this.masterdat,
  });

  factory ResultAssetsTypeList.fromJson(Map<String, dynamic> json) => ResultAssetsTypeList(
    masterdat: List<ResAssetsType>.from(json["masterdat"].map((x) => ResAssetsType.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "masterdat": List<dynamic>.from(masterdat.map((x) => x.toJson())),
  };
}

class ResAssetsType {
  int id;
  dynamic masterUserId;
  String appName;
  String type;
  String name;
  String description;
  String img;
  String status;
  int addedBy;
  DateTime createdAt;
  DateTime updatedAt;
  String fullImgPath;
  dynamic location;
  String displayName;

  ResAssetsType({
    required this.id,
    required this.masterUserId,
    required this.appName,
    required this.type,
    required this.name,
    required this.description,
    required this.img,
    required this.status,
    required this.addedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.fullImgPath,
    required this.location,
    required this.displayName,
  });

  factory ResAssetsType.fromJson(Map<String, dynamic> json) => ResAssetsType(
    id: json["id"],
    masterUserId: json["master_user_id"],
    appName: json["app_name"],
    type: json["type"],
    name: json["name"],
    description: json["description"],
    img: json["img"],
    status: json["status"],
    addedBy: json["added_by"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    fullImgPath: json["FullImgPath"],
    location: json["location"],
    displayName: json["display_name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "master_user_id": masterUserId,
    "app_name": appName,
    "type": type,
    "name": name,
    "description": description,
    "img": img,
    "status": status,
    "added_by": addedBy,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "FullImgPath": fullImgPath,
    "location": location,
    "display_name": displayName,
  };
}
