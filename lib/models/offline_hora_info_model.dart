class OfflineHoraInfoModel {
  List<HoraInfo>? dayInfo;
  List<HoraInfo>? nightInfo;

  OfflineHoraInfoModel({this.dayInfo, this.nightInfo});

  OfflineHoraInfoModel.fromJson(Map<String, dynamic> json) {
    if (json['day_info'] != null) {
      dayInfo = <HoraInfo>[];
      json['day_info'].forEach((v) {
        dayInfo!.add(HoraInfo.fromJson(v));
      });
    }
    if (json['night_info'] != null) {
      nightInfo = <HoraInfo>[];
      json['night_info'].forEach((v) {
        nightInfo!.add(HoraInfo.fromJson(v));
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

  class HoraInfo {
    int? id;
    String? horadate;
    String? horaname;
    String? horatime;
    String? horatype;

  HoraInfo(
      {this.id, this.horadate, this.horaname, this.horatime, this.horatype});

  HoraInfo.fromJson(Map<String, dynamic> json) {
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
