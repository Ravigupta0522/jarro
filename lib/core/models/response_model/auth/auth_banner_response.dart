// To parse this JSON data, do
//
//     final authBanerResponse = authBanerResponseFromJson(jsonString);

import 'dart:convert';

AuthBanerResponse authBanerResponseFromJson(String str) =>
    AuthBanerResponse.fromJson(json.decode(str));

String authBanerResponseToJson(AuthBanerResponse data) =>
    json.encode(data.toJson());

class AuthBanerResponse {
  Banners? banners;

  AuthBanerResponse({
    this.banners,
  });

  factory AuthBanerResponse.fromJson(Map<String, dynamic> json) =>
      AuthBanerResponse(
        banners:
            json["banners"] == null ? null : Banners.fromJson(json["banners"]),
      );

  Map<String, dynamic> toJson() => {
        "banners": banners?.toJson(),
      };
}

class Banners {
  String? login;
  dynamic signup;
  dynamic forgotPassword;

  Banners({
    this.login,
    this.signup,
    this.forgotPassword,
  });

  factory Banners.fromJson(Map<String, dynamic> json) => Banners(
        login: json["login"],
        signup: json["signup"],
        forgotPassword: json["forgot_password"],
      );

  Map<String, dynamic> toJson() => {
        "login": login,
        "signup": signup,
        "forgot_password": forgotPassword,
      };
}
