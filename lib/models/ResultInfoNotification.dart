import 'package:makkalcalendar/core/utils/Support.dart';

class ResultInfoNotificationList {
  List<ResInfoNotification> notificationcontent;

  ResultInfoNotificationList({
    required this.notificationcontent,
  });

  factory ResultInfoNotificationList.fromJson(Map<String, dynamic> json) =>
      ResultInfoNotificationList(
        notificationcontent: List<ResInfoNotification>.from(
            json["notificationcontent"]
                .map((x) => ResInfoNotification.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "notificationcontent":
            List<dynamic>.from(notificationcontent.map((x) => x.toJson())),
      };
}

class ResultInfoNotification {
  ResInfoNotification notificationcontent;

  ResultInfoNotification({
    required this.notificationcontent,
  });

  factory ResultInfoNotification.fromJson(Map<String, dynamic> json) =>
      ResultInfoNotification(
        notificationcontent:
            ResInfoNotification.fromJson(json["notificationcontent"]),
      );

  Map<String, dynamic> toJson() => {
        "notificationcontent": notificationcontent.toJson(),
      };
}

class ResInfoNotification {
  String? id;
  String? notificationType;
  String? seoSlug;
  String? notificationTitle;
  String? notificationContent;
  String? notifyDate;
  String? status;
  String? rasiDate;
  String? audioPath;
  String? videoPath;
  String? FullAudioPath;
  String? FullVideoPath;
  String? imagePath;
  String? fullImagePath;
  String? youtubelink;
  String? fullImagePathUpdate;

  ResInfoNotification({
    this.id,
    this.notificationType,
    this.seoSlug,
    this.notificationTitle,
    this.notificationContent,
    this.notifyDate,
    this.status,
    this.rasiDate,
    this.audioPath,
    this.videoPath,
    this.FullAudioPath,
    this.FullVideoPath,
    this.imagePath,
    this.fullImagePath,
    this.youtubelink,
    this.fullImagePathUpdate
  });

  factory ResInfoNotification.fromJson(Map<String, dynamic> json) =>
      ResInfoNotification(
        id: formatResponseData(json["id"].toString()),
        notificationType:
            formatResponseData(json["notification_type"].toString()),
        seoSlug: formatResponseData(json["seo_slug"].toString()),
        notificationTitle:
            formatResponseData(json["notification_title"].toString()),
        notificationContent:
            formatResponseData(json["notification_content"].toString()),
        notifyDate: formatResponseData(json["notify_date"].toString()),
        status: formatResponseData(json["status"].toString()),
        rasiDate: formatResponseData(json["rasi_date"].toString()),
        audioPath: formatResponseData(json["audio_path"].toString()),
        videoPath: formatResponseData(json["video_path"].toString()),
        FullAudioPath: formatResponseData(json["FullAudioPath"].toString()),
        FullVideoPath: formatResponseData(json["FullVideoPath"].toString()),
        imagePath: formatResponseData(json["imgpath"].toString()),
        youtubelink: formatResponseData(json["youtubelink"].toString()),
        fullImagePath: formatResponseData(json["fullimagepath"].toString()),
        fullImagePathUpdate: formatResponseData(json["FullImagePath"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "notification_type": notificationType,
        "seo_slug": seoSlug,
        "notification_title": notificationTitle,
        "notification_content": notificationContent,
        "notify_date": notifyDate,
        "status": status,
        "rasi_date": rasiDate,
        "audio_path": audioPath,
        "video_path": videoPath,
        "FullAudioPath": FullAudioPath,
        "FullVideoPath": FullVideoPath,
        "imgpath": imagePath,
        "youtubelink": youtubelink,
        "fullimagepath": fullImagePath,
        "FullImagePath": fullImagePathUpdate,
      };
}
