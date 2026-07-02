class GowriPanchangamModel {
  List<GowriPanchangamInfo>? dayInfo;
  List<GowriPanchangamInfo>? nightInfo;

  GowriPanchangamModel({this.dayInfo, this.nightInfo});

  GowriPanchangamModel.fromJson(Map<String, dynamic> json) {
    if (json['day_info'] != null) {
      dayInfo = <GowriPanchangamInfo>[];
      json['day_info'].forEach((v) {
        dayInfo!.add(GowriPanchangamInfo.fromJson(v));
      });
    }
    if (json['night_info'] != null) {
      nightInfo = <GowriPanchangamInfo>[];
      json['night_info'].forEach((v) {
        nightInfo!.add(GowriPanchangamInfo.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (dayInfo != null) {
      data['day_info'] = dayInfo!.map((v) => v.toJson()).toList();
    }
    if (nightInfo != null) {
      data['night_info'] = nightInfo!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GowriPanchangamInfo {
  int? id;
  String? horadate;
  String? horaname;
  String? horatime;
  String? horatype;

  GowriPanchangamInfo(
      {this.id, this.horadate, this.horaname, this.horatime, this.horatype});

  GowriPanchangamInfo.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    horadate = json['horadate'];
    horaname = json['horaname'];
    horatime = json['horatime'];
    horatype = json['horatype'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['horadate'] = horadate;
    data['horaname'] = horaname;
    data['horatime'] = horatime;
    data['horatype'] = horatype;
    return data;
  }
}
