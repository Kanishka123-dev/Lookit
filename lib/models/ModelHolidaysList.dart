import 'dart:ui';

class ModelHolidaysList {
  List<ModelHolidays> govtHolidays;
  List<ModelHolidays> hinduFestivals;
  List<ModelHolidays> christian;
  List<ModelHolidays> muslim;
  List<ModelHolidays> tamilFestivals;
  List<ModelHolidays> bankHolidays;
  List<ModelHolidays> nationalHoliday;
  List<ModelHolidays> muhuratham;

  ModelHolidaysList({
    required this.govtHolidays,
    required this.hinduFestivals,
    required this.christian,
    required this.muslim,
    required this.tamilFestivals,
    required this.bankHolidays,
    required this.nationalHoliday,
    required this.muhuratham,
  });

  factory ModelHolidaysList.fromJson(Map<String, dynamic> json) =>
      ModelHolidaysList(
        govtHolidays: List<ModelHolidays>.from(
            json["GovtHolidays"].map((x) => ModelHolidays.fromJson(x))),
        hinduFestivals: List<ModelHolidays>.from(
            json["HinduFestivals"].map((x) => ModelHolidays.fromJson(x))),
        christian: List<ModelHolidays>.from(
            json["Christian"].map((x) => ModelHolidays.fromJson(x))),
        muslim: List<ModelHolidays>.from(
            json["Muslim"].map((x) => ModelHolidays.fromJson(x))),
        tamilFestivals: List<ModelHolidays>.from(
            json["TamilFestivals"].map((x) => ModelHolidays.fromJson(x))),
        bankHolidays: List<ModelHolidays>.from(
            json["BankHolidays"].map((x) => ModelHolidays.fromJson(x))),
        nationalHoliday: List<ModelHolidays>.from(
            json["NationalHoliday"].map((x) => ModelHolidays.fromJson(x))),
        muhuratham: List<ModelHolidays>.from(
            json["Muhuratham"].map((x) => ModelHolidays.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "GovtHolidays": List<dynamic>.from(govtHolidays.map((x) => x.toJson())),
        "HinduFestivals":
            List<dynamic>.from(hinduFestivals.map((x) => x.toJson())),
        "Christian": List<dynamic>.from(christian.map((x) => x.toJson())),
        "Muslim": List<dynamic>.from(muslim.map((x) => x.toJson())),
        "TamilFestivals":
            List<dynamic>.from(tamilFestivals.map((x) => x.toJson())),
        "BankHolidays": List<dynamic>.from(bankHolidays.map((x) => x.toJson())),
        "NationalHoliday":
            List<dynamic>.from(nationalHoliday.map((x) => x.toJson())),
        "Muhuratham": List<dynamic>.from(muhuratham.map((x) => x.toJson())),
      };
}

class ModelHolidays {
  int id;
  String engmonth;
  String tamiltranslation;
  String tamilMonth;
  String tamilDay;
  String englishDay;
  String engDayName;
  String tamilDayName;
  String mysqlDateFormat;
  String description;
  String religionType;
  String muhurtham;
  String vaalarpirai;
  String type;

  ModelHolidays({
    required this.id,
    required this.engmonth,
    required this.tamiltranslation,
    required this.tamilMonth,
    required this.tamilDay,
    required this.englishDay,
    required this.engDayName,
    required this.tamilDayName,
    required this.mysqlDateFormat,
    required this.description,
    required this.religionType,
    required this.muhurtham,
    required this.vaalarpirai,
    required this.type,
  });

  factory ModelHolidays.fromJson(Map<String, dynamic> json) => ModelHolidays(
        id: json["id"],
        engmonth: json["Engmonth"],
        tamiltranslation: json["Tamiltranslation"],
        tamilMonth: json["TamilMonth"],
        tamilDay: json["TamilDay"],
        englishDay: json["EnglishDay"],
        engDayName: json["EngDayName"],
        tamilDayName: json["TamilDayName"],
        mysqlDateFormat: json["MysqlDateFormat"],
        description: json["Description"],
        religionType: json["ReligionType"],
        muhurtham: json["Muhurtham"],
        vaalarpirai: json["Vaalarpirai"],
        type: json["Type"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "Engmonth": engmonth,
        "Tamiltranslation": tamiltranslation,
        "TamilMonth": tamilMonth,
        "TamilDay": tamilDay,
        "EnglishDay": englishDay,
        "EngDayName": engDayName,
        "TamilDayName": tamilDayName,
        "MysqlDateFormat": mysqlDateFormat,
        "Description": description,
        "ReligionType": religionType,
        "Muhurtham": muhurtham,
        "Vaalarpirai": vaalarpirai,
        "Type": type,
      };
}

class ModelHolidaysFormatList {
  String monthTitle;
  Color borderColor;
  Color labelColor;
  bool isExpand;
  List<ModelHolidays> data;

  ModelHolidaysFormatList({
    required this.monthTitle,
    required this.borderColor,
    required this.labelColor,
    required this.isExpand,
    required this.data,
  });

  factory ModelHolidaysFormatList.fromJson(Map<String, dynamic> json) =>
      ModelHolidaysFormatList(
        monthTitle: json["month_title"],
        borderColor: json["border_color"],
        labelColor: json["label_color"],
        isExpand: json["is_expand"],
        data: List<ModelHolidays>.from(
            json["data"].map((x) => ModelHolidays.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "is_expand": isExpand,
        "border_color": borderColor,
        "label_color": labelColor,
        "month_title": monthTitle,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}
