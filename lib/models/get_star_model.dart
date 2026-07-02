class GetStarModel {
  List<ChandrastamamStar>? chandrastamamStar;

  GetStarModel({this.chandrastamamStar});

  GetStarModel.fromJson(Map<String, dynamic> json) {
    chandrastamamStar = json["ChandrastamamStar"] == null
        ? null
        : (json["ChandrastamamStar"] as List)
            .map((e) => ChandrastamamStar.fromJson(e))
            .toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    if (chandrastamamStar != null) {
      _data["ChandrastamamStar"] =
          chandrastamamStar?.map((e) => e.toJson()).toList();
    }
    return _data;
  }
}

class ChandrastamamStar {
  int? id;
  String? starName;
  String? month;
  String? year;
  String? days;
  int? monthNo;
  String? engStarName;
  String? engMonthName;

  ChandrastamamStar(
      {this.id,
      this.starName,
      this.month,
      this.year,
      this.days,
      this.monthNo,
      this.engStarName,
      this.engMonthName});
  ChandrastamamStar.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    starName = json["star_name"];
    month = json["month"];
    year = json["year"];
    days = json["days"];
    monthNo = json["month_no"];
    engStarName = json["eng_star_name"];
    engMonthName = json["eng_month_name"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["id"] = id;
    _data["star_name"] = starName;
    _data["month"] = month;
    _data["year"] = year;
    _data["days"] = days;
    _data["month_no"] = monthNo;
    _data["eng_star_name"] = engStarName;
    _data["eng_month_name"] = engMonthName;
    return _data;
  }
}
