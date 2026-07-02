class JothidamInfoModelList {
    List<JothidamInfoModel> marriagematching;
    List<JothidamInfoModel> horai;

    JothidamInfoModelList({
        required this.marriagematching,
        required this.horai,
    });

    factory JothidamInfoModelList.fromJson(Map<String, dynamic> json) => JothidamInfoModelList(
        marriagematching: List<JothidamInfoModel>.from(json["marriagematching"].map((x) => JothidamInfoModel.fromJson(x))),
        horai: List<JothidamInfoModel>.from(json["horai"].map((x) => JothidamInfoModel.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "marriagematching": List<dynamic>.from(marriagematching.map((x) => x.toJson())),
        "horai": List<dynamic>.from(horai.map((x) => x.toJson())),
    };
}

class JothidamInfoModel {
    String id;
    String value;
    String description;
    bool isExpand = true;

    JothidamInfoModel({
        required this.id,
        required this.value,
        required this.description,
    });

    factory JothidamInfoModel.fromJson(Map<String, dynamic> json) => JothidamInfoModel(
        id: json["id"],
        value: json["value"],
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "value": value,
        "description": description,
    };
}
