
class RasiModel {
  String name;
  String activeImage;
  String inActiveImage;

  RasiModel({required this.name, required this.activeImage,  required this.inActiveImage});

  factory RasiModel.fromJson(Map<String, dynamic> json) =>
      RasiModel(name: json["name"], activeImage: json["active_image"], inActiveImage: json["in_active_image"]);

  Map<String, dynamic> toJson() => {"name": name, "active_image": activeImage, "in_active_image": inActiveImage};
}
