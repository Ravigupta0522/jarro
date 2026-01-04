// To parse this JSON data, do
//
//     final commonResponse = commonResponseFromJson(jsonString);

import 'dart:convert';

CommonResponse commonResponseFromJson(String str) =>
    CommonResponse.fromJson(json.decode(str));

String commonResponseToJson(CommonResponse data) => json.encode(data.toJson());

class CommonResponse {
  String? message;
  bool? status;
  bool? success;

  CommonResponse({
    this.message,
    this.status,
    this.success,
  });

  factory CommonResponse.fromJson(Map<String, dynamic> json) => CommonResponse(
        message: json["message"],
        status: json["status"],
        success: json["success"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "status": status,
        "success": success,
      };
}
