// To parse this JSON data, do
//
//     final createTableBulkUploadResponse = createTableBulkUploadResponseFromJson(jsonString);

import 'dart:convert';

CreateTableBulkUploadResponse createTableBulkUploadResponseFromJson(
        String str) =>
    CreateTableBulkUploadResponse.fromJson(json.decode(str));

String createTableBulkUploadResponseToJson(
        CreateTableBulkUploadResponse data) =>
    json.encode(data.toJson());

class CreateTableBulkUploadResponse {
  String? message;
  int? total;
  int? insertedCount;
  int? failedCount;

  CreateTableBulkUploadResponse({
    this.message,
    this.total,
    this.insertedCount,
    this.failedCount,
  });

  factory CreateTableBulkUploadResponse.fromJson(Map<String, dynamic> json) =>
      CreateTableBulkUploadResponse(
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
