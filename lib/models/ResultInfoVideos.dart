import 'package:makkalcalendar/core/utils/Support.dart';

class ResultInfoVideos {
  List<ResInfoVideos> videos;

  ResultInfoVideos({
    required this.videos,
  });

  factory ResultInfoVideos.fromJson(Map<String, dynamic> json) =>
      ResultInfoVideos(
        videos: List<ResInfoVideos>.from(
            json["videos"].map((x) => ResInfoVideos.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "videos":
            List<dynamic>.from(videos.map((x) => x.toJson())),
      };
}

class ResInfoVideos {
  String? id;
  String? thumbnail;
  String? title;
  String? videoname;
  String? FullVideoPath;
  String? FullThumbnailPath;
  String? status;

  ResInfoVideos({
    this.id,
    this.thumbnail,
    this.title,
    this.videoname,
    this.FullVideoPath,
    this.FullThumbnailPath,
    this.status,
  });

  factory ResInfoVideos.fromJson(Map<String, dynamic> json) => ResInfoVideos(
      id: formatResponseData(json["id"].toString()),
      thumbnail: formatResponseData(json["thumbnail"].toString()),
      title: formatResponseData(json["title"].toString()),
      videoname: formatResponseData(json["notification_title"].toString()),
      FullVideoPath:
          formatResponseData(json["FullVideoPath"].toString()),
      FullThumbnailPath: formatResponseData(json["FullThumbnailPath"].toString()),
      status: formatResponseData(json["status"].toString()));

  Map<String, dynamic> toJson() => {
        "id": id,
        "notification_type": thumbnail,
        "seo_slug": title,
        "notification_title": videoname,
        "notification_content": FullVideoPath,
        "notify_date": FullThumbnailPath,
        "status": status
      };
}
