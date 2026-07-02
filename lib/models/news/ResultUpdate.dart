import 'package:makkalcalendar/core/utils/Support.dart';

class UpdatePostModel {
  String? id;
  String? userId;
  String? categoryName;
  String? seo_slug;
  String? BlogURL;
  String? image;
  String? like;
  String? dislike;
  String? title;
  String? share;
  String? comment;
  String? views;
  String? type;
  String? video_url;
  String? createdAt;
  String? isActive;
  UserModel? user;

  UpdatePostModel({
    this.id,
    this.userId,
    this.categoryName,
    this.BlogURL,
    this.seo_slug,
    this.image,
    this.like,
    this.dislike,
    this.title,
    this.share,
    this.comment,
    this.views,
    this.type,
    this.video_url,
    this.isActive,
    this.user,
    this.createdAt,
  });

  factory UpdatePostModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return UpdatePostModel();

    return UpdatePostModel(
      id: formatResponseData(json['id'].toString()),
      userId: formatResponseData(json['user_id'].toString()),
      categoryName: formatResponseData(json['category_name'].toString()),
      seo_slug: formatResponseData(json['seo_slug'].toString()),
      BlogURL: formatResponseData(json['BlogURL'].toString()),
      image: formatResponseData(json['image'].toString()),
      like: formatResponseData(json['like'].toString()),
      dislike: formatResponseData(json['dislike'].toString()),
      title: formatResponseData(json['title'].toString()),
      share: formatResponseData(json['share'].toString()),
      comment: formatResponseData(json['comment'].toString()),
      views: formatResponseData(json['views'].toString()),
      type: formatResponseData(json['type'].toString()),
      video_url: formatResponseData(json['video_url'].toString()),
      isActive: formatResponseData(json['isActive'].toString()),
      createdAt: formatResponseData(json["created_at"].toString()),
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "category_name": categoryName,
        "image": image,
        "BlogURL": BlogURL,
        "seo_slug": seo_slug,
        "like": like,
        "dislike": dislike,
        "title": title,
        "share": share,
        "comment": comment,
        "views": views,
        "type": type,
        "video_url": video_url,
        "created_at": createdAt,
        "isActive": isActive,
        "user": user?.toJson(),
      };
}

class UserModel {
  final String? id;
  final String? name;
  final String? role;
  final String? email;
  final String? isActive;

  UserModel({
    this.id,
    this.name,
    this.role,
    this.email,
    this.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: formatResponseData(json['id'].toString()),
      name: formatResponseData(json['name'].toString()),
      role: formatResponseData(json['role'].toString()),
      email: formatResponseData(json['email'].toString()),
      isActive: formatResponseData(json['isActive'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "role": role,
        "email": email,
        "isActive": isActive,
      };
}
