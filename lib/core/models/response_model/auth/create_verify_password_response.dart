// To parse this JSON data, do
//
//     final createVerifyOtpResponse = createVerifyOtpResponseFromJson(jsonString);

import 'dart:convert';

CreateVerifyOtpResponse createVerifyOtpResponseFromJson(String str) =>
    CreateVerifyOtpResponse.fromJson(json.decode(str));

String createVerifyOtpResponseToJson(CreateVerifyOtpResponse data) =>
    json.encode(data.toJson());

class CreateVerifyOtpResponse {
  String? message;
  bool? status;

  CreateVerifyOtpResponse({
    this.message,
    this.status,
  });

  factory CreateVerifyOtpResponse.fromJson(Map<String, dynamic> json) =>
      CreateVerifyOtpResponse(
        message: json["message"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "status": status,
      };
}
