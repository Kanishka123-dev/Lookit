import 'package:makkalcalendar/core/utils/Support.dart';

class ResultSpiritualMenuList {
  List<ResSpiritualMenu> masterdat;

  ResultSpiritualMenuList({
    required this.masterdat,
  });

  factory ResultSpiritualMenuList.fromJson(Map<String, dynamic> json) => ResultSpiritualMenuList(
    masterdat: List<ResSpiritualMenu>.from(json["masterdat"].map((x) => ResSpiritualMenu.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "masterdat": List<dynamic>.from(masterdat.map((x) => x.toJson())),
  };
}

class ResSpiritualMenu {
  int id;
  String name;
  int status;
  dynamic img;
  String displayName;

  ResSpiritualMenu({
    required this.id,
    required this.name,
    required this.status,
    required this.img,
    required this.displayName,
  });

  factory ResSpiritualMenu.fromJson(Map<String, dynamic> json) => ResSpiritualMenu(
    id: json["id"],
    name: json["name"],
    status: json["status"],
    img: json["img"],
    displayName: json["display_name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "status": status,
    "img": img,
    "display_name": displayName,
  };
}

