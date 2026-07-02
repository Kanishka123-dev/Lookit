class MathraModelList {
    List<Planetsmantra> planetsmantra;

    MathraModelList({
        required this.planetsmantra,
    });

    factory MathraModelList.fromJson(Map<String, dynamic> json) => MathraModelList(
        planetsmantra: List<Planetsmantra>.from(json["planetsmantra"].map((x) => Planetsmantra.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "planetsmantra": List<dynamic>.from(planetsmantra.map((x) => x.toJson())),
    };
}

class Planetsmantra {
    String planet;
    String god;
    String day;
    String moolamantra;
    String sosthiram;
    String sosthiramtamil;
    String gayathrimantra;

    Planetsmantra({
        required this.planet,
        required this.god,
        required this.day,
        required this.moolamantra,
        required this.sosthiram,
        required this.sosthiramtamil,
        required this.gayathrimantra,
    });

    factory Planetsmantra.fromJson(Map<String, dynamic> json) => Planetsmantra(
        planet: json["planet"],
        god: json["god"],
        day: json["day"],
        moolamantra: json["moolamantra"],
        sosthiram: json["sosthiram"],
        sosthiramtamil: json["sosthiramtamil"],
        gayathrimantra: json["gayathrimantra"],
    );

    Map<String, dynamic> toJson() => {
        "planet": planet,
        "god": god,
        "day": day,
        "moolamantra": moolamantra,
        "sosthiram": sosthiram,
        "sosthiramtamil": sosthiramtamil,
        "gayathrimantra": gayathrimantra,
    };
}
