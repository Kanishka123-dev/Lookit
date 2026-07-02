class ModelChandrastamam {
  List<ChandrastamamRasi> chandrastamamRasi;
  List<ChandrastamamNak> chandrastamamNak;

  ModelChandrastamam({
    required this.chandrastamamRasi,
    required this.chandrastamamNak,
  });

  factory ModelChandrastamam.fromJson(Map<String, dynamic> json) => ModelChandrastamam(
    chandrastamamRasi: List<ChandrastamamRasi>.from(json["ChandrastamamRasi"].map((x) => ChandrastamamRasi.fromJson(x))),
    chandrastamamNak: List<ChandrastamamNak>.from(json["ChandrastamamNak"].map((x) => ChandrastamamNak.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "ChandrastamamRasi": List<dynamic>.from(chandrastamamRasi.map((x) => x.toJson())),
    "ChandrastamamNak": List<dynamic>.from(chandrastamamNak.map((x) => x.toJson())),
  };
}

class ChandrastamamNak {
  int id;
  String starName;
  String month;
  String year;
  String days;
  int monthNo;
  String engStarName;
  String engMonthName;

  ChandrastamamNak({
    required this.id,
    required this.starName,
    required this.month,
    required this.year,
    required this.days,
    required this.monthNo,
    required this.engStarName,
    required this.engMonthName,
  });

  factory ChandrastamamNak.fromJson(Map<String, dynamic> json) => ChandrastamamNak(
    id: json["id"],
    starName: json["star_name"],
    month: json["month"],
    year: json["year"],
    days: json["days"],
    monthNo: json["month_no"],
    engStarName: json["eng_star_name"],
    engMonthName: json["eng_month_name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "star_name": starName,
    "month": month,
    "year": year,
    "days": days,
    "month_no": monthNo,
    "eng_star_name": engStarName,
    "eng_month_name": engMonthName,
  };
}


class ChandrastamamRasi {
  int id;
  String rashiName;
  String month;
  String year;
  String startDate;
  String startTime;
  String endDate;
  String endTime;
  String correctDateStart;
  String correctDateEnd;

  ChandrastamamRasi({
    required this.id,
    required this.rashiName,
    required this.month,
    required this.year,
    required this.startDate,
    required this.startTime,
    required this.endDate,
    required this.endTime,
    required this.correctDateStart,
    required this.correctDateEnd,
  });

  factory ChandrastamamRasi.fromJson(Map<String, dynamic> json) => ChandrastamamRasi(
    id: json["id"],
    rashiName:  json["rashi_name"],
    month: json["month"],
    year: json["year"],
    startDate: json["start_date"],
    startTime: json["start_time"],
    endDate: json["end_date"],
    endTime: json["end_time"],
    correctDateStart: json["correct_date_start"],
    correctDateEnd:json["correct_date_end"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "rashi_name": rashiName,
    "month": month,
    "year": year,
    "start_date": startDate,
    "start_time": startTime,
    "end_date": endDate,
    "end_time": endTime,
    "correct_date_start": correctDateStart,
    "correct_date_end": correctDateEnd,
  };
}