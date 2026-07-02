class DeviceAndAppInfo {
  String app_name = "";
  String package_name = "";
  String version_name = "";
  String version_code = "";
  String device_type = "";
  String device_manufacturer = "";
  String device_model = "";
  String device_board = "";
  String device_version = "";
  String device_id = "";
  String ios_app_id = "";

  DeviceAndAppInfo(
      { required this.app_name,
        required this.package_name,
        required this.version_name,
        required this.version_code,
        required this.device_type,
        required this.device_manufacturer,
        required this.device_model,
        required this.device_board,
        required this.device_version,
        required this.device_id,
        required this.ios_app_id});

  factory DeviceAndAppInfo.fromJson(Map<String, dynamic> json) =>
      DeviceAndAppInfo(
          app_name: json["app_name"],
          package_name: json["package_name"].toString(),
          version_name: json["version_name"].toString(),
          version_code: json["version_code"].toString(),
          device_type: json["device_type"].toString(),
          device_manufacturer: json["device_manufacturer"].toString(),
          device_model: json["device_model"].toString(),
          device_board: json["device_board"].toString(),
          device_version: json["device_version"].toString(),
          device_id: json["device_id"].toString(),
          ios_app_id: json["ios_app_id"].toString()
      );

  Map<String, dynamic> toJson() => {
    "app_name": app_name,
    "package_name": package_name,
    "version_name": version_name,
    "version_code": version_code,
    "device_type": device_type,
    "device_manufacturer": device_manufacturer,
    "device_model": device_model,
    "device_board": device_board,
    "device_version": device_version,
    "device_id": device_id,
    "ios_app_id":ios_app_id
  };

}
