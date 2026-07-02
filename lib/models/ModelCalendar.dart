class ModelCalendar {
  List<MonthElement> calendar;

  ModelCalendar({
    required this.calendar,
  });

  factory ModelCalendar.fromJson(Map<String, dynamic> json) => ModelCalendar(
        calendar: List<MonthElement>.from(
            json["cal"].map((x) => MonthElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "cal": List<dynamic>.from(calendar.map((x) => x.toJson())),
      };
}

class MonthElement {
  String month;
  String monthName;
  String monthNameTamil;
  List<DayElement> days;

  MonthElement({
    required this.month,
    required this.monthName,
    required this.monthNameTamil,
    required this.days,
  });

  factory MonthElement.fromJson(Map<String, dynamic> json) => MonthElement(
        month: json["month"],
        monthName: json["month_name"],
        monthNameTamil: json["month_name_tamil"],
        days: List<DayElement>.from(
            json["days"].map((x) => DayElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "month": month,
        "month_name": monthName,
        "month_name_tamil": monthNameTamil,
        "days": List<dynamic>.from(days.map((x) => x.toJson())),
      };
}

class DayElement {
  String? type;
  String date;
  String tamilDate;
  String tamilMonth;
  String day;
  String tamilDay;
  String govtholiday;
  String Emptyday;
  List<SpecialDay> specialDay;

  DayElement({
    required this.type,
    required this.date,
    required this.tamilDate,
    required this.tamilMonth,
    required this.day,
    required this.tamilDay,
    required this.govtholiday,
    required this.Emptyday,
    required this.specialDay,
  });

  factory DayElement.fromJson(Map<String, dynamic> json) => DayElement(
        type: json["type"],
        date: json["date"],
        tamilDate: json["tamil_date"],
        tamilMonth: json["tamilmonth"],
        day: json["day"],
        tamilDay: json["tamilday"],
        govtholiday: json["govtholiday"] ?? "No",
        Emptyday: json["Emptyday"] ?? "No",
        specialDay: json["special_day"] == null
            ? []
            : List<SpecialDay>.from(
                json["special_day"]!.map((x) => SpecialDay.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "date": date,
        "tamil_date": tamilDate,
        "tamilmonth": tamilMonth,
        "day": day,
        "tamilday": tamilDay,
        "govtholiday": govtholiday,
        "Emptyday": Emptyday,
        "special_day": List<dynamic>.from(specialDay!.map((x) => x.toJson())),
      };
}

class SpecialDay {
  String name;
  String icon;

  SpecialDay({required this.name, required this.icon});

  factory SpecialDay.fromJson(Map<String, dynamic> json) =>
      SpecialDay(name: json["name"], icon: json["icon"]);

  Map<String, dynamic> toJson() => {"name": name, "icon": icon};
}
