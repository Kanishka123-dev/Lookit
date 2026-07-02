import 'package:makkalcalendar/core/utils/Support.dart';


class ResultSettings {
  bool status;
  String message;
  ResSettings? data;

  ResultSettings({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ResultSettings.fromJson(Map<String, dynamic> json) => ResultSettings(
    status: json["status"],
    message: json["message"],
    data: ResSettings.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data?.toJson(),
  };
}


class ResSettings {
  String? id;
  String? appName;
  String? appVersion;
  String? apiKey;
  String? appMaintenance;
  String? defaultUserCoins;
  String? defaultConsultingCoins;
  String? status;

  ResSettings({
     this.id,
     this.appName,
     this.appVersion,
     this.apiKey,
     this.appMaintenance,
     this.defaultUserCoins,
     this.defaultConsultingCoins,
     this.status,
  });

  factory ResSettings.fromJson(Map<String, dynamic> json) => ResSettings(
    id: formatResponseData(json["id"].toString()),
    appName: formatResponseData(json["app_name"].toString()),
    appVersion: formatResponseData(json["app_version"].toString()),
    apiKey: formatResponseData(json["api_key"].toString()),
    appMaintenance:formatResponseData(json["app_maintenance"].toString()),
    defaultUserCoins: formatResponseData(json["default_user_coins"].toString()),
    defaultConsultingCoins: formatResponseData(json["default_consulting_coins"].toString()),
    status: formatResponseData(json["status"].toString()),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "app_name": appName,
    "app_version": appVersion,
    "apiKey": apiKey,
    "app_maintenance": appMaintenance,
    "default_user_coins": defaultUserCoins,
    "default_consulting_coins": defaultConsultingCoins,
    "status": status
  };
}

