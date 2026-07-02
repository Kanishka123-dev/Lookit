class Pallivilumpalan {
  String? pallivilumpalan;
  String? empty;
  String? purple;

  Pallivilumpalan({
    this.pallivilumpalan,
    this.empty,
    this.purple,
  });

  factory Pallivilumpalan.fromJson(Map<String, dynamic> json) =>
      Pallivilumpalan(
        pallivilumpalan: json["உறுப்பு"],
        empty: json["இடம்"],
        purple: json["வலம்"],
      );

  Map<String, dynamic> toJson() => {
        "உறுப்பு": pallivilumpalan,
        "இடம்": empty,
        "வலம்": purple,
      };
}

class Maniyadiheightpalan {
  String? length;
  String? meaning;

  Maniyadiheightpalan({
    this.length,
    this.meaning,
  });

  factory Maniyadiheightpalan.fromJson(Map<String, dynamic> json) =>
      Maniyadiheightpalan(
        length: json["length"],
        meaning: json["meaning"],
      );

  Map<String, dynamic> toJson() => {
        "length": length,
        "meaning": meaning,
      };
}

class Maniyadipalankal {
  String? feet;
  String? meaning;

  Maniyadipalankal({
    this.feet,
    this.meaning,
  });

  factory Maniyadipalankal.fromJson(Map<String, dynamic> json) => Maniyadipalankal(
        feet: json["feet"],
        meaning: json["meaning"],
      );

  Map<String, dynamic> toJson() => {
        "feet": feet,
        "meaning": meaning,
      };
}
