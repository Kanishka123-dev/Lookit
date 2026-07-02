import 'package:makkalcalendar/core/utils/Support.dart';

class ResultCommentsList {
  int code;
  List<ResComments> data;

  ResultCommentsList({
    required this.code,
    required this.data,
  });

  factory ResultCommentsList.fromJson(Map<String, dynamic> json) => ResultCommentsList(
    code: json["code"],
    data: List<ResComments>.from(json["data"].map((x) => ResComments.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "code": code,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class ResComments {
  String id;
  String userId;
  String postId;
  String comments;
  String updatedAt;
  String createdAt;
  String userName;

  ResComments({
    required this.id,
    required this.userId,
    required this.postId,
    required this.comments,
    required this.updatedAt,
    required this.createdAt,
    required this.userName,
  });

  factory ResComments.fromJson(Map<String, dynamic> json) => ResComments(
    id: formatResponseData(json["id"].toString()),
    userId: formatResponseData(json["user_id"].toString()),
    postId: formatResponseData(json["post_id"].toString()),
    comments: formatResponseData(json["comments"].toString()),
    updatedAt:  formatResponseData(json["updated_at"].toString()),
    createdAt: formatResponseData(json["created_at"].toString()),
    userName: formatResponseData(json["user_name"].toString()),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "post_id": postId,
    "comments": comments,
    "updated_at": updatedAt,
    "created_at": createdAt,
    "user_name": userName,
  };
}

