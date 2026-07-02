import 'dart:ui';

class ModelVirathaDhinamList {
  List<ModelVirathaDhinam> pradosham;
  List<ModelVirathaDhinam> ammavasai;
  List<ModelVirathaDhinam> sivarathri;
  List<ModelVirathaDhinam> sashti;
  List<ModelVirathaDhinam> astami;
  List<ModelVirathaDhinam> navami;
  List<ModelVirathaDhinam> dhasami;
  List<ModelVirathaDhinam> ekadhasi;
  List<ModelVirathaDhinam> chathurthi;
  List<ModelVirathaDhinam> pournami;
  List<ModelVirathaDhinam> kiruthigai;

  ModelVirathaDhinamList({
    required this.pradosham,
    required this.ammavasai,
    required this.sivarathri,
    required this.sashti,
    required this.astami,
    required this.navami,
    required this.dhasami,
    required this.ekadhasi,
    required this.chathurthi,
    required this.pournami,
    required this.kiruthigai,
  });

  factory ModelVirathaDhinamList.fromJson(Map<String, dynamic> json) =>
      ModelVirathaDhinamList(
        pradosham: List<ModelVirathaDhinam>.from(
            json["Pradosham"].map((x) => ModelVirathaDhinam.fromJson(x))),
        ammavasai: List<ModelVirathaDhinam>.from(
            json["Ammavasai"].map((x) => ModelVirathaDhinam.fromJson(x))),
        sivarathri: List<ModelVirathaDhinam>.from(
            json["Sivarathri"].map((x) => ModelVirathaDhinam.fromJson(x))),
        sashti: List<ModelVirathaDhinam>.from(
            json["Sashti"].map((x) => ModelVirathaDhinam.fromJson(x))),
        astami: List<ModelVirathaDhinam>.from(
            json["Astami"].map((x) => ModelVirathaDhinam.fromJson(x))),
        navami: List<ModelVirathaDhinam>.from(
            json["Navami"].map((x) => ModelVirathaDhinam.fromJson(x))),
        dhasami: List<ModelVirathaDhinam>.from(
            json["Dhasami"].map((x) => ModelVirathaDhinam.fromJson(x))),
        ekadhasi: List<ModelVirathaDhinam>.from(
            json["Ekadhasi"].map((x) => ModelVirathaDhinam.fromJson(x))),
        chathurthi: List<ModelVirathaDhinam>.from(
            json["Chathurthi"].map((x) => ModelVirathaDhinam.fromJson(x))),
        pournami: List<ModelVirathaDhinam>.from(
            json["Pournami"].map((x) => ModelVirathaDhinam.fromJson(x))),
        kiruthigai: List<ModelVirathaDhinam>.from(
            json["Kiruthigai"].map((x) => ModelVirathaDhinam.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "Pradosham": List<dynamic>.from(pradosham.map((x) => x.toJson())),
        "Ammavasai": List<dynamic>.from(ammavasai.map((x) => x.toJson())),
        "Sivarathri": List<dynamic>.from(sivarathri.map((x) => x.toJson())),
        "Sashti": List<dynamic>.from(sashti.map((x) => x.toJson())),
        "Astami": List<dynamic>.from(astami.map((x) => x.toJson())),
        "Navami": List<dynamic>.from(navami.map((x) => x.toJson())),
        "Dhasami": List<dynamic>.from(dhasami.map((x) => x.toJson())),
        "Ekadhasi": List<dynamic>.from(ekadhasi.map((x) => x.toJson())),
        "Chathurthi": List<dynamic>.from(chathurthi.map((x) => x.toJson())),
        "Pournami": List<dynamic>.from(pournami.map((x) => x.toJson())),
        "Kiruthigai": List<dynamic>.from(kiruthigai.map((x) => x.toJson())),
      };
}

class ModelVirathaDhinam {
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
  String engDayName;
  String tamDayName;

  ModelVirathaDhinam({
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
    required this.engDayName,
    required this.tamDayName,
  });

  factory ModelVirathaDhinam.fromJson(Map<String, dynamic> json) =>
      ModelVirathaDhinam(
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
        "EngDayName": engDayName,
        "TamDayName": tamDayName,
      };
}

class ModelVirathaDhinamFormatList {
  String monthTitle;
  Color borderColor;
  Color labelColor;
  bool isExpand;
  List<ModelVirathaDhinam> data;

  ModelVirathaDhinamFormatList({
    required this.monthTitle,
    required this.borderColor,
    required this.labelColor,
    required this.isExpand,
    required this.data,
  });

  factory ModelVirathaDhinamFormatList.fromJson(Map<String, dynamic> json) =>
      ModelVirathaDhinamFormatList(
        monthTitle: json["month_title"],
        borderColor: json["border_color"],
        labelColor: json["label_color"],
        isExpand: json["is_expand"],
        data: List<ModelVirathaDhinam>.from(
            json["data"].map((x) => ModelVirathaDhinam.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "is_expand": isExpand,
        "border_color": borderColor,
        "label_color": labelColor,
        "month_title": monthTitle,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}
