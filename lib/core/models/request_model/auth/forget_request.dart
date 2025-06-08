// To parse this JSON data, do
//
//     final createSendeOtpRequest = createSendeOtpRequestFromJson(jsonString);

import 'dart:convert';

SendeOtpRequest createSendeOtpRequestFromJson(String str) =>
    SendeOtpRequest.fromJson(json.decode(str));

String createSendeOtpRequestToJson(SendeOtpRequest data) =>
    json.encode(data.toJson());

class SendeOtpRequest {
  String email;

  SendeOtpRequest({
    required this.email,
  });

  factory SendeOtpRequest.fromJson(Map<String, dynamic> json) =>
      SendeOtpRequest(
        email: json["email"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
      };
}
