import 'package:makkalcalendar/core/utils/Support.dart';

class ResultScheduleDetailsList {
  List<ResScheduleDetails> masterdat;

  ResultScheduleDetailsList({
    required this.masterdat,
  });

  factory ResultScheduleDetailsList.fromJson(Map<String, dynamic> json) =>
      ResultScheduleDetailsList(
        masterdat: List<ResScheduleDetails>.from(
            json["masterdat"].map((x) => ResScheduleDetails.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "masterdat": List<dynamic>.from(masterdat.map((x) => x.toJson())),
      };
}



class ResScheduleDetails {
  String? id;
  String? type;
  String? name;
  String? date;
  String? year;
  String? description;
  String? tamilInfo;

  ResScheduleDetails({
    this.id,
    this.type,
    this.name,
    this.date,
    this.year,
    this.description,
    this.tamilInfo,
  });

  factory ResScheduleDetails.fromJson(Map<String, dynamic> json) =>
      ResScheduleDetails(
        id: formatResponseData(json["id"].toString()),
        type: formatResponseData(json["type"].toString()),
        name: formatResponseData(json["name"].toString()),
        date: formatResponseData(json["date"].toString()),
        year: formatResponseData(json["year"].toString()),
        description: formatResponseData(json["description"].toString()),
        tamilInfo: formatResponseData(json["tamil_info"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "name": name,
        "date": date,
        "year": year,
        "description": description,
        "tamil_info": tamilInfo,
      };
}
