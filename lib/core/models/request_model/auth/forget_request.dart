// To parse this JSON data, do
//
//     final createSendeOtpRequest = createSendeOtpRequestFromJson(jsonString);

import 'dart:convert';

CreateSendeOtpRequest createSendeOtpRequestFromJson(String str) =>
    CreateSendeOtpRequest.fromJson(json.decode(str));

String createSendeOtpRequestToJson(CreateSendeOtpRequest data) =>
    json.encode(data.toJson());

class CreateSendeOtpRequest {
  String email;

  CreateSendeOtpRequest({
    required this.email,
  });

  factory CreateSendeOtpRequest.fromJson(Map<String, dynamic> json) =>
      CreateSendeOtpRequest(
        email: json["email"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
      };
}
