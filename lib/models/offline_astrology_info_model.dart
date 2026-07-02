class OfflineAstrologyInfoModel {
  List<AttributesInfoData>? attributesInfo;

  OfflineAstrologyInfoModel({this.attributesInfo});

  OfflineAstrologyInfoModel.fromJson(Map<String, dynamic> json) {
    if (json['AttributesInfo'] != null) {
      attributesInfo = <AttributesInfoData>[];
      json['AttributesInfo'].forEach((v) {
        attributesInfo!.add(new AttributesInfoData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (attributesInfo != null) {
      data['AttributesInfo'] = attributesInfo!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class AttributesInfoData {
  int? id;
  String? name;
  String? type;
  Null imgName;
  Null fullImgPath;

  AttributesInfoData(
      {this.id, this.name, this.type, this.imgName, this.fullImgPath});

  AttributesInfoData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    type = json['type'];
    imgName = json['img_name'];
    fullImgPath = json['FullImgPath'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['type'] = type;
    data['img_name'] = imgName;
    data['FullImgPath'] = fullImgPath;
    return data;
  }
}
