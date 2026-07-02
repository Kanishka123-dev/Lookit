class RashiDateInfoModel {
  List<DateRashiData>? data;

  RashiDateInfoModel({this.data});

  RashiDateInfoModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <DateRashiData>[];
      json['data'].forEach((v) {
        data!.add(DateRashiData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DateRashiData {
  int? id;
  int? rasiId;
  String? info;
  String? rasiDate;
  String? rasiName;

  DateRashiData(
      {this.id, this.rasiId, this.info, this.rasiDate, this.rasiName});

  DateRashiData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rasiId = json['rasi_id'];
    info = json['info'];
    rasiDate = json['rasi_date'];
    rasiName = json['rasi_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['rasi_id'] = rasiId;
    data['info'] = info;
    data['rasi_date'] = rasiDate;
    data['rasi_name'] = rasiName;
    return data;
  }
}
