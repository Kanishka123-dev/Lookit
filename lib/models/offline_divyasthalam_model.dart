class OfflineDivyasthalamModel {
  List<Divyasthalam>? divyasthalam;

  OfflineDivyasthalamModel({this.divyasthalam});

  OfflineDivyasthalamModel.fromJson(Map<String, dynamic> json) {
    if (json['divyasthalam'] != null) {
      divyasthalam = <Divyasthalam>[];
      json['divyasthalam'].forEach((v) {
        divyasthalam!.add(Divyasthalam.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (divyasthalam != null) {
      data['divyasthalam'] = divyasthalam!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Divyasthalam {
  int? id;
  String? godname;
  String? city;
  String? district;

  Divyasthalam({this.id, this.godname, this.city, this.district});

  Divyasthalam.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    godname = json['godname'];
    city = json['city'];
    district = json['district'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['godname'] = godname;
    data['city'] = city;
    data['district'] = district;
    return data;
  }
}
