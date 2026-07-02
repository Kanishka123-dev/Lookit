

class ResultOTP {
  int? code;
  String? message;
  String? mobile;
  String? otp;
  int? onboarding;

  ResultOTP({
    this.code,
    this.message,
    this.mobile,
    this.otp,
    this.onboarding,
  });

  factory ResultOTP.fromJson(Map<String, dynamic> json) => ResultOTP(
        code: json["code"],
        message: json["message"].toString(),
        mobile: json["mobile"].toString(),
        otp: json["otp"].toString(),
        onboarding: json["onboarding"],
      );

  Map<String, dynamic> toJson() => {
        "code": code,
        "message": message,
        "mobile": mobile,
        "otp": otp,
        "onboarding": onboarding,
      };
}
