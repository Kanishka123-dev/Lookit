import 'package:makkalcalendar/core/utils/Support.dart';

class CategoryModelList {
  String id;
  String name;
  String image;

  CategoryModelList({
    required this.id,
    required this.name,
    required this.image,
  });

  factory CategoryModelList.fromJson(Map<String, dynamic> json) =>
      CategoryModelList(
        id: json["id"],
        name: json["name"],
        image: json["image"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "image": image,
      };
}

class Articlecategories {
  String? id;
  String? name;
  String? fullImgPath;

  Articlecategories({
    this.id,
    this.name,
    this.fullImgPath,
  });

  factory Articlecategories.fromJson(Map<String, dynamic> json) =>
      Articlecategories(
        id: formatResponseData(json["id"].toString()),
        name: formatResponseData(json["name"].toString()),
        fullImgPath: formatResponseData(json["FullImgPath"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "FullImgPath": fullImgPath,
      };
}
