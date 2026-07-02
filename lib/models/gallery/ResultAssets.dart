import 'package:makkalcalendar/core/utils/Support.dart';

class ResultAssetsList {
  String? currentPage;
  List<ResAssets> data;
  String? firstPageUrl;
  String? from;
  String? lastPage;
  String? lastPageUrl;
  String? nextPageUrl;
  String? path;
  String? perPage;
  String? prevPageUrl;
  String? to;
  String? total;

  ResultAssetsList({
    required this.currentPage,
    required this.data,
    required this.firstPageUrl,
    required this.from,
    required this.lastPage,
    required this.lastPageUrl,
    required this.nextPageUrl,
    required this.path,
    required this.perPage,
    required this.prevPageUrl,
    required this.to,
    required this.total,
  });

  factory ResultAssetsList.fromJson(Map<String, dynamic> json) =>
      ResultAssetsList(
        currentPage: formatResponseData(json["current_page"].toString()),
        data: List<ResAssets>.from(
            json["data"].map((x) => ResAssets.fromJson(x))),
        firstPageUrl: formatResponseData(json["first_page_url"].toString()),
        from: formatResponseData(json["from"].toString()),
        lastPage: formatResponseData(json["last_page"].toString()),
        lastPageUrl: formatResponseData(json["last_page_url"].toString()),
        nextPageUrl: formatResponseData(json["next_page_url"].toString()),
        path: formatResponseData(json["path"].toString()),
        perPage: formatResponseData(json["per_page"].toString()),
        prevPageUrl: formatResponseData(json["prev_page_url"].toString()),
        to: formatResponseData(json["to"].toString()),
        total: formatResponseData(json["total"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "current_page": currentPage,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "first_page_url": firstPageUrl,
        "from": from,
        "last_page": lastPage,
        "last_page_url": lastPageUrl,
        "next_page_url": nextPageUrl,
        "path": path,
        "per_page": perPage,
        "prev_page_url": prevPageUrl,
        "to": to,
        "total": total,
      };
}

class ResultAssetsInfo {
  bool? success;
  ResAssets? data;

  ResultAssetsInfo({
    this.success,
    this.data,
  });

  factory ResultAssetsInfo.fromJson(Map<String, dynamic> json) =>
      ResultAssetsInfo(
        success: json["success"],
        data: ResAssets.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": data!.toJson(),
      };
}

class ResAssets {
  String? id;
  String? userId;
  String? categoryId;
  String? type;
  String? contenttype;
  String? title;
  String? description;
  String? path;
  String? filename;
  String? status;
  String? isAudio;
  String? isVideo;
  String? audioPath;
  String? videoPath;
  String? createdAt;
  String? updatedAt;
  String? fullImgPath;
  String? fullAudioPath;
  String? updatedBy;
  String? state;
  String? district;
  String? city;
  String? otherCity;
  String? area;
  ResAssetsUser? submasteruser;

  ResAssets({
    this.id,
    this.userId,
    this.categoryId,
    this.type,
    this.contenttype,
    this.title,
    this.description,
    this.path,
    this.filename,
    this.status,
    this.isAudio,
    this.isVideo,
    this.audioPath,
    this.videoPath,
    this.createdAt,
    this.updatedAt,
    this.fullImgPath,
    this.fullAudioPath,
    this.updatedBy,
    this.state,
    this.district,
    this.city,
    this.otherCity,
    this.area,
    this.submasteruser,
  });

  factory ResAssets.fromJson(Map<String, dynamic> json) => ResAssets(
        id: formatResponseData(json["id"].toString()),
        userId: formatResponseData(json["user_id"].toString()),
        categoryId: formatResponseData(json["category_id"].toString()),
        type: formatResponseData(json["type"].toString()),
        contenttype: formatResponseData(json["contenttype"].toString()),
        title: formatResponseData(json["title"].toString()),
        description: formatResponseData(json["description"].toString()),
        path: formatResponseData(json["path"].toString()),
        filename: formatResponseData(json["filename"].toString()),
        status: formatResponseData(json["status"].toString()),
        isAudio: formatResponseData(json["isAudio"].toString()),
        isVideo: formatResponseData(json["isVideo"].toString()),
        audioPath: formatResponseData(json["audio_path"].toString()),
        videoPath: formatResponseData(json["video_path"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
        updatedAt: formatResponseData(json["updated_at"].toString()),
        fullImgPath: formatResponseData(json["FullImgPath"].toString()),
        fullAudioPath: formatResponseData(json["FullAudioPath"].toString()),
        updatedBy: formatResponseData(json["updated_by"].toString()),
        state: formatResponseData(json["state"].toString()),
        district: formatResponseData(json["district"].toString()),
        city: formatResponseData(json["city"].toString()),
        otherCity: formatResponseData(json["other_city"].toString()),
        area: formatResponseData(json["area"].toString()),
        submasteruser: ResAssetsUser.fromJson(json["submasteruser"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "category_id": categoryId,
        "type": type,
        "contenttype": contenttype,
        "title": title,
        "description": description,
        "path": path,
        "filename": filename,
        "status": status,
        "isAudio": isAudio,
        "isVideo": isVideo,
        "audio_path": audioPath,
        "video_path": videoPath,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "FullImgPath": fullImgPath,
        "FullAudioPath": fullAudioPath,
        "updated_by": updatedBy,
        "state": state,
        "district": district,
        "city": city,
        "other_city": otherCity,
        "area": area,
        "submasteruser": submasteruser?.toJson(),
      };
}

class ResAssetsUser {
  String? id;
  String? masterUserId;
  String? currentUserId;
  String? name;
  String? email;
  String? phonenumber;
  String? status;
  String? createdAt;

  ResAssetsUser({
    this.id,
    this.masterUserId,
    this.currentUserId,
    this.name,
    this.email,
    this.phonenumber,
    this.status,
    this.createdAt,
  });

  factory ResAssetsUser.fromJson(Map<String, dynamic> json) => ResAssetsUser(
        id: formatResponseData(json["id"].toString()),
        masterUserId: formatResponseData(json["master_user_id"].toString()),
        currentUserId: formatResponseData(json["current_user_id"].toString()),
        name: formatResponseData(json["name"].toString()),
        email: formatResponseData(json["email"].toString()),
        phonenumber: formatResponseData(json["phonenumber"].toString()),
        status: formatResponseData(json["status"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "master_user_id": masterUserId,
        "current_user_id": currentUserId,
        "name": name,
        "email": email,
        "phonenumber": phonenumber,
        "status": status,
        "created_at": createdAt,
      };
}
