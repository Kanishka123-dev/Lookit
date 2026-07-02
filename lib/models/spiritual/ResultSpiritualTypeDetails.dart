import 'package:makkalcalendar/core/utils/Support.dart';

class ResultSpiritualTypeDetailsList {
  List<ResSpiritualTypeDetails> masterdat;

  ResultSpiritualTypeDetailsList({
    required this.masterdat,
  });

  factory ResultSpiritualTypeDetailsList.fromJson(Map<String, dynamic> json) =>
      ResultSpiritualTypeDetailsList(
        masterdat: List<ResSpiritualTypeDetails>.from(
            json["masterdat"].map((x) => ResSpiritualTypeDetails.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "masterdat": List<dynamic>.from(masterdat.map((x) => x.toJson())),
      };
}


class ResSpiritualTypeDetails {
  String? id;
  String? name;
  String? description;
  String? status;
  String? type;

  ResSpiritualTypeDetails({
    this.id,
    this.name,
    this.description,
    this.status,
    this.type,
  });

  factory ResSpiritualTypeDetails.fromJson(Map<String, dynamic> json) =>
      ResSpiritualTypeDetails(
        id: formatResponseData(json["id"].toString()),
        name: formatResponseData(json["name"].toString()),
        description: formatResponseData(json["description"].toString()),
        status: formatResponseData(json["status"].toString()),
        type: formatResponseData(json["type"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "status": status,
        "type": type,
      };
}
