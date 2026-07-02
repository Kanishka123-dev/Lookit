class OfflineSiddhasModel {
  List<SitharData>? sithar;

  OfflineSiddhasModel({this.sithar});

  OfflineSiddhasModel.fromJson(Map<String, dynamic> json) {
    if (json['Sithar'] != null) {
      sithar = <SitharData>[];
      json['Sithar'].forEach((v) {
        sithar!.add(SitharData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (sithar != null) {
      data['Sithar'] = sithar!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SitharData {
  int? id;
  Null masterUserId;
  String? appName;
  String? type;
  String? name;
  String? description;
  String? img;
  String? status;
  int? addedBy;
  String? createdAt;
  String? updatedAt;
  String? fullImgPath;
  Null location;

  SitharData(
      {this.id,
      this.masterUserId,
      this.appName,
      this.type,
      this.name,
      this.description,
      this.img,
      this.status,
      this.addedBy,
      this.createdAt,
      this.updatedAt,
      this.fullImgPath,
      this.location});

  SitharData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    masterUserId = json['master_user_id'];
    appName = json['app_name'];
    type = json['type'];
    name = json['name'];
    description = json['description'];
    img = json['img'];
    status = json['status'];
    addedBy = json['added_by'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    fullImgPath = json['FullImgPath'];
    location = json['location'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['master_user_id'] = masterUserId;
    data['app_name'] = appName;
    data['type'] = type;
    data['name'] = name;
    data['description'] = description;
    data['img'] = img;
    data['status'] = status;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['FullImgPath'] = fullImgPath;
    data['location'] = location;
    return data;
  }
}
