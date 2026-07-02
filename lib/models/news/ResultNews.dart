import '../../core/utils/Support.dart';
import '../ResultCategories.dart';
import 'ResultCommon.dart';

class ResultPostList {
  int currentPage;
  int perPage;
  int total;
  int lastPage;
  List<ResPost> data;

  ResultPostList({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
    required this.data,
  });

  factory ResultPostList.fromJson(Map<String, dynamic> json) => ResultPostList(
        currentPage: json["current_page"],
        perPage: json["per_page"],
        total: json["total"],
        lastPage: json["last_page"],
        data: List<ResPost>.from(json["data"].map((x) => ResPost.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "current_page": currentPage,
        "per_page": perPage,
        "total": total,
        "last_page": lastPage,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class ResPost {
  String? id;
  String? userId;
  String? categoryId;
  String? userMaster;
  String? title;
  String? seoSlug;
  String? seoKeyword;
  String? subTitle;
  String? seoTitle;
  String? description;
  String? img;
  String? popular;
  String? status;
  String? profile_image;
  String? isBreaking;
  String? readStatus;
  String? createdAt;
  String? updatedAt;
  String? isActive;
  String? seoDescription;
  String? fullImgPath;
  String? blogUrl;
  String? likesCount;
  String? dislikeCount;
  String? commentCount;
  String? shareCount;
  String? viewsCount;
  String? state;
  String? district;
  String? city;
  String? otherCity;
  String? area;
  String? contentType;
  String? appThumbnail;
  String? webThumbnail;
  String? isTrending;
  String? youtubeUrl;
  String? categoryName;
  String? user_name;
  String? channel_id;
  String? channel_name;
  Submasteruser submasteruser;
  ResContentSubCategory category;

  ResPost({
    this.id,
    this.userId,
    this.categoryId,
    this.userMaster,
    this.title,
    this.seoSlug,
    this.seoKeyword,
    this.subTitle,
    this.seoTitle,
    this.description,
    this.img,
    this.popular,
    this.status,
    this.isBreaking,
    this.profile_image,
    this.readStatus,
    this.createdAt,
    this.updatedAt,
    this.isActive,
    this.seoDescription,
    this.fullImgPath,
    this.blogUrl,
    this.likesCount,
    this.dislikeCount,
    this.commentCount,
    this.shareCount,
    this.viewsCount,
    this.state,
    this.district,
    this.city,
    this.otherCity,
    this.area,
    this.contentType,
    this.appThumbnail,
    this.webThumbnail,
    this.isTrending,
    this.youtubeUrl,
    this.categoryName,
    this.user_name,
    this.channel_name,
    this.channel_id,
    required this.submasteruser,
    required this.category,
  });

  factory ResPost.fromJson(Map<String, dynamic> json) => ResPost(
        id: formatResponseData(json["id"].toString()),
        userId: formatResponseData(json["user_id"].toString()),
        categoryId: formatResponseData(json["category_id"].toString()),
        userMaster: formatResponseData(json["user_master"].toString()),
        title: formatResponseData(json["title"].toString()),
        seoSlug: formatResponseData(json["seo_slug"].toString()),
        seoKeyword: formatResponseData(json["seo_keyword"].toString()),
        subTitle: formatResponseData(json["sub_title"].toString()),
        seoTitle: formatResponseData(json["seo_title"].toString()),
        description: formatResponseData(json["description"].toString()),
        img: formatResponseData(json["img"].toString()),
        popular: formatResponseData(json["popular"].toString()),
        status: formatResponseData(json["status"].toString()),
        isBreaking: formatResponseData(json["isBreaking"].toString()),
        profile_image: formatResponseData(json["profile_image"].toString()),
        readStatus: formatResponseData(json["readStatus"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
        updatedAt: formatResponseData(json["updated_at"].toString()),
        isActive: formatResponseData(json["isActive"].toString()),
        seoDescription: formatResponseData(json["seo_description"].toString()),
        fullImgPath: formatResponseData(json["FullImgPath"].toString()),
        blogUrl: formatResponseData(json["BlogURL"].toString()),
        likesCount: formatResponseData(json["likes_count"].toString()),
        dislikeCount: formatResponseData(json["dislike_count"].toString()),
        commentCount: formatResponseData(json["comment_count"].toString()),
        shareCount: formatResponseData(json["share_count"].toString()),
        viewsCount: formatResponseData(json["view_count"].toString()),
        state: formatResponseData(json["state"].toString()),
        district: formatResponseData(json["district"].toString()),
        city: formatResponseData(json["city"].toString()),
        otherCity: formatResponseData(json["other_city"].toString()),
        area: formatResponseData(json["area"].toString()),
        contentType: formatResponseData(json["content_type"].toString()),
        appThumbnail: formatResponseData(json["app_thumbnail"].toString()),
        webThumbnail: formatResponseimage(json["web_thumbnail"].toString()),
        isTrending: formatResponseData(json["istrending"].toString()),
        youtubeUrl: formatResponseData(json["youtube_url"].toString()),
        categoryName: formatResponseData(json["category_name"].toString()),
        user_name: formatResponseData(json["user_name"].toString()),
        channel_name: formatResponseData(json["channel_name"].toString()),
        channel_id: formatResponseData(json["channel_id"].toString()),
        submasteruser: json["submasteruser"] != null
            ? Submasteruser.fromJson(json["submasteruser"])
            : Submasteruser(),
        category: json["category"] != null
            ? ResContentSubCategory.fromJson(json["category"])
            : ResContentSubCategory(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "category_id": categoryId,
        "user_master": userMaster,
        "title": title,
        "seo_slug": seoSlug,
        "seo_keyword": seoKeyword,
        "sub_title": subTitle,
        "seo_title": seoTitle,
        "description": description,
        "img": img,
        "popular": popular,
        "status": status,
        "isBreaking": isBreaking,
        "profile_image": profile_image,
        "readStatus": readStatus,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "isActive": isActive,
        "seo_description": seoDescription,
        "FullImgPath": fullImgPath,
        "BlogURL": blogUrl,
        "likes_count": likesCount,
        "dislike_count": dislikeCount,
        "comment_count": commentCount,
        "share_count": shareCount,
        "view_count": viewsCount,
        "state": state,
        "district": district,
        "city": city,
        "other_city": otherCity,
        "area": area,
        "contentType": contentType,
        "appThumbnail": appThumbnail,
        "webThumbnail": webThumbnail,
        "youtube_url": youtubeUrl,
        "category_name": categoryName,
        "user_name": user_name,
        "channel_name": channel_name,
        "channel_id": channel_id,
        "submasteruser": submasteruser.toJson(),
        "category": category.toJson(),
      };
}

class ResPostUpdates {
  bool success;

  ResPostUpdates({
    required this.success,
  });

  factory ResPostUpdates.fromJson(Map<String, dynamic> json) => ResPostUpdates(
        success: json["success"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
      };
}
