class Parigarangaltemple {
  String? kovilname;
  String? sourcegod;
  String? location;
  String? history;
  String? templespalangal;
  String? poojai;
  String? palangal;
  String? parikaram;

  Parigarangaltemple({
    this.kovilname,
    this.sourcegod,
    this.location,
    this.history,
    this.templespalangal,
    this.poojai,
    this.palangal,
    this.parikaram,
  });

  factory Parigarangaltemple.fromJson(Map<String, dynamic> json) =>
      Parigarangaltemple(
        kovilname: json["kovilname"],
        sourcegod: json["sourcegod"],
        location: json["location"],
        history: json["history"],
        templespalangal: json["templespalangal"],
        poojai: json["poojai"],
        palangal: json["palangal"],
        parikaram: json["parikaram"],
      );

  Map<String, dynamic> toJson() => {
        "kovilname": kovilname,
        "sourcegod": sourcegod,
        "location": location,
        "history": history,
        "templespalangal": templespalangal,
        "poojai": poojai,
        "palangal": palangal,
        "parikaram": parikaram,
      };
}
