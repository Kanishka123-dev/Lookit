import 'package:makkalcalendar/models/home/Trendingnews.dart';
import 'package:makkalcalendar/models/news/ResultNews.dart';

class SpotlightArticle {
  bool? success;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  List<Sufflenews>? posts;

  SpotlightArticle({
    this.success,
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.posts,
  });

  factory SpotlightArticle.fromJson(Map<String, dynamic> json) =>
      SpotlightArticle(
        success: json["success"],
        currentPage: json["current_page"],
        lastPage: json["last_page"],
        perPage: json["per_page"],
        total: json["total"],
        posts: json["posts"] != null
            ? List<Sufflenews>.from(json["posts"].map((x) => Sufflenews.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "current_page": currentPage,
        "last_page": lastPage,
        "per_page": perPage,
        "total": total,
        "posts": List<dynamic>.from(posts!.map((x) => x.toJson())),
      };
}

class BreakingNews {
  bool? success;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  List<Sufflenews>? data;

  BreakingNews({
    this.success,
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.data,
  });

  factory BreakingNews.fromJson(Map<String, dynamic> json) => BreakingNews(
        success: json["success"],
        currentPage: json["current_page"],
        lastPage: json["last_page"],
        perPage: json["per_page"],
        total: json["total"],
        data: json["data"] != null
            ? List<Sufflenews>.from(
                json["data"].map((x) => Sufflenews.fromJson(x)))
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
