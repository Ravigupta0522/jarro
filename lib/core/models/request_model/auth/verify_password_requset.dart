// To parse this JSON data, do
//
//     final createSendeOtpRequest = createSendeOtpRequestFromJson(jsonString);

import 'dart:convert';

CreateVerifyOtpRequest createSendeOtpRequestFromJson(String str) =>
    CreateVerifyOtpRequest.fromJson(json.decode(str));

String createSendeOtpRequestToJson(CreateVerifyOtpRequest data) =>
    json.encode(data.toJson());

class CreateVerifyOtpRequest {
  String enteredOtp;
  String otpToken;
  String iv;

  CreateVerifyOtpRequest({
    required this.enteredOtp,
    required this.otpToken,
    required this.iv,
  });

  factory CreateVerifyOtpRequest.fromJson(Map<String, dynamic> json) =>
      CreateVerifyOtpRequest(
        enteredOtp: json["enteredOtp"],
        otpToken: json["otpToken"],
        iv: json["iv"],
      );

  Map<String, dynamic> toJson() => {
        "enteredOtp": enteredOtp,
        "otpToken": otpToken,
        "iv": iv,
      };
}
