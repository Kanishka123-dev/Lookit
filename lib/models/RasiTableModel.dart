class RasiTableModel {
  List<ResiDatum> resiData;

  RasiTableModel({
    required this.resiData,
  });

  factory RasiTableModel.fromJson(Map<String, dynamic> json) => RasiTableModel(
        resiData: List<ResiDatum>.from(
            json["resi_data"].map((x) => ResiDatum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "resi_data": List<dynamic>.from(resiData.map((x) => x.toJson())),
      };
}

class ResiDatum {
  int id;
  String date;
  String rasi1;
  String rasi2;
  String rasi3;
  String rasi4;
  String rasi5;
  String rasi6;
  String rasi7;
  String rasi8;
  String rasi9;
  String rasi10;
  String rasi11;
  String rasi12;

  ResiDatum({
    required this.id,
    required this.date,
    required this.rasi1,
    required this.rasi2,
    required this.rasi3,
    required this.rasi4,
    required this.rasi5,
    required this.rasi6,
    required this.rasi7,
    required this.rasi8,
    required this.rasi9,
    required this.rasi10,
    required this.rasi11,
    required this.rasi12,
  });

  factory ResiDatum.fromJson(Map<String, dynamic> json) => ResiDatum(
        id: json["id"] ?? 0, // Default ID to 0 if null
        date: json["date"] ?? "", // Default empty string if null
        rasi1: json["rasi_1"] ?? "", // Ensure no null value
        rasi2: json["rasi_2"] ?? "",
        rasi3: json["rasi_3"] ?? "",
        rasi4: json["rasi_4"] ?? "",
        rasi5: json["rasi_5"] ?? "",
        rasi6: json["rasi_6"] ?? "",
        rasi7: json["rasi_7"] ?? "",
        rasi8: json["rasi_8"] ?? "",
        rasi9: json["rasi_9"] ?? "",
        rasi10: json["rasi_10"] ?? "",
        rasi11: json["rasi_11"] ?? "",
        rasi12: json["rasi_12"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "date": date,
        "rasi_1": rasi1,
        "rasi_2": rasi2,
        "rasi_3": rasi3,
        "rasi_4": rasi4,
        "rasi_5": rasi5,
        "rasi_6": rasi6,
        "rasi_7": rasi7,
        "rasi_8": rasi8,
        "rasi_9": rasi9,
        "rasi_10": rasi10,
        "rasi_11": rasi11,
        "rasi_12": rasi12,
      };
}
