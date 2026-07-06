class CommonAPIResponse {
  int code;
  String message;

  CommonAPIResponse({
    required this.code,
    required this.message,
  });

  factory CommonAPIResponse.fromJson(Map<String, dynamic> json) =>
      CommonAPIResponse(
        code: json["code"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "code": code,
        "message": message,
      };
}

class CommonLoginResponse {
  bool status;
  bool register;
  String message;

  CommonLoginResponse({
    required this.status,
    required this.register,
    required this.message,
  });

  factory CommonLoginResponse.fromJson(Map<String, dynamic> json) =>
      CommonLoginResponse(
        status: json["status"],
        register: json["register"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "registered": register,
        "message": message,
      };
}
