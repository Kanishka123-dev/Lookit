class OfflineBannerListModel {
  final int id;
  final String imgName;
  final String appName;
  final int status;
  final String? actionUrl;
  final String fullImgPath;
  final String? type;

  OfflineBannerListModel({
    required this.id,
    required this.imgName,
    required this.appName,
    required this.status,
    this.actionUrl,
    required this.fullImgPath,
    this.type,
  });

  factory OfflineBannerListModel.fromJson(Map<String, dynamic> json) {
    return OfflineBannerListModel(
      id: json['id'],
      imgName: json['img_name'],
      appName: json['app_name'],
      status: json['status'],
      actionUrl: json['action_url'],
      fullImgPath: json['FullImgPath'],
      type: json['type'],
    );
  }
}
