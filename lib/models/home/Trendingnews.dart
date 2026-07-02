import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/models/news/ResultUpdate.dart';

class Hometrendingnews {
  bool? success;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  List<Trendingnews>? data;

  Hometrendingnews({
    this.success,
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.data,
  });

  factory Hometrendingnews.fromJson(Map<String, dynamic> json) =>
      Hometrendingnews(
        success: formatResponseData(json["success"].toString()),
        currentPage: formatResponseData(json["current_page"].toString()),
        lastPage: formatResponseData(json["last_page"].toString()),
        perPage: formatResponseData(json["per_page"].toString()),
        total: formatResponseData(json["total"].toString()),
        data: json["data"] != []
            ? List<Trendingnews>.from(
                json["data"].map((x) => Trendingnews.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "current_page": currentPage,
        "last_page": lastPage,
        "per_page": perPage,
        "total": total,
        "data": List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Trendingnews {
  String? id;
  String? userId;
  String? categoryName;
  String? title;
  String? description;
  String? image;
  String? like;
  String? dislike;
  String? share;
  String? comment;
  String? views;
  String? createdAt;
  User? user;

  Trendingnews({
    this.id,
    this.userId,
    this.categoryName,
    this.title,
    this.description,
    this.image,
    this.like,
    this.dislike,
    this.share,
    this.comment,
    this.views,
    this.createdAt,
    this.user,
  });

  factory Trendingnews.fromJson(Map<String, dynamic> json) => Trendingnews(
        id: formatResponseData(json["id"].toString()),
        userId: formatResponseData(json["user_id"].toString()),
        categoryName: formatResponseData(json["category_name"].toString()),
        title: formatResponseData(json["title"].toString()),
        description: formatResponseData(json["description"].toString()),
        image: formatResponseData(json["image"].toString()),
        like: formatResponseData(json["like"].toString()),
        dislike: formatResponseData(json["dislike"].toString()),
        share: formatResponseData(json["share"].toString()),
        comment: formatResponseData(json["comment"].toString()),
        views: formatResponseData(json["views"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
        user: User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "category_name": categoryName,
        "title": title,
        "description": description,
        "image": image,
        "like": like,
        "dislike": dislike,
        "share": share,
        "comment": comment,
        "views": views,
        "created_at": createdAt,
        "user": user,
      };
}

class User {
  String? id;
  String? name;
  String? profileImage;

  User({
    this.id,
    this.name,
    this.profileImage,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: formatResponseData(json["id"].toString()),
        name: formatResponseData(json["name"].toString()),
        profileImage: formatResponseData(json["profile_image"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "profile_image": profileImage,
      };
}

class TrendinghomeArticle {
  bool? success;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  String? category_id;
  List<Sufflenews>? posts;

  TrendinghomeArticle({
    this.success,
    this.category_id,
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.posts,
  });

  factory TrendinghomeArticle.fromJson(Map<String, dynamic> json) =>
      TrendinghomeArticle(
        success: json["success"],
        category_id: json["category_id"],
        currentPage: json["current_page"],
        lastPage: json["last_page"],
        perPage: json["per_page"],
        total: json["total"],
        posts: List<Sufflenews>.from(
            json["data"].map((x) => Sufflenews.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "category_id": category_id,
        "current_page": currentPage,
        "last_page": lastPage,
        "per_page": perPage,
        "total": total,
        "posts": List<dynamic>.from(posts!.map((x) => x.toJson())),
      };
}

class Trendinghomeupdates {
  bool? success;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  List<Sufflenews>? data;

  Trendinghomeupdates({
    this.success,
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.data,
  });

  factory Trendinghomeupdates.fromJson(Map<String, dynamic> json) =>
      Trendinghomeupdates(
        success: json["success"],
        currentPage: json["current_page"],
        lastPage: json["last_page"],
        perPage: json["per_page"],
        total: json["total"],
        data: List<Sufflenews>.from(
            json["data"].map((x) => Sufflenews.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "current_page": currentPage,
        "last_page": lastPage,
        "per_page": perPage,
        "total": total,
        "data": List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Sufflehomenews {
  bool? success;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  List<Sufflenews>? data;

  Sufflehomenews({
    this.success,
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.data,
  });

  factory Sufflehomenews.fromJson(Map<String, dynamic> json) => Sufflehomenews(
        success: json["success"],
        currentPage: json["current_page"],
        lastPage: json["last_page"],
        perPage: json["per_page"],
        total: json["total"],
        data: List<Sufflenews>.from(
            json["data"].map((x) => Sufflenews.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "current_page": currentPage,
        "last_page": lastPage,
        "per_page": perPage,
        "total": total,
        "data": List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Sufflenews {
  String? type;
  String? id;
  String? userId;
  String? userName;
  String? channelId;
  String? channelName;
  String? categoryId;
  String? categoryName;
  String? isBreaking;
  String? isSpotlight;
  String? blogUrl;
  String? profile_image;
  String? title;
  String? description;
  String? image;
  String? up_type;
  String? video_url;
  String? seoSlug;
  String? createdAt;
  String? likesCount;
  String? dislikeCount;
  String? commentCount;
  String? shareCount;
  String? viewCount;
  String? appThumbnail;
  String? webThumbnail;

  Sufflenews({
    this.type,
    this.id,
    this.userId,
    this.userName,
    this.channelId,
    this.channelName,
    this.categoryId,
    this.categoryName,
    this.isBreaking,
    this.isSpotlight,
    this.blogUrl,
    this.profile_image,
    this.title,
    this.description,
    this.image,
    this.up_type,
    this.video_url,
    this.seoSlug,
    this.createdAt,
    this.likesCount,
    this.dislikeCount,
    this.commentCount,
    this.shareCount,
    this.viewCount,
    this.appThumbnail,
    this.webThumbnail,
  });

  Sufflenews copyWith({
    String? type,
    String? id,
    String? userId,
    String? userName,
    String? channelId,
    String? channelName,
    String? categoryId,
    String? categoryName,
    String? isBreaking,
    String? isSpotlight,
    String? blogUrl,
    String? profile_image,
    String? title,
    String? description,
    String? image,
    String? up_type,
    String? video_url,
    String? seoSlug,
    String? createdAt,
    String? likesCount,
    String? dislikeCount,
    String? commentCount,
    String? shareCount,
    String? viewCount,
    String? appThumbnail,
    String? webThumbnail,
  }) {
    return Sufflenews(
      type: type ?? this.type,
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      channelId: channelId ?? this.channelId,
      channelName: channelName ?? this.channelName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      isBreaking: isBreaking ?? this.isBreaking,
      isSpotlight: isSpotlight ?? this.isSpotlight,
      blogUrl: blogUrl ?? this.blogUrl,
      profile_image: profile_image ?? this.profile_image,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      up_type: up_type ?? this.up_type,
      video_url: video_url ?? this.video_url,
      seoSlug: seoSlug ?? this.seoSlug,
      createdAt: createdAt ?? this.createdAt,
      likesCount: likesCount ?? this.likesCount,
      dislikeCount: dislikeCount ?? this.dislikeCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      viewCount: viewCount ?? this.viewCount,
      appThumbnail: appThumbnail ?? this.appThumbnail,
      webThumbnail: webThumbnail ?? this.webThumbnail,
    );
  }

  factory Sufflenews.fromJson(Map<String, dynamic> json) {
    return Sufflenews(
      type: formatResponseData(json['type'].toString()),
      id: formatResponseData(json['id'].toString()),
      userId: formatResponseData(json['user_id'].toString()),
      userName: formatResponseData(json['user_name'].toString()),
      channelId: formatResponseData(json['channel_id'].toString()),
      channelName: formatResponseData(json['channel_name'].toString()),
      categoryId: formatResponseData(json['category_id'].toString()),
      categoryName: formatResponseData(json['category_name'].toString()),
      isBreaking: formatResponseData(json['isbreaking'].toString()),
      isSpotlight: formatResponseData(json['isspotlight'].toString()),
      blogUrl: formatResponseData(json['blog_url'].toString()),
      profile_image: formatResponseData(json['profile_image'].toString()),
      title: formatResponseData(json['title'].toString()),
      description: formatResponseData(json['description'].toString()),
      image: formatResponseData(json['image'].toString()),
      up_type: formatResponseData(json['up_type'].toString()),
      video_url: formatResponseData(json['video_url'].toString()),
      seoSlug: formatResponseData(json['seo_slug'].toString()),
      createdAt: formatResponseData(json['created_at'].toString()),
      likesCount: formatResponseData(json['likes_count'].toString()),
      dislikeCount: formatResponseData(json['dislike_count'].toString()),
      commentCount: formatResponseData(json['comment_count'].toString()),
      shareCount: formatResponseData(json['share_count'].toString()),
      viewCount: formatResponseData(json['view_count'].toString()),
      appThumbnail: formatResponseData(json['app_thumbnail'].toString()),
      webThumbnail: formatResponseData(json['web_thumbnail'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'channel_id': channelId,
      'channel_name': channelName,
      'category_id': categoryId,
      'category_name': categoryName,
      'isbreaking': isBreaking,
      'isspotlight': isSpotlight,
      'blog_url': blogUrl,
      'profile_image': profile_image,
      'title': title,
      'description': description,
      'image': image,
      'up_type': up_type,
      'video_url': video_url,
      'seo_slug': seoSlug,
      'created_at': createdAt,
      'likes_count': likesCount,
      'dislike_count': dislikeCount,
      'comment_count': commentCount,
      'share_count': shareCount,
      'view_count': viewCount,
      'app_thumbnail': appThumbnail,
      'web_thumbnail': webThumbnail,
    };
  }
}
