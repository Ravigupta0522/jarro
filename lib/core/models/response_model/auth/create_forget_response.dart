// To parse this JSON data, do
//
//     final createSendeOtpResponse = createSendeOtpResponseFromJson(jsonString);

import 'dart:convert';

CreateSendeOtpResponse createSendeOtpResponseFromJson(String str) =>
    CreateSendeOtpResponse.fromJson(json.decode(str));

String createSendeOtpResponseToJson(CreateSendeOtpResponse data) =>
    json.encode(data.toJson());

class CreateSendeOtpResponse {
  String? message;
  String? otpToken;
  String? iv;

  CreateSendeOtpResponse({
    this.message,
    this.otpToken,
    this.iv,
  });

  factory CreateSendeOtpResponse.fromJson(Map<String, dynamic> json) =>
      CreateSendeOtpResponse(
        message: json["message"],
        otpToken: json["otpToken"],
        iv: json["iv"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "otpToken": otpToken,
        "iv": iv,
      };
}
