class Paritemplemodal {
  List<ChildBlessing> wealthParigaram;
  List<ChildBlessing> doshaRemovalParigaram;
  List<ChildBlessing> headProblemsParigaram;
  List<ChildBlessing> lifeProblemsParigaram;
  List<ChildBlessing> generalBlessing;
  List<ChildBlessing> moneyBlessing;
  List<ChildBlessing> jobBlessing;
  List<ChildBlessing> childBlessing;
  List<ChildBlessing> healthBlessing;

  Paritemplemodal({
    required this.wealthParigaram,
    required this.doshaRemovalParigaram,
    required this.headProblemsParigaram,
    required this.lifeProblemsParigaram,
    required this.generalBlessing,
    required this.moneyBlessing,
    required this.jobBlessing,
    required this.childBlessing,
    required this.healthBlessing,
  });

  factory Paritemplemodal.fromJson(Map<String, dynamic> json) =>
      Paritemplemodal(
        wealthParigaram: List<ChildBlessing>.from(
            json["wealth-parigaram"].map((x) => ChildBlessing.fromJson(x))),
        doshaRemovalParigaram: List<ChildBlessing>.from(
            json["dosha-removal-parigaram"]
                .map((x) => ChildBlessing.fromJson(x))),
        headProblemsParigaram: List<ChildBlessing>.from(
            json["head-problems-parigaram"]
                .map((x) => ChildBlessing.fromJson(x))),
        lifeProblemsParigaram: List<ChildBlessing>.from(
            json["life-problems-parigaram"]
                .map((x) => ChildBlessing.fromJson(x))),
        generalBlessing: List<ChildBlessing>.from(
            json["general-blessing"].map((x) => ChildBlessing.fromJson(x))),
        moneyBlessing: List<ChildBlessing>.from(
            json["money-blessing"].map((x) => ChildBlessing.fromJson(x))),
        jobBlessing: List<ChildBlessing>.from(
            json["job-blessing"].map((x) => ChildBlessing.fromJson(x))),
        childBlessing: List<ChildBlessing>.from(
            json["child-blessing"].map((x) => ChildBlessing.fromJson(x))),
        healthBlessing: List<ChildBlessing>.from(
            json["health-blessing"].map((x) => ChildBlessing.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "wealth-parigaram":
            List<dynamic>.from(wealthParigaram.map((x) => x.toJson())),
        "dosha-removal-parigaram":
            List<dynamic>.from(doshaRemovalParigaram.map((x) => x.toJson())),
        "head-problems-parigaram":
            List<dynamic>.from(headProblemsParigaram.map((x) => x.toJson())),
        "life-problems-parigaram":
            List<dynamic>.from(lifeProblemsParigaram.map((x) => x.toJson())),
        "general-blessing":
            List<dynamic>.from(generalBlessing.map((x) => x.toJson())),
        "money-blessing":
            List<dynamic>.from(moneyBlessing.map((x) => x.toJson())),
        "job-blessing": List<dynamic>.from(jobBlessing.map((x) => x.toJson())),
        "child-blessing":
            List<dynamic>.from(childBlessing.map((x) => x.toJson())),
        "health-blessing":
            List<dynamic>.from(healthBlessing.map((x) => x.toJson())),
      };
}

class ChildBlessing {
  String name;
  String sourcegod;
  String location;
  String history;
  String imageurl;
  String palankal;

  ChildBlessing({
    required this.name,
    required this.sourcegod,
    required this.location,
    required this.history,
    required this.imageurl,
    required this.palankal,
  });

  factory ChildBlessing.fromJson(Map<String, dynamic> json) => ChildBlessing(
        name: json["name"],
        sourcegod: json["sourcegod"],
        location: json["location"],
        history: json["history"],
        imageurl: json["imageurl"],
        palankal: json["palankal"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "sourcegod": sourcegod,
        "location": location,
        "history": history,
        "imageurl": imageurl,
        "palankal": palankal,
      };
}
