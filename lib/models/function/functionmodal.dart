// To parse this JSON data, do
//
//     final eventresponse = eventresponseFromJson(jsonString);

import 'dart:convert';

Eventresponse eventresponseFromJson(String str) =>
    Eventresponse.fromJson(json.decode(str));

String eventresponseToJson(Eventresponse data) => json.encode(data.toJson());

class Eventresponse {
  int total;

  List<Datum> data;

  Eventresponse({
    required this.total,
    required this.data,
  });

  factory Eventresponse.fromJson(Map<String, dynamic> json) => Eventresponse(
        total: json["total"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "total": total,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class Datum {
  int id;
  String notificationType;
  String seoSlug;
  String notificationTitle;
  String notificationContent;
  String notifyDate;
  int status;
  String rasiDate;
  dynamic audioPath;
  dynamic videoPath;
  dynamic fullAudioPath;
  dynamic fullVideoPath;
  String imgpath;
  dynamic fullimagepath;
  String createdDate;
  dynamic youtubelink;
  String fullImagePath;

  Datum({
    required this.id,
    required this.notificationType,
    required this.seoSlug,
    required this.notificationTitle,
    required this.notificationContent,
    required this.notifyDate,
    required this.status,
    required this.rasiDate,
    this.audioPath,
    this.videoPath,
    this.fullAudioPath,
    this.fullVideoPath,
    required this.imgpath,
    required this.fullimagepath,
    required this.createdDate,
    required this.youtubelink,
    required this.fullImagePath,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        notificationType: json["notification_type"],
        seoSlug: json["seo_slug"],
        notificationTitle: json["notification_title"],
        notificationContent: json["notification_content"],
        notifyDate: json["notify_date"],
        status: json["status"],
        rasiDate: json["rasi_date"],
        audioPath: json["audio_path"],
        videoPath: json["video_path"],
        fullAudioPath: json["FullAudioPath"],
        fullVideoPath: json["FullVideoPath"],
        imgpath: json["imgpath"],
        fullimagepath: json["fullimagepath"],
        createdDate: json["created_date"],
        youtubelink: json["youtubelink"],
        fullImagePath: json["FullImagePath"],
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
        "FullAudioPath": fullAudioPath,
        "FullVideoPath": fullVideoPath,
        "imgpath": imgpath,
        "fullimagepath": fullimagepath,
        "created_date": createdDate,
        "youtubelink": youtubelink,
        "FullImagePath": fullImagePath,
      };
}

class Events {
  int id;
  String notificationType;
  String seoSlug;
  String notificationTitle;
  String notificationContent;
  DateTime notifyDate;
  int status;
  DateTime rasiDate;
  String audioPath;
  String videoPath;
  String fullAudioPath;
  String fullVideoPath;
  String imgpath;
  String fullimagepath;
  DateTime createdDate;
  String youtubelink;
  String fullImagePath;

  Events({
    required this.id,
    required this.notificationType,
    required this.seoSlug,
    required this.notificationTitle,
    required this.notificationContent,
    required this.notifyDate,
    required this.status,
    required this.rasiDate,
    required this.audioPath,
    required this.videoPath,
    required this.fullAudioPath,
    required this.fullVideoPath,
    required this.imgpath,
    required this.fullimagepath,
    required this.createdDate,
    required this.youtubelink,
    required this.fullImagePath,
  });

  factory Events.fromJson(Map<String, dynamic> json) => Events(
        id: json["id"],
        notificationType: json["notification_type"],
        seoSlug: json["seo_slug"],
        notificationTitle: json["notification_title"],
        notificationContent: json["notification_content"],
        notifyDate: DateTime.parse(json["notify_date"]),
        status: json["status"],
        rasiDate: DateTime.parse(json["rasi_date"]),
        audioPath: json["audio_path"],
        videoPath: json["video_path"],
        fullAudioPath: json["FullAudioPath"],
        fullVideoPath: json["FullVideoPath"],
        imgpath: json["imgpath"],
        fullimagepath: json["fullimagepath"],
        createdDate: DateTime.parse(json["created_date"]),
        youtubelink: json["youtubelink"],
        fullImagePath: json["FullImagePath"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "notification_type": notificationType,
        "seo_slug": seoSlug,
        "notification_title": notificationTitle,
        "notification_content": notificationContent,
        "notify_date":
            "${notifyDate.year.toString().padLeft(4, '0')}-${notifyDate.month.toString().padLeft(2, '0')}-${notifyDate.day.toString().padLeft(2, '0')}",
        "status": status,
        "rasi_date":
            "${rasiDate.year.toString().padLeft(4, '0')}-${rasiDate.month.toString().padLeft(2, '0')}-${rasiDate.day.toString().padLeft(2, '0')}",
        "audio_path": audioPath,
        "video_path": videoPath,
        "FullAudioPath": fullAudioPath,
        "FullVideoPath": fullVideoPath,
        "imgpath": imgpath,
        "fullimagepath": fullimagepath,
        "created_date":
            "${createdDate.year.toString().padLeft(4, '0')}-${createdDate.month.toString().padLeft(2, '0')}-${createdDate.day.toString().padLeft(2, '0')}",
        "youtubelink": youtubelink,
        "FullImagePath": fullImagePath,
      };
}
