class StateCityModelList {
    List<StateCityModel> data;

    StateCityModelList({
        required this.data,
    });

    factory StateCityModelList.fromJson(Map<String, dynamic> json) => StateCityModelList(
        data: List<StateCityModel>.from(json["data"].map((x) => StateCityModel.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class StateCityModel {
    String id;
    String stateTamil;
    String stateEng;
    String districtTam;
    String districtEng;
    String cityTam;
    String cityEng;

    StateCityModel({
        required this.id,
        required this.stateTamil,
        required this.stateEng,
        required this.districtTam,
        required this.districtEng,
        required this.cityTam,
        required this.cityEng,
    });

    factory StateCityModel.fromJson(Map<String, dynamic> json) => StateCityModel(
        id: json["id"],
        stateTamil: json["state_tamil"],
        stateEng: json["state_eng"],
        districtTam: json["district_tam"],
        districtEng: json["district_eng"],
        cityTam: json["city_tam"],
        cityEng: json["city_eng"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "state_tamil":stateTamil,
        "state_eng": stateEng,
        "district_tam": districtTam,
        "district_eng": districtEng,
        "city_tam": cityTam,
        "city_eng": cityEng,
    };
}