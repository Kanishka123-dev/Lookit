import 'dart:ui';

class IyyapanSpecialList {
    List<SpecialDay> specialDays;
    List<Step18> steps;
    String saranamDesc;
    List<Sixhome> sixhomes;
    List<Harivarsanam> harivarsanam;
    List<Saranamlist> saranamlist;
    List<Schedule> schedule;

    IyyapanSpecialList({
        required this.specialDays,
        required this.steps,
        required this.saranamDesc,
        required this.sixhomes,
        required this.harivarsanam,
        required this.saranamlist,
        required this.schedule,
    });

    factory IyyapanSpecialList.fromJson(Map<String, dynamic> json) => IyyapanSpecialList(
        specialDays: List<SpecialDay>.from(json["specialDays"].map((x) => SpecialDay.fromJson(x))),
        steps: List<Step18>.from(json["steps"].map((x) => Step18.fromJson(x))),
        saranamDesc: json["saranamDesc"],
        sixhomes: List<Sixhome>.from(json["sixhomes"].map((x) => Sixhome.fromJson(x))),
        harivarsanam: List<Harivarsanam>.from(json["harivarsanam"].map((x) => Harivarsanam.fromJson(x))),
        saranamlist: List<Saranamlist>.from(json["saranamlist"].map((x) => Saranamlist.fromJson(x))),
        schedule: List<Schedule>.from(json["schedule"].map((x) => Schedule.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "specialDays": List<dynamic>.from(specialDays.map((x) => x.toJson())),
        "steps": List<dynamic>.from(steps.map((x) => x.toJson())),
        "saranamDesc": saranamDesc,
        "sixhomes": List<dynamic>.from(sixhomes.map((x) => x.toJson())),
        "harivarsanam": List<dynamic>.from(harivarsanam.map((x) => x.toJson())),
        "saranamlist": List<dynamic>.from(saranamlist.map((x) => x.toJson())),
        "schedule": List<dynamic>.from(schedule.map((x) => x.toJson())),
    };
}

class Harivarsanam {
    String item;
    String description;

    Harivarsanam({
        required this.item,
        required this.description,
    });

    factory Harivarsanam.fromJson(Map<String, dynamic> json) => Harivarsanam(
        item: json["item"],
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "item": item,
        "description": description,
    };
}

class Saranamlist {
    String description;

    Saranamlist({
        required this.description,
    });

    factory Saranamlist.fromJson(Map<String, dynamic> json) => Saranamlist(
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "description": description,
    };
}

class Schedule {
    int id;
    String date;
    List<Datum> data;

    Schedule({
        required this.id,
        required this.date,
        required this.data,
    });

    factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
        id: json["id"],
        date: json["date"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "date": date,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class Datum {
    int id;
    String date;
    String pujas;
    String timing;

    Datum({
        required this.id,
        required this.date,
        required this.pujas,
        required this.timing,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        date: json["Date"],
        pujas: json["pujas"],
        timing: json["Timing"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "Date": date,
        "pujas": pujas,
        "Timing": timing,
    };
}

class Sixhome {
    String id;
    String item;
    String description;

    Sixhome({
        required this.id,
        required this.item,
        required this.description,
    });

    factory Sixhome.fromJson(Map<String, dynamic> json) => Sixhome(
        id: json["id"],
        item: json["item"],
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "item": item,
        "description": description,
    };
}

class SpecialDay {
    String id;
    String description;
    String date;
    String dateclose;

    SpecialDay({
        required this.id,
        required this.description,
        required this.date,
        required this.dateclose,
    });

    factory SpecialDay.fromJson(Map<String, dynamic> json) => SpecialDay(
        id: json["id"],
        description: json["description"],
        date: json["date"],
        dateclose: json["dateclose"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "description": description,
        "date": date,
        "dateclose": dateclose,
    };
}

class Step18 {
    String id;
    String description;
    String god;

    Step18({
        required this.id,
        required this.description,
        required this.god,
    });

    factory Step18.fromJson(Map<String, dynamic> json) => Step18(
        id: json["id"],
        description: json["description"],
        god: json["God"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "description": description,
        "God": god,
    };
}



class ModelScheduleFormatList {
    String monthTitle;
    Color borderColor;
    Color labelColor;
    bool isExpand;
    List<Schedule> data;

    ModelScheduleFormatList({
        required this.monthTitle,
        required this.borderColor,
        required this.labelColor,
        required this.isExpand,
        required this.data,
    });

    factory ModelScheduleFormatList.fromJson(Map<String, dynamic> json) =>
        ModelScheduleFormatList(
            monthTitle: json["month_title"],
            borderColor: json["border_color"],
            labelColor: json["label_color"],
            isExpand: json["is_expand"],
            data: List<Schedule>.from(
                json["data"].map((x) => Schedule.fromJson(x))),
        );

    Map<String, dynamic> toJson() => {
        "is_expand": isExpand,
        "border_color": borderColor,
        "label_color": labelColor,
        "month_title": monthTitle,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}




class ModelSpecialDayFormatList {
    String monthTitle;
    Color borderColor;
    Color labelColor;
    bool isExpand;
    List<SpecialDay> data;

    ModelSpecialDayFormatList({
        required this.monthTitle,
        required this.borderColor,
        required this.labelColor,
        required this.isExpand,
        required this.data,
    });

    factory ModelSpecialDayFormatList.fromJson(Map<String, dynamic> json) =>
        ModelSpecialDayFormatList(
            monthTitle: json["month_title"],
            borderColor: json["border_color"],
            labelColor: json["label_color"],
            isExpand: json["is_expand"],
            data: List<SpecialDay>.from(
                json["data"].map((x) => SpecialDay.fromJson(x))),
        );

    Map<String, dynamic> toJson() => {
        "is_expand": isExpand,
        "border_color": borderColor,
        "label_color": labelColor,
        "month_title": monthTitle,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}