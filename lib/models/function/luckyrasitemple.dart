class Luckyrasitemple {
  String? rasi;
  String? temples;
  String? imageurl;
  List<String> description;

  Luckyrasitemple({
    this.rasi,
    this.temples,
    this.imageurl,
    required this.description,
  });

  factory Luckyrasitemple.fromJson(Map<String, dynamic> json) =>
      Luckyrasitemple(
        rasi: json["Rasi"],
        temples: json["Temples"],
        imageurl: json["imageurl"],
        description: List<String>.from(json["Description"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "Rasi": rasi,
        "Temples": temples,
        "imageurl": imageurl,
        "Description": List<dynamic>.from(description.map((x) => x)),
      };
}
