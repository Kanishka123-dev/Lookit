
import '../../core/utils/Support.dart';

class Submasteruser {
  String? id;
  String? masterUserId;
  String? currentUserId;
  String? name;
  String? email;
  String? phonenumber;
  String? status;
  String? createdAt;

  Submasteruser({
    this.id,
    this.masterUserId,
    this.currentUserId,
    this.name,
    this.email,
    this.phonenumber,
    this.status,
    this.createdAt,
  });

  factory Submasteruser.fromJson(Map<String, dynamic> json) => Submasteruser(
    id: formatResponseData(json["id"].toString()),
    masterUserId: formatResponseData(json["master_user_id"].toString()),
    currentUserId: formatResponseData(json["current_user_id"].toString()),
    name: formatResponseData(json["name"].toString()),
    email: formatResponseData(json["email"].toString()),
    phonenumber: formatResponseData(json["phonenumber"].toString()),
    status: formatResponseData(json["status"].toString()),
    createdAt: formatResponseData(json["created_at"].toString()),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "master_user_id": masterUserId,
    "current_user_id": currentUserId,
    "name": name,
    "email": email,
    "phonenumber": phonenumber,
    "status": status,
    "created_at": createdAt,
  };
}