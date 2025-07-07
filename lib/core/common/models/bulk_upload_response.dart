// To parse this JSON data, do
//
//     final createCategoryBulkUploadResponse = createCategoryBulkUploadResponseFromJson(jsonString);

import 'dart:convert';

BulkUploadResponse bulkUploadResponseFromJson(String str) =>
    BulkUploadResponse.fromJson(json.decode(str));

String bulkUploadResponseToJson(BulkUploadResponse data) =>
    json.encode(data.toJson());

class BulkUploadResponse {
  String? message;
  int? total;
  int? insertedCount;
  int? failedCount;

  BulkUploadResponse({
    this.message,
    this.total,
    this.insertedCount,
    this.failedCount,
  });

  factory BulkUploadResponse.fromJson(Map<String, dynamic> json) =>
      BulkUploadResponse(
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
