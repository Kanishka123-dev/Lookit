import 'package:makkalcalendar/core/utils/Support.dart';

class ResultScheduleList {
  List<ResScheduleList> masterdat;

  ResultScheduleList({
    required this.masterdat,
  });

  factory ResultScheduleList.fromJson(Map<String, dynamic> json) =>
      ResultScheduleList(
        masterdat: List<ResScheduleList>.from(
            json["masterdat"].map((x) => ResScheduleList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "masterdat": List<dynamic>.from(masterdat.map((x) => x.toJson())),
      };
}

class ResScheduleList {
  String? id;
  String? name;
  String? description;
  String? year;

  ResScheduleList({
    this.id,
    this.name,
    this.description,
    this.year,
  });

  factory ResScheduleList.fromJson(Map<String, dynamic> json) =>
      ResScheduleList(
        id: formatResponseData(json["id"].toString()),
        name: formatResponseData(json["name"].toString()),
        description: formatResponseData(json["description"].toString()),
        year: formatResponseData(json["year"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "year": year,
      };
}
