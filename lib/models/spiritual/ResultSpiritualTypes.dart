import 'package:makkalcalendar/core/utils/Support.dart';

class ResultSpiritualTypesList {
  List<ResSpiritualTypes> masterdat;

  ResultSpiritualTypesList({
    required this.masterdat,
  });

  factory ResultSpiritualTypesList.fromJson(Map<String, dynamic> json) =>
      ResultSpiritualTypesList(
        masterdat: List<ResSpiritualTypes>.from(
            json["masterdat"].map((x) => ResSpiritualTypes.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "masterdat": List<dynamic>.from(masterdat.map((x) => x.toJson())),
      };
}

class ResSpiritualTypes {
  String? id;
  String? type;
  String? tamilname;
  String? description;

  ResSpiritualTypes({
    this.id,
    this.type,
    this.tamilname,
    this.description,
  });

  factory ResSpiritualTypes.fromJson(Map<String, dynamic> json) =>
      ResSpiritualTypes(
        id: formatResponseData(json["id"].toString()),
        type: formatResponseData(json["type"].toString()),
        tamilname: formatResponseData(json["tamilname"].toString()),
        description: formatResponseData(json["description"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "tamilname": tamilname,
        "description": description,
      };
}
