// To parse this JSON data, do
//
//     final createSendeOtpResponse = createSendeOtpResponseFromJson(jsonString);

import 'dart:convert';

SendOtpResponse createSendeOtpResponseFromJson(String str) =>
    SendOtpResponse.fromJson(json.decode(str));

String createSendeOtpResponseToJson(SendOtpResponse data) =>
    json.encode(data.toJson());

class SendOtpResponse {
  String? message;
  String? otpToken;
  String? iv;

  SendOtpResponse({
    this.message,
    this.otpToken,
    this.iv,
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) =>
      SendOtpResponse(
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
