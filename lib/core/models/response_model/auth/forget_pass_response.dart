// To parse this JSON data, do
//
//     final ForgetPasswordResponse = ForgetPasswordResponseFromJson(jsonString);

import 'dart:convert';

ForgetPasswordResponse forgetPasswordResponseFromJson(String str) =>
    ForgetPasswordResponse.fromJson(json.decode(str));

String forgetPasswordResponseToJson(ForgetPasswordResponse data) =>
    json.encode(data.toJson());

class ForgetPasswordResponse {
  String message;
  bool status;
  String password;

  ForgetPasswordResponse({
    required this.message,
    required this.status,
    required this.password,
  });

  factory ForgetPasswordResponse.fromJson(Map<String, dynamic> json) =>
      ForgetPasswordResponse(
        message: json["message"],
        status: json["status"],
        password: json["password"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "status": status,
        "password": password,
      };
}
