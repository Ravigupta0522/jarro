// To parse this JSON data, do
//
//     final forgetPasswordRequest = forgetPasswordRequestFromJson(jsonString);

import 'dart:convert';

ForgetPasswordRequest forgetPasswordRequestFromJson(String str) =>
    ForgetPasswordRequest.fromJson(json.decode(str));

String forgetPasswordRequestToJson(ForgetPasswordRequest data) =>
    json.encode(data.toJson());

class ForgetPasswordRequest {
  String password;
  String token;

  ForgetPasswordRequest({
    required this.password,
    required this.token,
  });

  factory ForgetPasswordRequest.fromJson(Map<String, dynamic> json) =>
      ForgetPasswordRequest(
        password: json["password"],
        token: json["token"],
      );

  Map<String, dynamic> toJson() => {
        "password": password,
        "token": token,
      };
}
