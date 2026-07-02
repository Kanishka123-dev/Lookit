class PushNotificationModel {
    String notificationType;
    String image;
    String notificationTypeId;
    String title;
    String message;

    PushNotificationModel({
        required this.notificationType,
        required this.image,
        required this.notificationTypeId,
        required this.title,
        required this.message,
    });

    factory PushNotificationModel.fromJson(Map<String, dynamic> json) => PushNotificationModel(
        notificationType: json["notification_type"],
        image: json["image"],
        notificationTypeId: json["notification_type_id"],
        title: json["title"],
        message: json["message"],
    );

    Map<String, dynamic> toJson() => {
        "notification_type": notificationType,
        "image": image,
        "notification_type_id": notificationTypeId,
        "title": title,
        "message": message,
    };
}
