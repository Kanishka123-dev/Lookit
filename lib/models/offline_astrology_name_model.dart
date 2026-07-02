class OfflineAstrologyNameModel {
  final String type;

  OfflineAstrologyNameModel({required this.type});

  factory OfflineAstrologyNameModel.fromJson(Map<String, dynamic> json) {
    return OfflineAstrologyNameModel(
      type: json['type'],
    );
  }
}
