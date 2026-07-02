import 'package:hive/hive.dart';

part 'app_notification.g.dart';

@HiveType(typeId: 2)
class AppNotification extends HiveObject {

  @HiveField(0)
  int id;

  @HiveField(1)
  String categoryName;

  @HiveField(2)
  String title;

  @HiveField(3)
  String description;

  @HiveField(4)
  String? image;

  @HiveField(5)
  bool isRead;

  @HiveField(6)
  String status;

  @HiveField(7)
  DateTime createdAt;

  AppNotification({
    required this.id,
    required this.categoryName,
    required this.title,
    required this.description,
    this.image,
    required this.status,
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      categoryName: json['category_name'],
      title: json['title'],
      description: json['description'],
      image: json['image'],
      status: json['status'],
      isRead: false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
