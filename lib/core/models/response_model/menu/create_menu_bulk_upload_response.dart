// To parse this JSON data, do
//
//     final createMenuBulkUploadResponse = createMenuBulkUploadResponseFromJson(jsonString);

import 'dart:convert';

CreateMenuBulkUploadResponse createMenuBulkUploadResponseFromJson(String str) =>
    CreateMenuBulkUploadResponse.fromJson(json.decode(str));

String createMenuBulkUploadResponseToJson(CreateMenuBulkUploadResponse data) =>
    json.encode(data.toJson());

class CreateMenuBulkUploadResponse {
  String? message;
  int? total;
  int? insertedCount;
  int? failedCount;

  CreateMenuBulkUploadResponse({
    this.message,
    this.total,
    this.insertedCount,
    this.failedCount,
  });

  factory CreateMenuBulkUploadResponse.fromJson(Map<String, dynamic> json) =>
      CreateMenuBulkUploadResponse(
        message: json["message"],
        total: json["total"],
        insertedCount: json["insertedCount"],
        failedCount: json["failedCount"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "total": total,
        "insertedCount": insertedCount,
        "failedCount": failedCount,
      };
}
