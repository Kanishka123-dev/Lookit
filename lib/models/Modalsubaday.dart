import 'dart:convert';

import 'package:flutter/material.dart';

Modalsubathinam ModalsubathinamFromJson(String str) =>
    Modalsubathinam.fromJson(json.decode(str));

String ModalsubathinamToJson(Modalsubathinam data) =>
    json.encode(data.toJson());

class Modalsubathinam {
  List<GrihaPravesh> marriagedays;
  List<GrihaPravesh> vasthunal;
  List<GrihaPravesh> grihaPravesh;
  List<GrihaPravesh> vehiclePurchase;
  List<GrihaPravesh> propertyPurchase;

  Modalsubathinam({
    required this.marriagedays,
    required this.vasthunal,
    required this.grihaPravesh,
    required this.vehiclePurchase,
    required this.propertyPurchase,
  });

  factory Modalsubathinam.fromJson(Map<String, dynamic> json) =>
      Modalsubathinam(
        marriagedays: List<GrihaPravesh>.from(
            json["marriagedays"].map((x) => GrihaPravesh.fromJson(x))),
        vasthunal: List<GrihaPravesh>.from(
            json["vastunal"].map((x) => GrihaPravesh.fromJson(x))),
        grihaPravesh: List<GrihaPravesh>.from(
            json["GrihaPravesh"].map((x) => GrihaPravesh.fromJson(x))),
        vehiclePurchase: List<GrihaPravesh>.from(
            json["VehiclePurchase"].map((x) => GrihaPravesh.fromJson(x))),
        propertyPurchase: List<GrihaPravesh>.from(
            json["PropertyPurchase"].map((x) => GrihaPravesh.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "marriagedays": List<dynamic>.from(marriagedays.map((x) => x.toJson())),
        "vasthunal": List<dynamic>.from(grihaPravesh.map((x) => x.toJson())),
        "GrihaPravesh": List<dynamic>.from(grihaPravesh.map((x) => x.toJson())),
        "VehiclePurchase":
            List<dynamic>.from(vehiclePurchase.map((x) => x.toJson())),
        "PropertyPurchase":
            List<dynamic>.from(propertyPurchase.map((x) => x.toJson())),
      };
}

class GrihaPravesh {
  int id;
  String type;
  String description;
  String monthTranslation;
  String engMonth;
  String tamilMonth;
  String dBdateformat;
  String engDay;
  String tamilDay;
  String timing;
  String tithi;
  String nakshatra;
  String engDayName;
  String tamDayName;

  GrihaPravesh({
    required this.id,
    required this.type,
    required this.description,
    required this.monthTranslation,
    required this.engMonth,
    required this.tamilMonth,
    required this.dBdateformat,
    required this.engDay,
    required this.tamilDay,
    required this.timing,
    required this.tithi,
    required this.nakshatra,
    required this.engDayName,
    required this.tamDayName,
  });

  factory GrihaPravesh.fromJson(Map<String, dynamic> json) => GrihaPravesh(
        id: json["id"],
        type: json["Type"],
        description: json["Description"],
        monthTranslation: json["MonthTranslation"],
        engMonth: json["EngMonth"],
        tamilMonth: json["TamilMonth"],
        dBdateformat: json["DBdateformat"],
        engDay: json["EngDay"],
        tamilDay: json["TamilDay"],
        timing: json["Timing"],
        tithi: json["Tithi"],
        nakshatra: json["Nakshatra"],
        engDayName: json["EngDayName"],
        tamDayName: json["TamDayName"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "Type": type,
        "Description": description,
        "MonthTranslation": monthTranslation,
        "EngMonth": engMonth,
        "TamilMonth": tamilMonth,
        "DBdateformat": dBdateformat,
        "EngDay": engDay,
        "TamilDay": tamilDay,
        "Timing": timing,
        "Tithi": tithi,
        "Nakshatra": nakshatra,
        "EngDayName": engDayName,
        "TamDayName": tamDayName,
      };
}

class ModelsubadayFormatList {
  String monthTitle;
  Color borderColor;
  Color labelColor;
  bool isExpand;
  List<GrihaPravesh> data;

  ModelsubadayFormatList({
    required this.monthTitle,
    required this.borderColor,
    required this.labelColor,
    required this.isExpand,
    required this.data,
  });

  factory ModelsubadayFormatList.fromJson(Map<String, dynamic> json) =>
      ModelsubadayFormatList(
        monthTitle: json["month_title"],
        borderColor: json["border_color"],
        labelColor: json["label_color"],
        isExpand: json["is_expand"],
        data: List<GrihaPravesh>.from(
            json["data"].map((x) => GrihaPravesh.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "is_expand": isExpand,
        "border_color": borderColor,
        "label_color": labelColor,
        "month_title": monthTitle,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}
