import 'package:makkalcalendar/core/utils/Support.dart';

class MyContentModel {
  String? id;
  String? type;
  String? userId;
  String? userName;
  String? channelId;
  String? channelName;
  String? categoryName;
  String? title;
  String? description;
  String? image;
  String? profileImage;
  String? seoSlug;
  String? likesCount;
  String? dislikeCount;
  String? commentCount;
  String? shareCount;
  String? viewCount;
  String? videoUrl;
  String? upType;
  String? createdAt;
  String? updatedAt;

  MyContentModel({
    this.id,
    this.type,
    this.userId,
    this.userName,
    this.channelId,
    this.channelName,
    this.categoryName,
    this.title,
    this.description,
    this.image,
    this.profileImage,
    this.seoSlug,
    this.likesCount,
    this.dislikeCount,
    this.commentCount,
    this.shareCount,
    this.viewCount,
    this.videoUrl,
    this.upType,
    this.createdAt,
    this.updatedAt,
  });

  factory MyContentModel.fromJson(Map<String, dynamic> json) =>
      MyContentModel(
        id: formatResponseData(json["id"]?.toString() ?? ""),
        type: formatResponseData(json["type"]?.toString() ?? ""),
        userId: formatResponseData(json["user_id"]?.toString() ?? ""),
        userName: formatResponseData(json["user_name"]?.toString() ?? ""),
        channelId: formatResponseData(json["channel_id"]?.toString() ?? ""),
        channelName: formatResponseData(json["channel_name"]?.toString() ?? ""),
        categoryName: formatResponseData(json["category_name"]?.toString() ?? ""),
        title: formatResponseData(json["title"]?.toString() ?? ""),
        description: formatResponseData(json["description"]?.toString() ?? ""),
        image: formatResponseData(json["image"]?.toString() ?? ""),
        profileImage: formatResponseData(json["profile_image"]?.toString() ?? ""),
        seoSlug: formatResponseData(json["seo_slug"]?.toString() ?? ""),
        likesCount: formatResponseData(json["likes_count"]?.toString() ?? ""),
        dislikeCount: formatResponseData(json["dislike_count"]?.toString() ?? ""),
        commentCount: formatResponseData(json["comment_count"]?.toString() ?? ""),
        shareCount: formatResponseData(json["share_count"]?.toString() ?? ""),
        viewCount: formatResponseData(json["view_count"]?.toString() ?? ""),
        videoUrl: formatResponseData(json["video_url"]?.toString() ?? ""),
        upType: formatResponseData(json["up_type"]?.toString() ?? ""),
        createdAt: formatResponseData(json["created_at"]?.toString() ?? ""),
        updatedAt: formatResponseData(json["updated_at"]?.toString() ?? ""),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "user_id": userId,
        "user_name": userName,
        "channel_id": channelId,
        "channel_name": channelName,
        "category_name": categoryName,
        "title": title,
        "description": description,
        "image": image,
        "profile_image": profileImage,
        "seo_slug": seoSlug,
        "likes_count": likesCount,
        "dislike_count": dislikeCount,
        "comment_count": commentCount,
        "share_count": shareCount,
        "view_count": viewCount,
        "video_url": videoUrl,
        "up_type": upType,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}