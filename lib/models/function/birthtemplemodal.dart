class Luckyrasitemplemodel {
  String? topTemples;
  String? reasons;
  List<String> descriptionSentences;

  Luckyrasitemplemodel({
    this.topTemples,
    this.reasons,
    required this.descriptionSentences,
  });

  factory Luckyrasitemplemodel.fromJson(Map<String, dynamic> json) =>
      Luckyrasitemplemodel(
        topTemples: json["top_temples"],
        reasons: json["reasons"],
        descriptionSentences:
            List<String>.from(json["description_sentences"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "top_temples": topTemples,
        "reasons": reasons,
        "description_sentences":
            List<dynamic>.from(descriptionSentences.map((x) => x)),
      };
}
