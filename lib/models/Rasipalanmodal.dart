import 'package:makkalcalendar/core/utils/Support.dart';

class Rasipalandata {
  String? date;
  String? duration;
  String? status;
  List<Rasiid>? data;

  Rasipalandata({
    this.date,
    this.duration,
    this.status,
    this.data,
  });

  factory Rasipalandata.fromJson(Map<String, dynamic> json) => Rasipalandata(
        date: json["date"],
        duration: json["duration"],
        status: json["status"],
        data: List<Rasiid>.from(json["data"].map((x) => Rasiid.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "date": date,
        "duration": duration,
        "status": status,
        "data": List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Rasiid {
  String? rasiId;
  String? name;
  String? summary;
  String? luckyNumbers;
  String? imageUrl;
  String? luckyDr;
  String? luckyColor;

  Rasiid({
    this.rasiId,
    this.name,
    this.summary,
    this.luckyNumbers,
    this.imageUrl,
    this.luckyDr,
    this.luckyColor,
  });

  factory Rasiid.fromJson(Map<String, dynamic> json) => Rasiid(
        rasiId: formatResponseData(json["rasiId"].toString()),
        name: formatResponseData(json["name"].toString()),
        summary: formatResponseData(json["summary"].toString()),
        luckyNumbers: formatResponseData(json["luckyNumbers"].toString()),
        imageUrl: formatResponseData(json["imageUrl"].toString()),
        luckyDr: formatResponseData(json["lucky_dr"].toString()),
        luckyColor: formatResponseData(json["lucky_color"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "rasiId": rasiId,
        "name": name,
        "summary": summary,
        "luckyNumbers": luckyNumbers,
        "imageUrl": imageUrl,
        "lucky_dr": luckyDr,
        "lucky_color": luckyColor,
      };
}
