// To parse this JSON data, do
//
//     final createCategoryBulkUploadResponse = createCategoryBulkUploadResponseFromJson(jsonString);

import 'dart:convert';

CreateCategoryBulkUploadResponse createCategoryBulkUploadResponseFromJson(
        String str) =>
    CreateCategoryBulkUploadResponse.fromJson(json.decode(str));

String createCategoryBulkUploadResponseToJson(
        CreateCategoryBulkUploadResponse data) =>
    json.encode(data.toJson());

class CreateCategoryBulkUploadResponse {
  String? message;
  int? total;
  int? insertedCount;
  int? failedCount;

  CreateCategoryBulkUploadResponse({
    this.message,
    this.total,
    this.insertedCount,
    this.failedCount,
  });

  factory CreateCategoryBulkUploadResponse.fromJson(
          Map<String, dynamic> json) =>
      CreateCategoryBulkUploadResponse(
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
