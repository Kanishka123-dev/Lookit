
class FestiveInfoModel {
    List<FestivalInfo>? festivalInfo;

    FestiveInfoModel({this.festivalInfo});

    FestiveInfoModel.fromJson(Map<String, dynamic> json) {
        festivalInfo = json["FestivalInfo"] == null ? null : (json["FestivalInfo"] as List).map((e) => FestivalInfo.fromJson(e)).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        if(festivalInfo != null) {
            _data["FestivalInfo"] = festivalInfo?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class FestivalInfo {
    int? id;
    String? festivalName;
    String? month;
    String? year;
    String? festivalDate;

    FestivalInfo({this.id, this.festivalName, this.month, this.year, this.festivalDate});

    FestivalInfo.fromJson(Map<String, dynamic> json) {
        id = json["id"];
        festivalName = json["festival_name"];
        month = json["month"];
        year = json["year"];
        festivalDate = json["festival_date"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["id"] = id;
        _data["festival_name"] = festivalName;
        _data["month"] = month;
        _data["year"] = year;
        _data["festival_date"] = festivalDate;
        return _data;
    }
}