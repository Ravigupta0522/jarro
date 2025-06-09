// To parse this JSON data, do
//
//     final createSendeOtpResponse = createSendeOtpResponseFromJson(jsonString);

import 'dart:convert';

SendeOtpResponse createSendeOtpResponseFromJson(String str) =>
    SendeOtpResponse.fromJson(json.decode(str));

String createSendeOtpResponseToJson(SendeOtpResponse data) =>
    json.encode(data.toJson());

class SendeOtpResponse {
  String? message;
  String? otpToken;
  String? iv;

  SendeOtpResponse({
    this.message,
    this.otpToken,
    this.iv,
  });

  factory SendeOtpResponse.fromJson(Map<String, dynamic> json) =>
      SendeOtpResponse(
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
