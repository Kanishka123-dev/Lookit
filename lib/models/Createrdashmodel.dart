import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';

class Channeldashboard {
  bool? status;
  DashboardData? data;

  Channeldashboard({
    this.status,
    this.data,
  });

  factory Channeldashboard.fromJson(Map<String, dynamic> json) =>
      Channeldashboard(
        status: json["status"],
        data: DashboardData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "data": data!.toJson(),
      };
}

class DashboardData {
  String? userId;
  String? channelId;
  String? channelName;
  String? profileImage;
  String? bio;
  String? content_articles;
  String? content_poster;
  String? content_poll;
  String? content_news;
  String? content_video;
  String? totalPosts;
  String? total_week_views;
  String? approved_count;
  String? reject_count;
  String? pending_count;
  String? totalLikes;
  String? totalViews;
  String? totalFollowers;

  List<Sufflenews>? latestPosts;

  DashboardData({
    this.userId,
    this.channelId,
    this.channelName,
    this.profileImage,
    this.bio,
    this.content_news,
    this.content_articles,
    this.content_poster,
    this.content_poll,
    this.content_video,
    this.totalPosts,
    this.totalLikes,
    this.totalViews,
    this.totalFollowers,
    this.total_week_views,
    this.approved_count,
    this.pending_count,
    this.reject_count,
    this.latestPosts,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        userId: formatResponseData(json["user_id"].toString()),
        channelId: formatResponseData(json["channel_id"].toString()),
        channelName: formatResponseData(json["channel_name"].toString()),
        profileImage: formatResponseData(json["profile_image"].toString()),
        bio: formatResponseData(json["bio"].toString()),
        content_articles:
            formatResponseData(json["content_articles"].toString()),
        content_poster: formatResponseData(json["content_poster"].toString()),
        content_poll: formatResponseData(json["content_poll"].toString()),
        content_news: formatResponseData(json["content_news"].toString()),
        content_video: formatResponseData(json["content_video"].toString()),
        totalPosts: formatResponseData(json["total_posts"].toString()),
        totalLikes: formatResponseData(json["total_likes"].toString()),
        totalViews: formatResponseData(json["total_views"].toString()),
        totalFollowers: formatResponseData(json["total_followers"].toString()),
        total_week_views:
            formatResponseData(json["total_week_views"].toString()),
        approved_count: formatResponseData(json["approved_count"].toString()),
        reject_count: formatResponseData(json["reject_count"].toString()),
        pending_count: formatResponseData(json["pending_count"].toString()),
        latestPosts: List<Sufflenews>.from(
            json["latest_posts"].map((x) => Sufflenews.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "channel_id": channelId,
        "channel_name": channelName,
        "profile_image": profileImage,
        "bio": bio,
        "content_news": content_news,
        "content_poll": content_poll,
        "content_poster": content_poster,
        "content_articles": content_articles,
        "content_video": content_video,
        "total_posts": totalPosts,
        "total_likes": totalLikes,
        "total_views": totalViews,
        "total_followers": totalFollowers,
        "total_week_views": total_week_views,
        "approved_count": approved_count,
        "reject_count": reject_count,
        "pending_count": pending_count,
        "latest_posts": List<dynamic>.from(latestPosts!.map((x) => x.toJson())),
      };
}

class LatestPost {
  String? id;
  String? title;
  String? image;
  String? seoSlug;
  String? likesCount;
  String? viewCount;
  String? createdAt;

  LatestPost({
    this.id,
    this.title,
    this.image,
    this.seoSlug,
    this.likesCount,
    this.viewCount,
    this.createdAt,
  });

  factory LatestPost.fromJson(Map<String, dynamic> json) => LatestPost(
        id: formatResponseData(json["id"].toString()),
        title: formatResponseData(json["title"].toString()),
        image: formatResponseData(json["image"].toString()),
        seoSlug: formatResponseData(json["seo_slug"].toString()),
        likesCount: formatResponseData(json["likes_count"].toString()),
        viewCount: formatResponseData(json["view_count"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "image": image,
        "seo_slug": seoSlug,
        "likes_count": likesCount,
        "view_count": viewCount,
        "created_at": createdAt,
      };
}
