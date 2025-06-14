// To parse this JSON data, do
//
//     final authBannerResponse = authBannerResponseFromJson(jsonString);

import 'dart:convert';

AuthBannerResponse authBannerResponseFromJson(String str) =>
    AuthBannerResponse.fromJson(json.decode(str));

String authBannerResponseToJson(AuthBannerResponse data) =>
    json.encode(data.toJson());

class AuthBannerResponse {
  Banners? banners;

  AuthBannerResponse({
    this.banners,
  });

  factory AuthBannerResponse.fromJson(Map<String, dynamic> json) =>
      AuthBannerResponse(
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
