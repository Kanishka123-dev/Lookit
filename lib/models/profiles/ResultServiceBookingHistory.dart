import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/models/ResultUserInfo.dart';
import 'package:makkalcalendar/models/profiles/ResultServiceProvider.dart';

class ResultServiceBookingHistoryList {
  bool status;
  String message;
  List<ResServiceBookingHistory> data;

  ResultServiceBookingHistoryList({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ResultServiceBookingHistoryList.fromJson(Map<String, dynamic> json) =>
      ResultServiceBookingHistoryList(
        status: json["status"],
        message: json["message"],
        data: List<ResServiceBookingHistory>.from(
            json["data"].map((x) => ResServiceBookingHistory.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class ResultServiceBookingHistoryInfo {
  bool status;
  String message;
  ResServiceBookingHistory? data;

  ResultServiceBookingHistoryInfo({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ResultServiceBookingHistoryInfo.fromJson(Map<String, dynamic> json) =>
      ResultServiceBookingHistoryInfo(
        status: json["status"],
        message: json["message"],
        data: ResServiceBookingHistory.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class ResServiceBookingHistory {
  String? id;
  String? userId;
  String? providerId;
  String? serviceTypeId;
  String? bookingDate;
  String? scheduleDate;
  String? serviceProvidedDate;
  String? completedDate;
  String? coins;
  String? status;
  String? bookingDesc;
  String? comments;
  String? userRating;
  String? providerRating;
  String? userComment;
  String? providerComment;
  String? createdAt;
  String? updatedAt;
  String? type;
  String? typeTmname;
  String? typeEnname;
  ResUserInfo userInfo;
  ResServiceProvider providerInfo;

  ResServiceBookingHistory({
    this.id,
    this.userId,
    this.providerId,
    this.serviceTypeId,
    this.bookingDate,
    this.scheduleDate,
    this.serviceProvidedDate,
    this.completedDate,
    this.coins,
    this.status,
    this.bookingDesc,
    this.comments,
    this.userRating,
    this.providerRating,
    this.userComment,
    this.providerComment,
    this.createdAt,
    this.updatedAt,
    this.type,
    this.typeTmname,
    this.typeEnname,
    required this.userInfo,
    required this.providerInfo,
  });

  factory ResServiceBookingHistory.fromJson(Map<String, dynamic> json) =>
      ResServiceBookingHistory(
        id: formatResponseData(json["id"].toString()),
        userId: formatResponseData(json["user_id"].toString()),
        providerId: formatResponseData(json["provider_id"].toString()),
        serviceTypeId: formatResponseData(json["service_type_id"].toString()),
        bookingDate: formatResponseData(json["booking_date"].toString()),
        scheduleDate: formatResponseData(json["schedule_date"].toString()),
        serviceProvidedDate:
            formatResponseData(json["service_provided_date"].toString()),
        completedDate: formatResponseData(json["completed_date"].toString()),
        coins: formatResponseData(json["coins"].toString()),
        status: formatResponseData(json["status"].toString()),
        bookingDesc: formatResponseData(json["booking_desc"].toString()),
        comments: formatResponseData(json["comments"].toString()),
        userRating: formatResponseData(json["user_rating"].toString()),
        providerRating: formatResponseData(json["provider_rating"].toString()),
        userComment: formatResponseData(json["user_comment"].toString()),
        providerComment:
            formatResponseData(json["provider_comment"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
        updatedAt: formatResponseData(json["updated_at"].toString()),
        type: formatResponseData(json["type"].toString()),
        typeTmname: formatResponseData(json["type_tmname"].toString()),
        typeEnname: formatResponseData(json["type_enname"].toString()),
        userInfo: ResUserInfo.fromJson(json["user_info"]),
        providerInfo: json["provider_info"] != null
            ? ResServiceProvider.fromJson(json["provider_info"])
            : ResServiceProvider(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "provider_id": providerId,
        "service_type_id": serviceTypeId,
        "booking_date": bookingDate,
        "schedule_date": scheduleDate,
        "service_provided_date": serviceProvidedDate,
        "completed_date": completedDate,
        "coins": coins,
        "status": status,
        "booking_desc": bookingDesc,
        "comments": comments,
        "user_rating": userRating,
        "provider_rating": providerRating,
        "user_comment": userComment,
        "provider_comment": providerComment,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "type": type,
        "type_tmname": typeTmname,
        "type_enname": typeEnname,
        "user_info": userInfo.toJson(),
        "provider_info": providerInfo.toJson(),
      };
}
