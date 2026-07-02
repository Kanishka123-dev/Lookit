import 'dart:ui';

class OfflineViradhamFestivalModel {
  List<ReligionFestivalData>? religionFestival;
  List<SpecialDaysData>? specialDays;
  List<HolidaysData>? holidays;
  List<SpecialDaysData>? birthdays;

  OfflineViradhamFestivalModel(
      {this.religionFestival, this.specialDays, this.holidays, this.birthdays});

  OfflineViradhamFestivalModel.fromJson(Map<String, dynamic> json) {
    if (json['ReligionFestival'] != null) {
      religionFestival = <ReligionFestivalData>[];
      json['ReligionFestival'].forEach((v) {
        religionFestival!.add( ReligionFestivalData.fromJson(v));
      });
    }
    if (json['specialDays'] != null) {
      specialDays = <SpecialDaysData>[];
      json['specialDays'].forEach((v) {
        specialDays!.add( SpecialDaysData.fromJson(v));
      });
    }
    if (json['holidays'] != null) {
      holidays = <HolidaysData>[];
      json['holidays'].forEach((v) {
        holidays!.add( HolidaysData.fromJson(v));
      });
    }
    if (json['birthdays'] != null) {
      birthdays = <SpecialDaysData>[];
      json['birthdays'].forEach((v) {
        birthdays!.add( SpecialDaysData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data =  <String, dynamic>{};
    if (religionFestival != null) {
      data['ReligionFestival'] =
          religionFestival!.map((v) => v.toJson()).toList();
    }
    if (specialDays != null) {
      data['specialDays'] = specialDays!.map((v) => v.toJson()).toList();
    }
    if (holidays != null) {
      data['holidays'] = holidays!.map((v) => v.toJson()).toList();
    }
    if (birthdays != null) {
      data['birthdays'] = birthdays!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ReligionFestivalData {
  int? id;
  int? dayNo;
  String? dayName;
  int? year;
  String? monthName;
  String? religiontype;
  String? tamilDay;
  String? imgName;
  String? tamilEngText;
  String? tamilText;
  String? engText;

  ReligionFestivalData(
      {this.id,
      this.dayNo,
      this.dayName,
      this.year,
      this.monthName,
      this.religiontype,
      this.tamilDay,
      this.imgName,
      this.tamilEngText,
      this.tamilText,
      this.engText});

  ReligionFestivalData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    dayNo = json['day_no'];
    dayName = json['day_name'];
    year = json['year'];
    monthName = json['month_name'];
    religiontype = json['religiontype'];
    tamilDay = json['tamil_day'];
    imgName = json['ImgName'];
    tamilEngText = json['TamilEngText'];
    tamilText = json['TamilText'];
    engText = json['EngText'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data =  <String, dynamic>{};
    data['id'] = id;
    data['day_no'] = dayNo;
    data['day_name'] = dayName;
    data['year'] = year;
    data['month_name'] = monthName;
    data['religiontype'] = religiontype;
    data['tamil_day'] = tamilDay;
    data['ImgName'] = imgName;
    data['TamilEngText'] = tamilEngText;
    data['TamilText'] = tamilText;
    data['EngText'] = engText;
    return data;
  }
}

class SpecialDaysData {
  int? id;
  int? dayNo;
  String? month;
  String? dayName;
  String? type;
  String? tamilEngText;
  String? leaderName;
  String? leaderRole;

  SpecialDaysData(
      {this.id,
      this.dayNo,
      this.month,
      this.dayName,
      this.type,
      this.tamilEngText,
      this.leaderName,
      this.leaderRole});

  SpecialDaysData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    dayNo = json['day_no'];
    month = json['month'];
    dayName = json['day_name'];
    type = json['type'];
    tamilEngText = json['TamilEngText'];
    leaderName = json['LeaderName'];
    leaderRole = json['LeaderRole'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['day_no'] = dayNo;
    data['month'] = month;
    data['day_name'] = dayName;
    data['type'] = type;
    data['TamilEngText'] = tamilEngText;
    data['LeaderName'] = leaderName;
    data['LeaderRole'] = leaderRole;
    return data;
  }
}

class HolidaysData {
  int? id;
  String? holidayDate;
  String? type;
  String? year;
  String? holidayName;
  String? dateText;

  HolidaysData(
      {this.id,
      this.holidayDate,
      this.type,
      this.year,
      this.holidayName,
      this.dateText});

  HolidaysData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    holidayDate = json['holiday_date'];
    type = json['type'];
    year = json['year'];
    holidayName = json['holiday_name'];
    dateText = json['date_text'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['holiday_date'] = holidayDate;
    data['type'] = type;
    data['year'] = year;
    data['holiday_name'] = holidayName;
    data['date_text'] = dateText;
    return data;
  }
}


class ModelSpecialDaysFormatList {
  String monthTitle;
  Color borderColor;
  Color labelColor;
  bool isExpand;
  List<SpecialDaysData> data;

  ModelSpecialDaysFormatList({
    required this.monthTitle,
    required this.borderColor,
    required this.labelColor,
    required this.isExpand,
    required this.data,
  });

  factory ModelSpecialDaysFormatList.fromJson(Map<String, dynamic> json) =>
      ModelSpecialDaysFormatList(
        monthTitle: json["month_title"],
        borderColor: json["border_color"],
        labelColor: json["label_color"],
        isExpand: json["is_expand"],
        data: List<SpecialDaysData>.from(
            json["data"].map((x) => SpecialDaysData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "is_expand": isExpand,
    "border_color": borderColor,
    "label_color": labelColor,
    "month_title": monthTitle,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}
