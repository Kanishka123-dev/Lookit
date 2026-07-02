class CategoryjsonModel {
  final String id;
  final String title;
  String? tamiltitle;
  final String subtitle;
  final String image;

  CategoryjsonModel({
    required this.id,
    required this.title,
    this.tamiltitle,
    required this.subtitle,
    required this.image,
  });

  factory CategoryjsonModel.fromJson(Map<String, dynamic> json) {
    return CategoryjsonModel(
      id: json['id'].toString(),
      title: json['title'] ?? "",
      tamiltitle: json['tamiltitle'] ?? "",
      subtitle: json['subtitle'] ?? "",
      image: json['image'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "tamiltitle": tamiltitle,
      "subtitle": subtitle,
      "image": image,
    };
  }
}
