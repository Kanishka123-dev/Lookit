class OfflineMonthModel {
  List<ViradhamDay> viradhamDays;
  List<FestivalInfo> festivalInfo;
  String mughurthamDays;
  List<GovtHoliday> mughurtamInfo;
  List<GovtHoliday> govtHolidays;
  List<GovtHoliday> tamilFestivals;
  List<GovtHoliday> hinduFestivals;

  OfflineMonthModel({
    required this.viradhamDays,
    required this.festivalInfo,
    required this.mughurthamDays,
    required this.mughurtamInfo,
    required this.govtHolidays,
    required this.tamilFestivals,
    required this.hinduFestivals,
  });

  factory OfflineMonthModel.fromJson(Map<String, dynamic> json) => OfflineMonthModel(
    viradhamDays: List<ViradhamDay>.from(json["viradhamDays"].map((x) => ViradhamDay.fromJson(x))),
    festivalInfo: List<FestivalInfo>.from(json["festivalInfo"].map((x) => FestivalInfo.fromJson(x))),
    mughurthamDays: json["mughurthamDays"],
    mughurtamInfo: List<GovtHoliday>.from(json["mughurtamInfo"].map((x) => GovtHoliday.fromJson(x))),
    govtHolidays: List<GovtHoliday>.from(json["govtHolidays"].map((x) => GovtHoliday.fromJson(x))),
    tamilFestivals: List<GovtHoliday>.from(json["tamilFestivals"].map((x) => GovtHoliday.fromJson(x))),
    hinduFestivals: List<GovtHoliday>.from(json["hinduFestivals"].map((x) => GovtHoliday.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "viradhamDays": List<dynamic>.from(viradhamDays.map((x) => x.toJson())),
    "festivalInfo": List<dynamic>.from(festivalInfo.map((x) => x.toJson())),
    "mughurthamDays": mughurthamDays,
    "mughurtamInfo": List<dynamic>.from(mughurtamInfo.map((x) => x.toJson())),
    "govtHolidays": List<dynamic>.from(govtHolidays.map((x) => x.toJson())),
    "tamilFestivals": List<dynamic>.from(tamilFestivals.map((x) => x.toJson())),
    "hinduFestivals": List<dynamic>.from(hinduFestivals.map((x) => x.toJson())),
  };
}

class FestivalInfo {
  String id;
  String festivalName;
  String month;
  String year;
  String festivalDate;
  String tamilDate;
  String engDate;
  String engDay;
  String tamilMonth;

  FestivalInfo({
    required this.id,
    required this.festivalName,
    required this.month,
    required this.year,
    required this.festivalDate,
    required this.tamilDate,
    required this.engDate,
    required this.engDay,
    required this.tamilMonth,
  });

  factory FestivalInfo.fromJson(Map<String, dynamic> json) => FestivalInfo(
    id: (json["ID"] == null)?"0":json["ID"].toString(),
    festivalName: json["festival_name"].toString(),
    month: json["month"].toString(),
    year: json["year"].toString(),
    festivalDate: json["festival_date"].toString(),
    tamilDate: json["tamil_date"].toString(),
    engDate: json["Eng_date"].toString(),
    engDay: json["Eng_day"].toString(),
    tamilMonth: json["tamil_month"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "festival_name": festivalName,
    "month": month,
    "year": year,
    "festival_date": festivalDate,
    "tamil_date": tamilDate,
    "Eng_date": engDate,
    "Eng_day": engDay,
    "tamil_month": tamilMonth,
  };
}

class GovtHoliday {
  String id;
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

  GovtHoliday({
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

  factory GovtHoliday.fromJson(Map<String, dynamic> json) => GovtHoliday(
    id: json["id"].toString(),
    engmonth: json["Engmonth"].toString(),
    tamiltranslation: json["Tamiltranslation"].toString(),
    tamilMonth: json["TamilMonth"].toString(),
    tamilDay: json["TamilDay"].toString(),
    englishDay: json["EnglishDay"].toString(),
    engDayName: json["EngDayName"].toString(),
    tamilDayName: json["TamilDayName"].toString(),
    mysqlDateFormat: json["MysqlDateFormat"].toString(),
    description: json["Description"].toString(),
    religionType: json["ReligionType"].toString(),
    muhurtham: json["Muhurtham"].toString(),
    vaalarpirai: json["Vaalarpirai"].toString(),
    type: json["Type"].toString(),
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


class ViradhamDay {
  String id;
  String dayNo;
  String dayName;
  String year;
  String monthName;
  String religiontype;
  String tamilDay;
  String imgName;
  String tamilEngText;
  String tamilText;
  String engText;

  ViradhamDay({
    required this.id,
    required this.dayNo,
    required this.dayName,
    required this.year,
    required this.monthName,
    required this.religiontype,
    required this.tamilDay,
    required this.imgName,
    required this.tamilEngText,
    required this.tamilText,
    required this.engText,
  });

  factory ViradhamDay.fromJson(Map<String, dynamic> json) => ViradhamDay(
    id: json["id"].toString(),
    dayNo: json["day_no"].toString(),
    dayName: json["day_name"].toString(),
    year: json["year"].toString(),
    monthName: json["month_name"].toString(),
    religiontype: json["religiontype"].toString(),
    tamilDay: json["tamil_day"].toString(),
    imgName: json["ImgName"].toString(),
    tamilEngText: json["TamilEngText"].toString(),
    tamilText: json["TamilText"].toString(),
    engText: json["EngText"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "day_no": dayNo,
    "day_name": dayName,
    "year": year,
    "month_name": monthName,
    "religiontype": religiontype,
    "tamil_day": tamilDay,
    "ImgName": imgName,
    "TamilEngText": tamilEngText,
    "TamilText": tamilText,
    "EngText": engText,
  };
}
