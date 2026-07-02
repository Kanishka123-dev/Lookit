import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';
import 'package:makkalcalendar/models/news/ResultUpdate.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitsubcategory.dart';

class HomePageResponse {
  final List<ResPost> trendingposts;
  final List<Homepagepost> homepageposts;

  HomePageResponse({
    required this.trendingposts,
    required this.homepageposts,
  });

  factory HomePageResponse.fromJson(Map<String, dynamic> json) {
    return HomePageResponse(
      // trendingposts: json['trendingposts'] ?? [],
      trendingposts: (json['trendingposts'] as List)
          .map((e) => ResPost.fromJson(e))
          .toList(),
      homepageposts: (json['homepageposts'] as List)
          .map((e) => Homepagepost.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'trendingposts': trendingposts.map((e) => e.toJson()).toList(),
        'homepageposts': homepageposts.map((e) => e.toJson()).toList(),
      };
}

class Homepagepost {
  final String? id;
  final String? parentId;
  final String? name;
  final String? status;
  final String? type;
  final String? type2;
  final String? position;
  final String? isHomepage;
  final String? sortorder;
  final String? image;
  final String? dataQuery;
  final String? seoTitle;
  final String? seoKeyword;
  final String? seoDescription;
  final String? fullImgPath;
  final String? createdAt;
  final String? updatedAt;
  final List<ResPost> contentposts;

  Homepagepost({
    this.id,
    this.parentId,
    this.name,
    this.status,
    this.type,
    this.type2,
    this.position,
    this.isHomepage,
    this.sortorder,
    this.image,
    this.dataQuery,
    this.seoTitle,
    this.seoKeyword,
    this.seoDescription,
    this.fullImgPath,
    this.createdAt,
    this.updatedAt,
    required this.contentposts,
  });

  factory Homepagepost.fromJson(Map<String, dynamic> json) => Homepagepost(
        id: formatResponseData(json["id"].toString()),
        parentId: formatResponseData(json["parent_id"].toString()),
        // id: int.tryParse(json["id"].toString()),
        // parentId: int.tryParse(json["parent_id"].toString()),
        name: formatResponseData(json["name"].toString()),
        status: formatResponseData(json["status"].toString()),
        type: formatResponseData(json["type"].toString()),
        type2: formatResponseData(json["type2"].toString()),
        position: formatResponseData(json["position"].toString()),
        isHomepage: formatResponseData(json["isHomepage"].toString()),
        sortorder: formatResponseData(json["sortorder"].toString()),
        image: formatResponseData(json["image"].toString()),
        dataQuery: formatResponseData(json["data_query"].toString()),
        seoTitle: formatResponseData(json["seo_title"].toString()),
        seoKeyword: formatResponseData(json["seo_keyword"].toString()),
        seoDescription: formatResponseData(json["seo_description"].toString()),
        fullImgPath: formatResponseData(json["FullImgPath"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
        updatedAt: formatResponseData(json["updated_at"].toString()),
        contentposts: List<ResPost>.from(
            json["contentposts"].map((x) => ResPost.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "parent_id": parentId,
        "name": name,
        "status": status,
        "type": type,
        "type2": type2,
        "position": position,
        "isHomepage": isHomepage,
        "sortorder": sortorder,
        "image": image,
        "data_query": dataQuery,
        "seo_title": seoTitle,
        "seo_keyword": seoKeyword,
        "seo_description": seoDescription,
        "FullImgPath": fullImgPath,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "contentposts": contentposts != null
            ? List<ResPost>.from(contentposts.map((x) => x.toJson()))
            : [],
      };
}

class HomePagearticle {
  final List<BannerItem> banners;
  final List<ResPost> trendingposts;
  final Homerespose homepageposts;

  HomePagearticle({
    required this.banners,
    required this.trendingposts,
    required this.homepageposts,
  });

  /// Empty fallback (used on API error)
  factory HomePagearticle.empty() {
    return HomePagearticle(
      banners: const [],
      trendingposts: const [],
      homepageposts: Homerespose(homepageposts: <String, List<ResPost>>{}),
    );
  }

  factory HomePagearticle.fromJson(Map<String, dynamic> json) {
    return HomePagearticle(
      banners: (json['banners'] as List? ?? [])
          .map((e) => BannerItem.fromJson(e))
          .toList(),
      trendingposts: (json['trendingposts'] as List? ?? [])
          .map((e) => ResPost.fromJson(e))
          .toList(),
      homepageposts: Homerespose.fromJson(json['homepageposts'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'banners': banners.map((e) => e.toJson()).toList(),
      'trendingposts': trendingposts.map((e) => e.toJson()).toList(),
      'homepageposts': homepageposts.toJson(),
    };
  }
}

class Homerespose {
  final Map<String, List<ResPost>> homepageposts;

  Homerespose({required this.homepageposts});

  factory Homerespose.fromJson(Map<String, dynamic> json) {
    final Map<String, List<ResPost>> data = {};

    json.forEach((key, value) {
      data[key] = (value['posts'] as List? ?? [])
          .map((e) => ResPost.fromJson(e))
          .toList();
    });

    return Homerespose(homepageposts: data);
  }

  Map<String, dynamic> toJson() {
    return homepageposts.map(
      (key, value) =>
          MapEntry(key, {'posts': value.map((e) => e.toJson()).toList()}),
    );
  }
}

class BannerItem {
  int? id;
  String? bannerLink;
  String? urlLink;

  BannerItem({
    this.id,
    this.bannerLink,
    this.urlLink,
  });

  factory BannerItem.fromJson(Map<String, dynamic> json) {
    return BannerItem(
      id: json['id'],
      bannerLink: json['banner_link'],
      urlLink: json['url_link'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'banner_link': bannerLink,
      'url_link': urlLink,
    };
  }
}

// Root Response
class TrendingVideoResponse {
  final bool success;
  final Map<String, List<ResPost>> trendingVideo;

  TrendingVideoResponse({
    required this.success,
    required this.trendingVideo,
  });

  factory TrendingVideoResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, List<ResPost>> parsedTrending = {};

    if (json['trendingvideo'] != null &&
        json['trendingvideo'] is Map<String, dynamic>) {
      json['trendingvideo'].forEach((key, value) {
        if (value is List) {
          parsedTrending[key] = value.map((e) => ResPost.fromJson(e)).toList();
        } else {
          parsedTrending[key] = [];
        }
      });
    }

    return TrendingVideoResponse(
      success: json['success'] ?? false,
      trendingVideo: parsedTrending,
    );
  }
}

