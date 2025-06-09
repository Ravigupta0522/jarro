// To parse this JSON data, do
//
//     final createSendeOtpRequest = createSendeOtpRequestFromJson(jsonString);

import 'dart:convert';

CreateVerifyOtpRequest createSendeOtpRequestFromJson(String str) =>
    CreateVerifyOtpRequest.fromJson(json.decode(str));

String createSendeOtpRequestToJson(CreateVerifyOtpRequest data) =>
    json.encode(data.toJson());

class CreateVerifyOtpRequest {
  String email; // Added email field
  String enteredOtp;
  String otpToken;
  String iv;

  CreateVerifyOtpRequest({
    required this.email, // Make email required in the constructor
    required this.enteredOtp,
    required this.otpToken,
    required this.iv,
  });

  factory CreateVerifyOtpRequest.fromJson(Map<String, dynamic> json) =>
      CreateVerifyOtpRequest(
        email: json["email"], // Parse email from JSON
        enteredOtp: json["enteredOtp"],
        otpToken: json["otpToken"],
        iv: json["iv"],
      );

  Map<String, dynamic> toJson() => {
        "email": email, // Add email to JSON output
        "enteredOtp": enteredOtp,
        "otpToken": otpToken,
        "iv": iv,
      };
}
