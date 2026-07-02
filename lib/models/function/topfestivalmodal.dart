class Topfestivalmodel {
  String temples;
  String templeimgurl;
  List<String> description;

  Topfestivalmodel({
    required this.temples,
    required this.templeimgurl,
    required this.description,
  });

  factory Topfestivalmodel.fromJson(Map<String, dynamic> json) =>
      Topfestivalmodel(
        temples: json["Temples"],
        templeimgurl: json["templeimgurl"],
        description: List<String>.from(json["Description"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "Temples": temples,
        "templeimgurl": templeimgurl,
        "Description": List<dynamic>.from(description.map((x) => x)),
      };
}
