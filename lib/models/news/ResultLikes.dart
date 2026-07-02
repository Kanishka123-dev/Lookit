import 'package:makkalcalendar/core/utils/Support.dart';

class ResultLikeStatus {
  int code;
  String data;

  ResultLikeStatus({
    required this.code,
    required this.data,
  });

  factory ResultLikeStatus.fromJson(Map<String, dynamic> json) =>
      ResultLikeStatus(
        code: json["code"],
        data: json["data"],
      );

  Map<String, dynamic> toJson() => {
        "code": code,
        "data": data,
      };
}

class Likestatusmodal {
  bool? success;
  bool? liked;
  bool? disliked;
  bool? view;
  String? action;
  int? likesCount;
  int? dislikeCount;

  Likestatusmodal({
    this.success,
    this.liked,
    this.disliked,
    this.view,
    this.action,
    this.likesCount,
    this.dislikeCount,
  });

  factory Likestatusmodal.fromJson(Map<String, dynamic> json) =>
      Likestatusmodal(
        success: json["success"],
        liked: json["liked"],
        disliked: json["disliked"],
        view: json["view"],
        action: json["action"],
        likesCount: json["likes_count"],
        dislikeCount: json["dislike_count"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "liked": liked,
        "disliked": disliked,
        "view": view,
        "action": action,
        "likes_count": likesCount,
        "dislike_count": dislikeCount,
      };
}

class Likeresponse {
  bool? success;
  String? message;
  bool? like;
  bool? dislike;
  int? likesCount;
  int? dislikeCount;

  Likeresponse({
    this.success,
    this.message,
    this.like,
    this.dislike,
    this.likesCount,
    this.dislikeCount,
  });

  factory Likeresponse.fromJson(Map<String, dynamic> json) => Likeresponse(
        success: json["success"],
        message: json["message"],
        like: json["like"],
        dislike: json["dislike"],
        likesCount: json["likes_count"],
        dislikeCount: json["dislike_count"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "like": like,
        "dislike": dislike,
        "likes_count": likesCount,
        "dislike_count": dislikeCount,
      };
}

class ResultLikeDetailsStatus {
  String code;
  String data;

  ResultLikeDetailsStatus({
    required this.code,
    required this.data,
  });

  factory ResultLikeDetailsStatus.fromJson(Map<String, dynamic> json) =>
      ResultLikeDetailsStatus(
        code: json["code"],
        data: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "code": code,
        "message": data,
      };
}
